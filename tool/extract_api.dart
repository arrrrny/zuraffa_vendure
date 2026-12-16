import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';

/// Extracts (or checks) the package's public API surface.
///
/// The surface is every name the two entrypoint libraries export, transitively
/// resolved by the analyzer, one `kind name` line per declaration, sorted,
/// followed by the declaration's signature detail: a class lists its public
/// constructors, fields, getters, methods and setters; a top-level declaration
/// lists its own type. A changed member signature or a removed member is
/// therefore drift, not just a renamed top-level name.
///
/// The golden lives in `api.txt`; `--check` compares and exits `1` on drift.
///
/// ```bash
/// dart run tool/extract_api.dart            # print the surface
/// dart run tool/extract_api.dart --check    # compare with api.txt
/// ```
Future<void> main(List<String> args) async {
  final check = args.contains('--check');
  final extracted = await extractApiSurface();

  if (!check) {
    stdout.write(extracted);
    return;
  }

  final goldenFile = File('api.txt');
  if (!goldenFile.existsSync()) {
    stderr.writeln(
      'api.txt is missing; run `dart run tool/extract_api.dart > api.txt`.',
    );
    exitCode = 1;
    return;
  }
  final golden = goldenFile.readAsStringSync();
  if (golden == extracted) {
    stdout.writeln('api.txt matches the public surface.');
    return;
  }
  final expectedLines = golden.split('\n').toSet();
  final actualLines = extracted.split('\n').toSet();
  final removed = expectedLines
      .difference(actualLines)
      .where((line) => line.isNotEmpty);
  final added = actualLines
      .difference(expectedLines)
      .where((line) => line.isNotEmpty);
  stderr.writeln('api.txt drift:');
  for (final line in removed) {
    stderr.writeln('  - $line');
  }
  for (final line in added) {
    stderr.writeln('  + $line');
  }
  stderr.writeln('Regenerate with `dart run tool/extract_api.dart > api.txt`.');
  exitCode = 1;
}

/// Every public name the package's entrypoints export with its signature
/// detail, sorted.
Future<String> extractApiSurface() async {
  final root = Directory.current.absolute.path;
  final entrypoints = <String>['lib/vendure.dart', 'lib/testing.dart'];
  final collection = AnalysisContextCollection(includedPaths: <String>[root]);
  final context = collection.contextFor('$root/lib/vendure.dart');
  final declarations = <String, Set<String>>{};

  for (final entrypoint in entrypoints) {
    final result = await context.currentSession.getResolvedLibrary(
      '$root/$entrypoint',
    );
    if (result is! ResolvedLibraryResult) {
      throw StateError('Could not resolve $entrypoint: $result');
    }
    final exported = result.element.exportNamespace.definedNames2;
    for (final entry in exported.entries) {
      if (entry.key.startsWith('_')) continue;
      final element = entry.value;
      declarations
          .putIfAbsent('${_kindOf(element)} ${entry.key}', () => <String>{})
          .addAll(_detailsOf(element));
    }
  }

  final buffer = StringBuffer();
  for (final name in declarations.keys.toList()..sort()) {
    buffer.writeln(name);
    final details = declarations[name]!.toList()..sort();
    for (final detail in details) {
      buffer.writeln(detail);
    }
  }
  return buffer.toString();
}

