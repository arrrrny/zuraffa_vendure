// The generated vocabulary's wire behavior: enums decode by their exact
// Vendure wire names, entities decode through their Zorphy v3 boundary codecs,
// error unions decode by `__typename`, and money fields decode Vendure's
// numeric `Money` scalar.
//
// Imports the entity libraries directly (not the package barrel) so this
// slice runs independently of the v8 runtime's own state.
import 'package:test/test.dart';
import 'package:vendure/src/domain/entities/types/add_payment_to_order_result.dart';
import 'package:vendure/src/domain/entities/types/already_logged_in_error.dart';
import 'package:vendure/src/domain/entities/types/currency_code.dart';
import 'package:vendure/src/domain/entities/types/error_code.dart';
import 'package:vendure/src/domain/entities/types/order_type.dart';
import 'package:vendure/src/domain/entities/types/surcharge.dart';

void main() {
  group('generated enum wire codecs', () {
    test('a Vendure wire value decodes to its enum member and back', () {
      expect(CurrencyCode.fromWire('USD'), CurrencyCode.USD);
      expect(CurrencyCode.USD.toWire(), 'USD');
      expect(OrderType.fromWire('Regular'), OrderType.Regular);
      expect(
        ErrorCode.fromWire('ALREADY_LOGGED_IN_ERROR'),
        ErrorCode.ALREADY_LOGGED_IN_ERROR,
      );
    });

    test('an unknown wire value is an ArgumentError', () {
      expect(
        () => CurrencyCode.fromWire('NOT_A_CURRENCY'),
        throwsArgumentError,
      );
    });
  });

  group('generated entity boundary codecs', () {
    test('an error entity decodes from its wire map', () {
      final decoded = AlreadyLoggedInError.fromWire(<String, Object?>{
        'errorCode': 'ALREADY_LOGGED_IN_ERROR',
        'message': 'already logged in',
      }).getOrThrow();

      expect(decoded.errorCode, ErrorCode.ALREADY_LOGGED_IN_ERROR);
      expect(decoded.message, 'already logged in');
    });

    test('an error union decodes by __typename into its variant', () {
      final decoded = decodeAddPaymentToOrderResultFromGraphqlWire(
        <String, Object?>{
          '__typename': 'OrderPaymentStateError',
          'errorCode': 'ORDER_PAYMENT_STATE_ERROR',
          'message': 'the order is not in a payable state',
        },
      ).getOrThrow();

      expect(decoded, isA<AddPaymentToOrderResultOrderPaymentStateError>());
      final variant = decoded as AddPaymentToOrderResultOrderPaymentStateError;
      expect(
        variant.orderPaymentStateError.errorCode,
        ErrorCode.ORDER_PAYMENT_STATE_ERROR,
      );
    });

    test('a money-bearing entity decodes Vendure numeric Money', () {
      // Vendure's `Money` scalar is an IEEE-754 number on the wire (the
      // currency is the channel's, never in the payload) — see the SDL's
      // `scalar Money`. Decode the shape a real server sends.
      final decoded = Surcharge.fromWire(<String, Object?>{
        'createdAt': '2026-01-01T00:00:00Z',
        'description': 'card fee',
        'id': 'surcharge-1',
        'price': 1234,
        'priceWithTax': 1500,
        'sku': null,
        'taxLines': <Object?>[
          <String, Object?>{'description': 'tax', 'taxRate': 0.2},
        ],
        'taxRate': 0.2,
        'updatedAt': '2026-01-01T00:00:00Z',
      }).getOrThrow();

      expect(decoded.price, 1234.0);
      expect(decoded.priceWithTax, 1500.0);
    });
  });
}
