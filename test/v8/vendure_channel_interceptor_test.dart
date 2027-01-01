import 'package:test/test.dart';
import 'package:vendure/v8.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

const ZfaMarketContext _europe = ZfaMarketContext(
  languageTag: 'de_AT',
  countryCode: 'AT',
  currencyCode: 'EUR',
  timeZoneId: 'Europe/Vienna',
  isRtl: false,
);

const ZfaMarketContext _turkey = ZfaMarketContext(
  languageTag: 'tr-TR',
  countryCode: 'TR',
  currencyCode: 'TRY',
  timeZoneId: 'Europe/Istanbul',
  isRtl: false,
);

const ZfaMarketContext _emptyCurrency = ZfaMarketContext(
  languageTag: 'de_AT',
  countryCode: 'AT',
  currencyCode: '',
  timeZoneId: 'Europe/Vienna',
  isRtl: false,
);

const VendureConfig _config = VendureConfig(
  endpoint: 'https://shop.example.com/shop-api',
  channelToken: 'channel-eu',
  apiKey: 'key-1',
  appCheckTokenProvider: _appCheck,
);

Future<String?> _appCheck(ZfaContext context) async => 'appcheck-1';

void main() {
  group('VendureChannelInterceptor', () {
    final interceptor = VendureChannelInterceptor(config: _config);
    final context = ZfaContext.root(market: _europe);

    test(
      'C1: stamps the channel, language, api-key and App Check headers',
      () async {
        final headers = await interceptor.headersFor(context);

        expect(headers['vendure-token'], 'channel-eu');
        expect(headers['Accept-Language'], 'de_AT');
        expect(headers['vendure-api-key'], 'key-1');
        expect(headers['X-Firebase-AppCheck'], 'appcheck-1');
      },
    );

    test(
      'C2: a context without a market still gets the channel headers',
      () async {
        final headers = await interceptor.headersFor(ZfaContext.root());

        expect(headers['vendure-token'], 'channel-eu');
        expect(headers.containsKey('Accept-Language'), isFalse);
      },
    );

    test('C3: injects languageCode/currencyCode only when declared', () {
      final declared = interceptor.variablesFor(
        context,
        r'query X($languageCode: LanguageCode, $currencyCode: String) { x }',
        const <String, Object?>{'id': '1'},
      );
      expect(declared, <String, Object?>{
        'id': '1',
        'languageCode': 'de_AT',
        'currencyCode': 'EUR',
      });

      final undeclared = interceptor.variablesFor(
        context,
        'query X { x }',
        const <String, Object?>{'id': '1'},
      );
      expect(undeclared, <String, Object?>{'id': '1'});
    });

    test('C3b: a longer variable sharing the prefix is not a declaration', () {
      // `$languageCodes` / `$currencyCodes` share the prefix but are different
      // variable names — they must NOT trigger an injection.
      final longerLang = interceptor.variablesFor(
        context,
        r'query Q($languageCodes: [LanguageCode!]) { x }',
        const <String, Object?>{'id': '1'},
      );
      expect(longerLang.containsKey('languageCode'), isFalse);

      final longerCur = interceptor.variablesFor(
        context,
        r'query Q($currencyCodes: [String!]) { x }',
        const <String, Object?>{'id': '1'},
      );
      expect(longerCur.containsKey('currencyCode'), isFalse);

      // Positive control: the exact names still inject the market values.
      final exact = interceptor.variablesFor(
        context,
        r'query Q($languageCode: LanguageCode, $currencyCode: String) { x }',
        const <String, Object?>{'id': '1'},
      );
      expect(exact['languageCode'], 'de_AT');
      expect(exact['currencyCode'], 'EUR');
    });

    test('C4: an explicit caller variable wins over the market', () {
      final variables = interceptor.variablesFor(
        context,
        r'query X($languageCode: LanguageCode) { x }',
        const <String, Object?>{'languageCode': 'en'},
      );

      expect(variables['languageCode'], 'en');
    });

    test('C3c: an empty market currency injects no currencyCode', () {
      final emptyCtx = ZfaContext.root(market: _emptyCurrency);
      final declaredEmpty = interceptor.variablesFor(
        emptyCtx,
        r'query Q($currencyCode: String) { x }',
        const <String, Object?>{},
      );
      expect(declaredEmpty.containsKey('currencyCode'), isFalse);

      // Positive control: a market with a currency still injects it.
      final declaredEUR = interceptor.variablesFor(
        context,
        r'query Q($currencyCode: String) { x }',
        const <String, Object?>{},
      );
      expect(declaredEUR['currencyCode'], 'EUR');
    });

    test('C5: the endpoint carries the market language', () {
      final uri = _config.endpointFor(context);

      expect(uri.queryParameters['languageCode'], 'de_AT');
      expect(uri.path, '/shop-api');
    });

    test('C6: the market is read per call, never stored', () async {
      final first = await interceptor.headersFor(context);
      final second = await interceptor.headersFor(
        ZfaContext.root(
          market: const ZfaMarketContext(
            languageTag: 'fr_FR',
            countryCode: 'FR',
            currencyCode: 'EUR',
            timeZoneId: 'Europe/Paris',
            isRtl: false,
          ),
        ),
      );

      expect(first['Accept-Language'], 'de_AT');
      expect(second['Accept-Language'], 'fr_FR');
    });

    test('C8: the endpoint and variables carry the Vendure LanguageCode', () {
      final turkey = ZfaContext.root(market: _turkey);

      expect(_config.endpointFor(turkey).queryParameters['languageCode'], 'tr');
      expect(
        interceptor.variablesFor(
          turkey,
          r'query X($languageCode: LanguageCode) { x }',
          const <String, Object?>{},
        ),
        <String, Object?>{'languageCode': 'tr'},
      );
    });

    test(
      'C9: stamps the country, currency and language market headers',
      () async {
        final headers = await interceptor.headersFor(context);

        expect(headers['Accept-Language'], 'de_AT');
        expect(headers['X-Country-Code'], 'AT');
        expect(headers['X-Currency-Code'], 'EUR');
        expect(headers['X-Language-Code'], 'de_AT');
      },
    );

    test('C10: resolves the channel token per market, concurrently', () async {
      final interceptor = VendureChannelInterceptor(
        config: VendureConfig(
          endpoint: 'https://shop.example.com/shop-api',
          channelToken: 'channel-fallback',
          channelTokenResolver: (context) =>
              'channel-${context.market?.countryCode.toLowerCase()}',
        ),
      );
      final contexts = <ZfaContext>[
        ZfaContext.root(market: _europe),
        ZfaContext.root(market: _turkey),
        ZfaContext.root(
          market: const ZfaMarketContext(
            languageTag: 'pt-BR',
            countryCode: 'BR',
            currencyCode: 'BRL',
            timeZoneId: 'America/Sao_Paulo',
            isRtl: false,
          ),
        ),
        ZfaContext.root(
          market: const ZfaMarketContext(
            languageTag: 'zh-Hant-TW',
            countryCode: 'TW',
            currencyCode: 'TWD',
            timeZoneId: 'Asia/Taipei',
            isRtl: false,
          ),
        ),
      ];

      final headers = await Future.wait(contexts.map(interceptor.headersFor));

      expect(
        headers.map((header) => header['vendure-token']).toList(),
        <String>['channel-at', 'channel-tr', 'channel-br', 'channel-tw'],
      );
      expect(
        headers.map((header) => header['X-Language-Code']).toList(),
        <String>['de_AT', 'tr', 'pt_BR', 'zh_Hant'],
      );
    });

    test('C11: the static channel token is the resolver fallback', () async {
      final interceptor = VendureChannelInterceptor(
        config: VendureConfig(
          endpoint: 'https://shop.example.com/shop-api',
          channelToken: 'channel-static',
          channelTokenResolver: (context) =>
              context.market?.countryCode == 'TR' ? 'channel-tr' : null,
        ),
      );

      final turkey = await interceptor.headersFor(
        ZfaContext.root(market: _turkey),
      );
      final europe = await interceptor.headersFor(context);
      final empty = await VendureChannelInterceptor(
        config: VendureConfig(
          endpoint: 'https://shop.example.com/shop-api',
          channelToken: 'channel-static',
          channelTokenResolver: (context) => '',
        ),
      ).headersFor(context);

      expect(turkey['vendure-token'], 'channel-tr');
      expect(europe['vendure-token'], 'channel-static');
      expect(empty['vendure-token'], 'channel-static');
    });

    test('T1: an empty market currencyCode is not injected when the document declares it', () {
      final emptyCurrency = ZfaContext.root(
        market: const ZfaMarketContext(
          languageTag: 'de_AT',
          countryCode: 'AT',
          currencyCode: '',
          timeZoneId: 'Europe/Vienna',
          isRtl: false,
        ),
      );
      final variables = interceptor.variablesFor(
        emptyCurrency,
        r'query X($currencyCode: String) { x }',
        const <String, Object?>{},
      );

      expect(variables.containsKey('currencyCode'), isFalse);
    });

    test('T2: a non-empty market currency still injects currencyCode', () {
      final variables = interceptor.variablesFor(
        context,
        r'query X($currencyCode: String) { x }',
        const <String, Object?>{},
      );

      expect(variables['currencyCode'], 'EUR');
    });

    test(
      'T3: an empty apiKey sends no api-key header; a non-empty key still does',
      () async {
        final emptyKey = VendureChannelInterceptor(
          config: VendureConfig(
            endpoint: 'https://shop.example.com/shop-api',
            apiKey: '',
          ),
        );

        expect(
          (await emptyKey.headersFor(context)).containsKey('vendure-api-key'),
          isFalse,
        );
        expect(
          (await interceptor.headersFor(context))['vendure-api-key'],
          'key-1',
        );
      },
    );

    test(
      'C7: a throwing App Check provider propagates its Error (not swallowed)',
      () async {
        final throwing = VendureChannelInterceptor(
          config: VendureConfig(
            endpoint: 'https://shop.example.com/shop-api',
            appCheckTokenProvider: (context) async =>
                throw StateError('app check unavailable'),
          ),
        );

        await expectLater(
          throwing.intercept(
            const VendureRequest(
              kind: VendureOperationKind.query,
              document: 'query { x }',
            ),
            context,
            (input, ctx) async =>
                const Ok<VendureResponse, AppFailure>(VendureResponse()),
          ),
          throwsStateError,
        );
      },
    );

    test('C7b: a throwing App Check provider with a plain Exception is a typed failure', () async {
      final throwing = VendureChannelInterceptor(
        config: VendureConfig(
          endpoint: 'https://shop.example.com/shop-api',
          appCheckTokenProvider: (context) async =>
              throw Exception('app check unavailable'),
        ),
      );

      final result = await throwing.intercept(
        const VendureRequest(
          kind: VendureOperationKind.query,
          document: 'query { x }',
        ),
        context,
        (input, ctx) async =>
            const Ok<VendureResponse, AppFailure>(VendureResponse()),
      );

      expect(result.errorOrNull, isA<UnexpectedFailure>());
      expect(result.errorOrNull!.message, contains('app check unavailable'));
    });
  });
}
