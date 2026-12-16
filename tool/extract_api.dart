import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/element/element.dart';

/// Extracts (or checks) the package's public API surface.
///
/// The surface is every name the two entrypoint libraries export, transitively
/// resolved by the analyzer, one `kind name` line per declaration, sorted. The
/// golden lives in `api.txt`; `--check` compares and exits `1` on drift.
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

/// Every public name the package's entrypoints export, one `kind name` line
/// per declaration, sorted.
Future<String> extractApiSurface() async {
  final root = Directory.current.absolute.path;
  final entrypoints = <String>['lib/vendure.dart', 'lib/testing.dart'];
  final collection = AnalysisContextCollection(includedPaths: <String>[root]);
  final context = collection.contextFor('$root/lib/vendure.dart');
  final lines = <String>{};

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
      lines.add('${_kindOf(entry.value)} ${entry.key}');
    }
  }

  final sorted = lines.toList()..sort();
  return '${sorted.join('\n')}\n';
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
