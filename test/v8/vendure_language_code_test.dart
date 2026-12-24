import 'package:test/test.dart';
import 'package:vendure/v8.dart';

void main() {
  group('vendureLanguageCodeFor', () {
    test('maps the documented BCP-47 examples to Vendure LanguageCode', () {
      expect(vendureLanguageCodeFor('zh-Hant-TW'), 'zh_Hant');
      expect(vendureLanguageCodeFor('zh-Hans-CN'), 'zh_Hans');
      expect(vendureLanguageCodeFor('pt-BR'), 'pt_BR');
      expect(vendureLanguageCodeFor('tr-TR'), 'tr');
      expect(vendureLanguageCodeFor('en-US'), 'en');
    });

    test('keeps a regional variant Vendure defines', () {
      expect(vendureLanguageCodeFor('de-AT'), 'de_AT');
      expect(vendureLanguageCodeFor('de-CH'), 'de_CH');
      expect(vendureLanguageCodeFor('pt-PT'), 'pt_PT');
      expect(vendureLanguageCodeFor('es-MX'), 'es_MX');
    });

    test('infers the Chinese script from the region', () {
      expect(vendureLanguageCodeFor('zh-TW'), 'zh_Hant');
      expect(vendureLanguageCodeFor('zh-CN'), 'zh_Hans');
      expect(vendureLanguageCodeFor('zh'), 'zh');
    });

    test('normalizes underscore tags and casing', () {
      expect(vendureLanguageCodeFor('de_AT'), 'de_AT');
      expect(vendureLanguageCodeFor('ZH_hant_tw'), 'zh_Hant');
      expect(vendureLanguageCodeFor('PT-br'), 'pt_BR');
    });

    test('falls back to the primary language', () {
      expect(vendureLanguageCodeFor('fr-FR'), 'fr');
      expect(vendureLanguageCodeFor('tr'), 'tr');
      expect(vendureLanguageCodeFor('xx-YY'), 'en');
      expect(vendureLanguageCodeFor(''), '');
    });

    test('falls back to en for a language Vendure does not define', () {
      // Vendure defines `nb`, not `no`.
      expect(vendureLanguageCodeFor('no-NO'), 'en');
      expect(vendureLanguageCodeFor('tlh'), 'en');
      expect(vendureLanguageCodeFor('xx-YY'), 'en');
    });
  });
}
