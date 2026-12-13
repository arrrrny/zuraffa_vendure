import 'package:test/test.dart';
import 'package:vendure/vendure.dart';

/// Characterization: a `ZorphyPatch` round-trips a nested archetype through
/// the wire form.
///
/// The patch codec encodes a nested field with the archetype's `toWire()`
/// (`AddressPatch.toWire` writes `country: country.toWire()`) and decodes it
/// back through the archetype's `fromWire` (`AddressPatch.fromWire` calls
/// `Country.fromWire`). This pins that both halves agree, so a future emitter
/// change that makes them drift is caught here instead of by a consumer.
void main() {
  group('ZorphyPatch wire round-trip for a nested entity', () {
    test('AddressPatch country survives toWire -> fromWire', () {
      final country = Country.fromTrusted(
        code: 'US',
        createdAt: DateTime.utc(2026, 1, 1),
        enabled: true,
        id: 'country-us',
        languageCode: LanguageCode.en,
        name: 'United States',
        translations: const <RegionTranslation>[],
        type: 'country',
        updatedAt: DateTime.utc(2026, 1, 2),
      );
      final patch = AddressPatch().withCountry(country);

      final wire = patch.toWire();
      expect(wire['country'], isA<Map<String, Object?>>());

      final decoded = AddressPatch.fromWire(wire).getOrThrow();
      expect(decoded.country.isSet, isTrue);
      expect(decoded.country.valueOrNull, equals(country));
    });
  });
}
