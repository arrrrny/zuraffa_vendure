// Pins the customer-auth mutation documents against their decoders: every
// boolean mutation document selects a bare `success` Boolean (a leaf, not an
// object), and the matching decoder reads exactly that field — the
// document ↔ decoder agreement #94 pins for the tax-rate field.
import 'package:test/test.dart';
import 'package:vendure/testing.dart';
import 'package:vendure/vendure.dart';
import 'package:vendure/src/v8/commerce/vendure_commerce_documents.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document.dart';
import 'package:zuraffa_core/runtime.dart';

ZfaContext contextOf(FakeVendureClient client) =>
    ZfaContext.root(clock: client.clock);

T valueOf<T>(Result<T, AppFailure> result) => switch (result) {
  Ok<T, AppFailure>(:final value) => value,
  Err<T, AppFailure>(:final failure) => throw TestFailure('$failure'),
};

AppFailure failureOf<T>(Result<T, AppFailure> result) => switch (result) {
  Ok<T, AppFailure>(:final value) => throw TestFailure(
    'expected a failure, got $value',
  ),
  Err<T, AppFailure>(:final failure) => failure,
};

/// The field selection [name] takes in [set], or fails when absent.
GraphqlFieldNode _field(GraphqlSelectionSet set, String name) => set.selections
    .whereType<GraphqlFieldNode>()
    .singleWhere((f) => f.responseKey == name);

void main() {
  group('customer-auth documents select a bare success Boolean', () {
    test('logout selects logout { success } with a leaf Boolean', () {
      final operation = GraphqlDocumentParser.parse(logoutMutation)
          .operations
          .single;
      final logout = _field(operation.selection, 'logout');
      expect(logout.selection, isNotNull, reason: 'logout is an object');
      final success = _field(logout.selection!, 'success');
      expect(
        success.selection,
        isNull,
        reason: 'success must be a leaf Boolean, not a nested object',
      );
    });

    test(
      'deleteCustomerAddress selects Success { success } with a leaf Boolean',
      () {
        final operation = GraphqlDocumentParser.parse(
          deleteCustomerAddressMutation,
        ).operations.single;
        final remove = _field(operation.selection, 'deleteCustomerAddress');
        expect(
          remove.selection,
          isNotNull,
          reason: 'deleteCustomerAddress is an object',
        );
        final inline = remove.selection!.selections
            .whereType<GraphqlInlineFragmentNode>()
            .single;
        expect(inline.onType, 'Success');
        final success = _field(inline.selection, 'success');
        expect(
          success.selection,
          isNull,
          reason: 'success must be a leaf Boolean, not a nested object',
        );
      },
    );
  });

  group('document ↔ decoder agreement', () {
    test('logout decodes the envelope the document selects', () async {
      final ok = FakeVendureClient();
      ok.server.set('logout', {'success': true});
      expect(
        valueOf(
          await ok.commerce.auth.logout(
            vendureIntent(VendureCommerceOperation.logout),
            contextOf(ok),
          ),
        ),
        isTrue,
      );

      final no = FakeVendureClient();
      no.server.set('logout', {'success': false});
      expect(
        valueOf(
          await no.commerce.auth.logout(
            vendureIntent(VendureCommerceOperation.logout),
            contextOf(no),
          ),
        ),
        isFalse,
      );

      final malformed = FakeVendureClient();
      malformed.server.set('logout', 'not-an-envelope');
      expect(
        failureOf(
          await malformed.commerce.auth.logout(
            vendureIntent(VendureCommerceOperation.logout),
            contextOf(malformed),
          ),
        ).code,
        'vendure.boundary',
      );
    });

    test('deleteAddress decodes the envelope the document selects', () async {
      final ok = FakeVendureClient();
      ok.server.set('deleteCustomerAddress', {'success': true});
      expect(
        valueOf(
          await ok.commerce.customer.deleteAddress(
            vendureIntent(VendureCommerceOperation.deleteAddress),
            contextOf(ok),
          ),
        ),
        isTrue,
      );

      final no = FakeVendureClient();
      no.server.set('deleteCustomerAddress', {'success': false});
      expect(
        valueOf(
          await no.commerce.customer.deleteAddress(
            vendureIntent(VendureCommerceOperation.deleteAddress),
            contextOf(no),
          ),
        ),
        isFalse,
      );

      final err = FakeVendureClient();
      err.server.set('deleteCustomerAddress', <String, Object?>{
        '__typename': 'NotAuthenticatedError',
        'errorCode': 'NOT_AUTHENTICATED_ERROR',
        'message': 'no session',
      });
      expect(
        failureOf(
          await err.commerce.customer.deleteAddress(
            vendureIntent(VendureCommerceOperation.deleteAddress),
            contextOf(err),
          ),
        ),
        isA<UnauthenticatedFailure>(),
      );
    });

    test('resetPassword spreads only types the shop schema defines', () {
      expect(
        resetPasswordMutation,
        contains('... on PasswordValidationError {'),
      );
      expect(
        resetPasswordMutation,
        isNot(contains('PasswordValidationFailedError')),
      );
      expect(resetPasswordMutation, contains('... on CurrentUser {'));
    });
  });
}
