/// Regenerates the Vendure Shop API vocabulary from the committed SDL and
/// the commerce layer's executable documents.
///
/// Input: `tool/fixtures/vendure-shop-api.graphql` (provenance in its header)
/// and the documents in
/// `lib/src/v8/commerce/vendure_commerce_documents.dart`.
/// Output: `lib/src/domain/entities/types/*.dart` (Zorphy v3 archetypes) and
/// `lib/src/domain/entities/operations/*.dart`
/// (`GraphqlOperation<V, D>` descriptors), plus their `exports.dart` barrels.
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
library;

import 'dart:io';

import 'package:vendure/src/v8/commerce/vendure_commerce_documents.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_slice_generator.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document.dart';
import 'package:zuraffa_codegen/src/graphql/mapping/type_mapper.dart';
import 'package:zuraffa_codegen/src/graphql/sdl/sdl_parser.dart';

const String _sdlPath = 'tool/fixtures/vendure-shop-api.graphql';
const String _entityRoot = 'lib/src/domain/entities';

/// The commerce layer's executable documents.
///
/// Every entry is a complete document (its fragments concatenated with one
/// operation), so each parses on its own and keeps its own fragment scope.
const List<String> _documents = [
  addItemToOrderMutation,
  addPaymentToOrderMutation,
  adjustOrderLineMutation,
  applyCouponCodeMutation,
  authenticateMutation,
  createCustomerAddressMutation,
  deleteCustomerAddressMutation,
  getActiveChannelQuery,
  getActiveCustomerQuery,
  getActiveOrderQuery,
  getAvailableCountriesQuery,
  getCollectionsQuery,
  getCurrentUserQuery,
  getFacetQuery,
  getFacetsQuery,
  getNextOrderStatesQuery,
  getOrderByCodeQuery,
  getPaymentMethodsQuery,
  getProductByIdQuery,
  getProductBySlugQuery,
  getProductsQuery,
  getShippingMethodsQuery,
  loginMutation,
  logoutMutation,
  refreshCustomerVerificationMutation,
  registerCustomerAccountMutation,
  removeAllOrderLinesMutation,
  removeCouponCodeMutation,
  removeOrderLineMutation,
  requestPasswordResetMutation,
  requestUpdateCustomerEmailAddressMutation,
  resetPasswordMutation,
  searchCatalogQuery,
  setCustomerForOrderMutation,
  setOrderBillingAddressMutation,
  setOrderShippingAddressMutation,
  setOrderShippingMethodMutation,
  transitionOrderToStateMutation,
  updateCustomerAddressMutation,
  updateCustomerEmailAddressMutation,
  updateCustomerMutation,
  updateCustomerPasswordMutation,
  verifyCustomerAccountMutation,
];

void main() {
  final schema = SdlParser.parse(File(_sdlPath).readAsStringSync());
  final documents = [
    for (final source in _documents) GraphqlDocumentParser.parse(source),
  ];
  final generator = GraphqlSliceGenerator(
    schema: schema,
    typeMapper: TypeMapper(customScalars: const {'Money': 'double'}),
  );
  // Two passes: the vocabulary is every schema type (the entity contract from
  // issue 32), while the operations pass narrows its own type closure to what
  // the documents reference. Writing the vocabulary first keeps the whole
  // entity tree; the operations pass only contributes `operations/`.
  final vocabulary = generator.generate(
    const GraphqlSliceConfig(emitDataSources: false),
  );
  final operations = generator.generate(
    GraphqlSliceConfig(documents: documents, emitDataSources: false),
  );

  _write('types', vocabulary.where((file) => file.path.startsWith('types/')));
  _write(
    'operations',
    operations.where((file) => file.path.startsWith('operations/')),
  );

  File('$_entityRoot/exports.dart').writeAsStringSync(
    _barrel(
      'The Vendure entity barrel — every schema entity generated from the\n'
      "/// Vendure Shop API SDL by zuraffa_codegen's GraphQL slice generator\n"
      '/// (Zorphy v3 archetypes; `Money` is the numeric wire scalar), and the\n'
      '/// typed operation descriptors over them.',
      [
        "export 'operations/exports.dart';",
        for (final path in _paths(vocabulary, 'types/'))
          "export 'types/$path';",
      ],
    ),
  );
}

/// Writes [files] under `$_entityRoot/<kind>/`, replacing the previous run.
void _write(String kind, Iterable<GraphqlGeneratedFile> files) {
  final dir = Directory('$_entityRoot/$kind');
  if (dir.existsSync()) {
    for (final entry in dir.listSync()) {
      if (entry is File && entry.path.endsWith('.dart')) entry.deleteSync();
    }
  }
  for (final file in files) {
    final target = File('$_entityRoot/${file.path}');
    target.parent.createSync(recursive: true);
    target.writeAsStringSync(file.content);
  }
  if (kind == 'operations') {
    File('${dir.path}/exports.dart').writeAsStringSync(
      _barrel(
        'The Vendure operation barrel — one pre-printed\n'
        '/// `GraphqlOperation<V, D>` descriptor per executable document the\n'
        '/// commerce layer runs, generated by zuraffa_codegen.',
        [for (final path in _paths(files, 'operations/')) "export '$path';"],
      ),
    );
  }
  stdout.writeln('generated ${files.length} $kind files');
}

/// The generated file names under [prefix], sorted.
List<String> _paths(Iterable<GraphqlGeneratedFile> files, String prefix) =>
    files
        .map((file) => file.path.replaceFirst(prefix, ''))
        .where((path) => path.endsWith('.dart'))
        .toList()
      ..sort();

String _barrel(String description, List<String> exports) {
  final buffer = StringBuffer()
    ..writeln('/// $description')
    ..writeln('library;')
    ..writeln();
  for (final line in exports) {
    buffer.writeln(line);
  }
  return buffer.toString();
}
