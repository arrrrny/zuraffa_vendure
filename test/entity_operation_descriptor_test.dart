// Pins the pre-printed `GraphqlOperation<V, D>` descriptors generated over the
// commerce documents: every operation compiles, its document is the literal
// (unescaped) GraphQL text, and it parses back to the operation it names.
import 'package:test/test.dart';
import 'package:vendure/src/domain/entities/operations/exports.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

/// Every generated descriptor. A new commerce document must be added here
/// with its generated constant, so the set cannot silently shrink.
final List<GraphqlOperation<dynamic, dynamic>> _operations = [
  addItemToOrderOperation,
  addPaymentToOrderOperation,
  adjustOrderLineOperation,
  applyCouponCodeOperation,
  authenticateOperation,
  createCustomerAddressOperation,
  deleteCustomerAddressOperation,
  getActiveChannelOperation,
  getActiveCustomerOperation,
  getActiveOrderOperation,
  getAllUrlEndpointsOperation,
  getAvailableCountriesOperation,
  getChannelListOperation,
  getCollectionsOperation,
  getCurrentUserOperation,
  getFacetOperation,
  getFacetsOperation,
  getNextOrderStatesOperation,
  getOrderByCodeOperation,
  getPaymentMethodsOperation,
  getProductByIdOperation,
  getProductBySlugOperation,
  getProductsOperation,
  getShippingMethodsOperation,
  getUrlEndpointOperation,
  loginOperation,
  logoutOperation,
  refreshCustomerVerificationOperation,
  registerCustomerAccountOperation,
  removeAllOrderLinesOperation,
  removeCouponCodeOperation,
  removeOrderLineOperation,
  requestPasswordResetOperation,
  requestUpdateCustomerEmailAddressOperation,
  resetPasswordOperation,
  searchCatalogOperation,
  setCustomerForOrderOperation,
  setOrderBillingAddressOperation,
  setOrderShippingAddressOperation,
  setOrderShippingMethodOperation,
  transitionOrderToStateOperation,
  updateCustomerAddressOperation,
  updateCustomerEmailAddressOperation,
  updateCustomerOperation,
  updateCustomerPasswordOperation,
  updateUrlEndpointOperation,
  verifyCustomerAccountOperation,
];

void main() {
  test('every commerce document has one descriptor', () {
    expect(_operations, hasLength(47));
    final names = _operations.map((operation) => operation.operationName);
    expect(names.toSet(), hasLength(47), reason: 'operation names are unique');
    expect(names, everyElement(isNotNull));
  });

  test('documents are pre-printed literals, never interpolated', () {
    for (final operation in _operations) {
      final document = operation.document;
      expect(document, isNotEmpty);
      // The emitter escapes `$` in the Dart source; a leftover backslash means
      // the escape leaked into the runtime text (zuraffa_codegen#866).
      expect(document, isNot(contains(r'\$')));
      final parsed = GraphqlDocumentParser.parse(document);
      for (final variable in parsed.operations.single.variables) {
        expect(
          document,
          contains('\$${variable.name}'),
          reason: '${operation.operationName} declares \$${variable.name}',
        );
      }
    }
  });

  test('every document parses back to its operation', () {
    for (final operation in _operations) {
      final parsed = GraphqlDocumentParser.parse(operation.document);
      expect(parsed.operations, hasLength(1));
      expect(parsed.operations.single.name, operation.operationName);
      expect(parsed.operations.single.kind.name, operation.kind.name);
    }
  });
}
