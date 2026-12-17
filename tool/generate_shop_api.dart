/// Regenerates the Vendure Shop API entity vocabulary from the committed SDL.
///
/// Input: `tool/fixtures/vendure-shop-api.graphql` (provenance in its header).
/// Output: `lib/src/domain/entities/types/*.dart` (Zorphy v3 archetypes) and
/// the `exports.dart` barrel beside it.
///
/// Vendure's `Money` scalar is an IEEE-754 number on the wire with no currency
/// attached (the currency is the channel's), so it maps to `double` — the
/// numeric wire type the hand-maintained vocabulary used before this tree.
/// `ZfaMoney` cannot serve here: its boundary codec requires a
/// `{amountMinor, currencyCode}` map Vendure never sends.
///
/// The checked-in `.zorphy.dart` parts are build_runner output; after this
/// script runs, regenerate them with:
///
/// ```bash
/// dart run build_runner build --delete-conflicting-outputs
/// ```
///
/// The `GraphqlOperation<V, D>` descriptor half of issue 32 is not generated
/// here: the released operation emitter prints its document constant as a
/// non-raw Dart string, so `$variable` interpolates and the file does not
/// compile (zuraffa_codegen#866), and it emits `__typename` as an entity field
/// zorphy cannot generate cleanly (zuraffa_codegen#867).
library;

import 'dart:io';

import 'package:zuraffa_codegen/src/graphql/codegen/graphql_slice_generator.dart';
import 'package:zuraffa_codegen/src/graphql/mapping/type_mapper.dart';
import 'package:zuraffa_codegen/src/graphql/sdl/sdl_parser.dart';

const String _sdlPath = 'tool/fixtures/vendure-shop-api.graphql';
const String _entityRoot = 'lib/src/domain/entities';

void main() {
  final schema = SdlParser.parse(File(_sdlPath).readAsStringSync());
  final files = GraphqlSliceGenerator(
    schema: schema,
    typeMapper: TypeMapper(customScalars: const {'Money': 'double'}),
  ).generate(const GraphqlSliceConfig(emitDataSources: false));

  final typesDir = Directory('$_entityRoot/types');
  if (typesDir.existsSync()) {
    for (final entry in typesDir.listSync()) {
      if (entry is File && entry.path.endsWith('.dart')) entry.deleteSync();
    }
  }
  for (final file in files) {
    final target = File('$_entityRoot/${file.path}');
    target.parent.createSync(recursive: true);
    target.writeAsStringSync(file.content);
  }

  final generated =
      files
          .map((file) => file.path.replaceFirst('types/', ''))
          .where((path) => path.endsWith('.dart'))
          .toList()
        ..sort();
  final barrel = StringBuffer()
    ..writeln(
      '/// The Vendure entity barrel — every schema entity generated from the',
    )
    ..writeln(
      "/// Vendure Shop API SDL by zuraffa_codegen's GraphQL slice generator",
    )
    ..writeln('/// (Zorphy v3 archetypes; `Money` is the numeric wire scalar).')
    ..writeln('library;')
    ..writeln();
  for (final path in generated) {
    barrel.writeln("export 'types/$path';");
  }
  File('$_entityRoot/exports.dart').writeAsStringSync(barrel.toString());

  stdout.writeln('generated ${generated.length} type files');
}