/// The signature detail of one exported declaration, one line per member.
Iterable<String> _detailsOf(Element element) sync* {
  if (element is InterfaceElement) {
    for (final constructor in element.constructors) {
      if (constructor.isPrivate) continue;
      yield '  constructor '
          '${_callable(constructor, returnType: false)}';
    }
  }
  if (element is InstanceElement) {
    final fieldNames = <String>{
      for (final field in element.fields) field.displayName,
    };
    for (final field in element.fields) {
      if (field.isPrivate) continue;
      final modifiers = <String>[
        if (field.isStatic) 'static',
        if (field.isFinal) 'final',
      ];
      yield '  field ${modifiers.isEmpty ? '' : '${modifiers.join(' ')} '}'
          '${field.type.getDisplayString()} ${field.displayName}';
    }
    for (final getter in element.getters) {
      if (getter.isPrivate || fieldNames.contains(getter.displayName)) continue;
      yield '  getter ${getter.isStatic ? 'static ' : ''}'
          '${getter.displayName} -> ${getter.returnType.getDisplayString()}';
    }
    for (final method in element.methods) {
      if (method.isPrivate) continue;
      yield '  method ${method.isStatic ? 'static ' : ''}'
          '${_callable(method)}';
    }
    for (final setter in element.setters) {
      if (setter.isPrivate || fieldNames.contains(setter.displayName)) continue;
      yield '  setter ${setter.isStatic ? 'static ' : ''}'
          '${_callable(setter, returnType: false)}';
    }
  }
  if (element is TypeAliasElement) {
    yield '  alias ${element.aliasedType.getDisplayString()}';
  }
  if (element is TopLevelFunctionElement) {
    yield '  ${_callable(element)}';
  } else if (element is GetterElement) {
    yield '  ${element.displayName} -> ${element.returnType.getDisplayString()}';
  } else if (element is SetterElement) {
    yield '  ${_callable(element, returnType: false)}';
  } else if (element is TopLevelVariableElement) {
    final modifiers = <String>[
      if (element.isConst) 'const' else if (element.isFinal) 'final',
    ];
    yield '  ${modifiers.isEmpty ? '' : '${modifiers.join(' ')} '}'
        '${element.type.getDisplayString()} ${element.displayName}';
  }
}

/// `name<T>(params) -> Return`, or `name<T>(params)` when [returnType] is off.
String _callable(ExecutableElement element, {bool returnType = true}) {
  final typeParameters = element.typeParameters.isEmpty
      ? ''
      : '<${element.typeParameters.map((parameter) => parameter.displayName).join(', ')}>';
  final signature =
      '${element.displayName}$typeParameters${_parameters(element.type)}';
  return returnType
      ? '$signature -> ${element.returnType.getDisplayString()}'
      : signature;
}

/// The parameter list of [type], with defaults and named/optional groups.
String _parameters(FunctionType type) {
  final parameters = type.formalParameters;
  final positional = <String>[];
  final named = <String>[];
  var optionalPositionalStarted = false;
  for (final parameter in parameters) {
    final rendered = _parameter(parameter);
    if (parameter.isNamed) {
      named.add(rendered);
      continue;
    }
    if (parameter.isOptional && !optionalPositionalStarted) {
      optionalPositionalStarted = true;
      positional.add('[');
    }
    positional.add(rendered);
  }
  if (optionalPositionalStarted) {
    positional.add(']');
  }
  final parts = <String>[
    ...positional,
    if (named.isNotEmpty) '{${named.join(', ')}}',
  ];
  return '(${parts.join(', ')})';
}

String _parameter(FormalParameterElement parameter) {
  final prefix = parameter.isNamed && parameter.isRequiredNamed
      ? 'required '
      : '';
  final defaultCode = parameter.hasDefaultValue
      ? ' = ${parameter.defaultValueCode ?? '?'}'
      : '';
  return '$prefix${parameter.type.getDisplayString()} '
      '${parameter.displayName}$defaultCode';
}

String _kindOf(Element element) => switch (element) {
  ClassElement() => 'class',
  EnumElement() => 'enum',
  ExtensionElement() => 'extension',
  ExtensionTypeElement() => 'extension type',
  MixinElement() => 'mixin',
  TypeAliasElement() => 'typedef',
  TopLevelFunctionElement() => 'function',
  GetterElement() => 'getter',
  SetterElement() => 'setter',
  TopLevelVariableElement() => 'variable',
  _ => element.kind.displayName.toLowerCase(),
};
