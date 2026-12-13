import 'dart:io';

import 'package:test/test.dart';
import 'package:vendure/vendure.dart';
import 'package:vendure/src/domain/entities/enum_wire.dart';

void main() {
  group('normalizeEnumWireValues', () {
    test('converts Vendure wire values to the Dart enum names', () {
      final normalized =
          normalizeEnumWireValues(<String, dynamic>{
                'currencyCode': 'USD',
                'type': 'Aggregate',
                'errorCode': 'NO_ACTIVE_ORDER_ERROR',
                'languageCode': 'de_AT',
                'defaultLanguageCode': 'as',
                'result': 'NOT_DELETED',
                'filterOperator': 'AND',
              })
              as Map<String, dynamic>;

      expect(normalized['currencyCode'], 'usd');
      expect(normalized['type'], 'aggregate');
      expect(normalized['errorCode'], 'noActiveOrderError');
      expect(normalized['languageCode'], 'deAt');
      expect(normalized['defaultLanguageCode'], 'as_');
      expect(normalized['result'], 'notDeleted');
      expect(normalized['filterOperator'], 'and');
    });

    test('is idempotent: a Dart enum name is left unchanged', () {
      final data = <String, dynamic>{
        'currencyCode': 'usd',
        'type': 'regular',
        'errorCode': 'alreadyLoggedInError',
      };
      expect(normalizeEnumWireValues(data), data);
    });

    test('normalizes enum elements inside a list field', () {
      final normalized =
          normalizeEnumWireValues(<String, dynamic>{
                'permissions': ['ReadCatalog', 'readCatalog', 'CreateProduct'],
                'availableCurrencyCodes': ['USD', 'EUR'],
              })
              as Map<String, dynamic>;

      expect(normalized['permissions'], [
        'readCatalog',
        'readCatalog',
        'createProduct',
      ]);
      expect(normalized['availableCurrencyCodes'], ['usd', 'eur']);
    });

    test('leaves a plain String field that shares an enum field name', () {
      // Country.type (and the custom-field configs' type) is a String, not an
      // enum: `country` spells no enum member, so it survives untouched.
      expect(normalizeEnumWireValues(<String, dynamic>{'type': 'country'}), {
        'type': 'country',
      });
    });

    test('never rewrites inside free-form maps', () {
      final data = <String, dynamic>{
        'customFields': {
          'type': 'IMAGE',
          'currencyCode': 'USD',
        },
        'metadata': {'result': 'DELETED'},
      };
      expect(normalizeEnumWireValues(data), data);
    });

    test('recurses into nested entities and lists of entities', () {
      final normalized =
          normalizeEnumWireValues(<String, dynamic>{
                'activeOrder': {
                  'currencyCode': 'EUR',
                  'lines': [
                    {'type': 'PROMOTION', 'currencyCode': 'EUR'},
                  ],
                },
              })
              as Map<String, dynamic>;

      expect(normalized['activeOrder'], {
        'currencyCode': 'eur',
        'lines': [
          {'type': 'promotion', 'currencyCode': 'eur'},
        ],
      });
    });

    test('a normalized payload decodes through the zorphy entity codec', () {
      final normalized =
          normalizeEnumWireValues(<String, dynamic>{
                'errorCode': 'ALREADY_LOGGED_IN_ERROR',
                'message': 'already logged in',
              })
              as Map<String, dynamic>;

      final decoded = AlreadyLoggedInError.fromWire(normalized).getOrThrow();
      expect(decoded.errorCode, ErrorCode.alreadyLoggedInError);
    });
  });

  group('enumValuesByJsonKey stays in step with the generated codecs', () {
    test('every generated enum field is registered with its enum type', () {
      final registered = <String, Set<String>>{
        for (final entry in enumValuesByJsonKey.entries)
          entry.key: entry.value
              .map((value) => value.runtimeType.toString())
              .toSet(),
      };
      final knownEnums = registered.values.expand((types) => types).toSet();

      final fieldPattern = RegExp(
        r'ZorphyField<\w+,\s*(?:List<)?(\w+)>?\??>\s+(\w+)\s*=',
      );
      final generated = <String, Set<String>>{};
      for (final entity
          in Directory('lib/src/domain/entities').listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.zorphy.dart')) continue;
        for (final match in fieldPattern.allMatches(entity.readAsStringSync())) {
          final type = match.group(1)!;
          if (!knownEnums.contains(type)) continue;
          generated.putIfAbsent(match.group(2)!, () => <String>{}).add(type);
        }
      }

      expect(generated, isNotEmpty);
      for (final entry in generated.entries) {
        expect(
          registered[entry.key],
          containsAll(entry.value),
          reason:
              'enum field `${entry.key}` is generated with ${entry.value} '
              'but enumValuesByJsonKey does not list it',
        );
      }
    });
  });
}
