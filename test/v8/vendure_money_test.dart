import 'package:test/test.dart';
import 'package:vendure/v8.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

void main() {
  group('Vendure Money <-> ZfaMoney', () {
    // The same raw minor-unit number across every ISO-4217 exponent the
    // helper must support: 0 (JPY), 2 (USD), 3 (KWD), 4 (CLF). The amount is
    // never rescaled: a minor unit is a minor unit whatever the exponent.
    const cases = <(String, int)>[
      ('JPY', 0),
      ('USD', 2),
      ('KWD', 3),
      ('CLF', 4),
    ];

    for (final (code, exponent) in cases) {
      test('$code ($exponent decimals) keeps the minor units exact', () {
        final money = vendureMoneyToZfaMoney(1234, code);

        expect(money.amountMinor, 1234);
        expect(money.currencyCode, code);
        expect(money.minorUnitDigits, exponent);
        expect(zfaMoneyToVendureMinor(money), 1234);
      });
    }

    test('accepts the double the generated Money vocabulary produces', () {
      final money = vendureMoneyToZfaMoney(1234.0, 'USD');

      expect(money.amountMinor, 1234);
      expect(money.currencyCode, 'USD');
    });

    test('round-trips every exponent through both directions', () {
      for (final (code, exponent) in cases) {
        final original = ZfaMoney(amountMinor: 987654, currencyCode: code);

        final bridged = vendureMoneyToZfaMoney(
          zfaMoneyToVendureMinor(original),
          code,
        );

        expect(bridged, original, reason: '$code ($exponent decimals)');
      }
    });

    test('normalizes the currency code to upper case', () {
      expect(vendureMoneyToZfaMoney(1, 'jpy').currencyCode, 'JPY');
    });

    test('rejects a fractional minor unit instead of truncating it', () {
      expect(() => vendureMoneyToZfaMoney(12.5, 'USD'), throwsArgumentError);
    });

    test('rejects a non-finite amount', () {
      expect(
        () => vendureMoneyToZfaMoney(double.nan, 'USD'),
        throwsArgumentError,
      );
      expect(
        () => vendureMoneyToZfaMoney(double.infinity, 'USD'),
        throwsArgumentError,
      );
    });

    test('rejects an empty currency code', () {
      expect(() => vendureMoneyToZfaMoney(1, '  '), throwsArgumentError);
    });
  });
}
