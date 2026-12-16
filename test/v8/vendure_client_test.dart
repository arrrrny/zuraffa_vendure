import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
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

const VendureConfig _config = VendureConfig(
  endpoint: 'https://shop.example.com/shop-api',
  channelToken: 'channel-eu',
);

final ZfaContext _context = ZfaContext.root(market: _europe);

/// A client plus the session interceptor it runs, so a test can seed or read
/// the session.
({VendureClient client, VendureSessionInterceptor session}) _build(
  MockClient httpClient, {
  VendureConfig config = _config,
  VendureMemoryCredentialStore? store,
}) {
  final session = VendureSessionInterceptor(
    credentialStore: store ?? VendureMemoryCredentialStore(),
    owner: Object(),
  );
  return (
    client: VendureClient(
      config: config,
      httpClient: httpClient,
      channelInterceptor: VendureChannelInterceptor(config: config),
      sessionInterceptor: session,
    ),
    session: session,
  );
}

void main() {
  group('VendureClient', () {
    test('K1: sends the document, variables and channel context', () async {
      late http.Request sent;
      final built = _build(
        MockClient((request) async {
          sent = request;
          return http.Response('{"data": {"activeOrder": {"id": "o1"}}}', 200);
        }),
      );

      final result = await built.client.query<Map<String, dynamic>>(
        r'query Active($languageCode: LanguageCode) {'
        ' activeOrder { id } }',
        variables: <String, dynamic>{'id': '1'},
        context: _context,
        parse: (data) => data['activeOrder'] as Map<String, dynamic>,
      );

      expect(result.valueOrNull, <String, dynamic>{'id': 'o1'});
      expect(sent.headers['vendure-token'], 'channel-eu');
      expect(sent.headers['accept-language'], 'de_AT');
      expect(sent.url.queryParameters['languageCode'], 'de_AT');
      final body = jsonDecode(sent.body) as Map<String, dynamic>;
      expect(body['query'], contains('activeOrder'));
      expect(body['variables'], <String, dynamic>{
        'id': '1',
        'languageCode': 'de_AT',
      });
    });

    test('K2: a restored session rides as a Bearer header', () async {
      late http.Request sent;
      final built = _build(
        MockClient((request) async {
          sent = request;
          return http.Response('{"data": {"ok": true}}', 200);
        }),
        store: VendureMemoryCredentialStore(<String, String>{
          'vendure.authToken': 'persisted',
        }),
      );
      await built.session.restore();

      await built.client.query<bool>(
        'query { ok }',
        context: _context,
        parse: (data) => data['ok'] as bool,
      );

      expect(sent.headers['Authorization'], 'Bearer persisted');
    });

    test('K3: captures the rotated token from the response', () async {
      final built = _build(
        MockClient(
          (request) async => http.Response(
            '{"data": {"ok": true}}',
            200,
            headers: <String, String>{'vendure-auth-token': 'rotated'},
          ),
        ),
      );

      await built.client.query<bool>(
        'query { ok }',
        context: _context,
        parse: (data) => data['ok'] as bool,
      );

      expect(built.session.state.value.authToken, 'rotated');
      expect(built.client.session.value.authToken, 'rotated');
    });

    test('K4: an HTTP 401 is a typed unauthenticated failure', () async {
      final built = _build(
        MockClient(
          (request) async =>
              http.Response('{"errors": [{"message": "not logged in"}]}', 401),
        ),
      );

      final result = await built.client.query<bool>(
        'query { ok }',
        context: _context,
        parse: (data) => data['ok'] as bool,
      );

      expect(result.errorOrNull, isA<UnauthenticatedFailure>());
      expect(result.errorOrNull!.code, '401');
    });

    test('K5: an HTTP 500 is a typed network failure', () async {
      final built = _build(
        MockClient(
          (request) async =>
              http.Response('{"errors": [{"message": "boom"}]}', 500),
        ),
      );

      final result = await built.client.query<bool>(
        'query { ok }',
        context: _context,
        parse: (data) => data['ok'] as bool,
      );

      expect(result.errorOrNull, isA<NetworkFailure>());
      expect(result.errorOrNull!.message, contains('boom'));
    });

    test('K6: a non-JSON body is a typed boundary violation', () async {
      final built = _build(
        MockClient(
          (request) async => http.Response('<html>challenge</html>', 200),
        ),
      );

      final result = await built.client.query<bool>(
        'query { ok }',
        context: _context,
        parse: (data) => data['ok'] as bool,
      );

      expect(result.errorOrNull, isA<BoundaryViolationFailure>());
    });

    test('K7: a parse throw is a typed boundary violation', () async {
      final built = _build(
        MockClient(
          (request) async => http.Response('{"data": {"ok": 1}}', 200),
        ),
      );

      final result = await built.client.query<bool>(
        'query { ok }',
        context: _context,
        parse: (data) => data['ok'] as bool,
      );

      expect(result.errorOrNull, isA<BoundaryViolationFailure>());
    });

    test('K8: GraphQL errors without data are a typed failure', () async {
      final built = _build(
        MockClient(
          (request) async => http.Response(
            '{"errors": [{"message": "no session",'
            ' "extensions": {"code": "UNAUTHENTICATED"}}]}',
            200,
          ),
        ),
      );

      final result = await built.client.query<bool>(
        'query { ok }',
        context: _context,
        parse: (data) => data['ok'] as bool,
      );

      expect(result.errorOrNull, isA<UnauthenticatedFailure>());
    });

    test('K9: subscribe without a transport is a typed failure', () async {
      final built = _build(
        MockClient((request) async => http.Response('', 200)),
      );

      final results = await built.client
          .subscribe<bool>(
            'subscription { ok }',
            context: _context,
            parse: (data) => data['ok'] as bool,
          )
          .toList();

      expect(results, hasLength(1));
      expect(results.single.errorOrNull, isA<UnexpectedFailure>());
      expect(results.single.errorOrNull!.code, 'subscriptions_unconfigured');
    });

    test('K10: a cancelled context never reaches the network', () async {
      var called = false;
      final built = _build(
        MockClient((request) async {
          called = true;
          return http.Response('{"data": {"ok": true}}', 200);
        }),
      );
      final cancellation = CancellationToken();
      cancellation.cancel('test cancelled');
      final context = ZfaContext.root(
        market: _europe,
        cancellation: cancellation,
      );

      final result = await built.client.query<bool>(
        'query { ok }',
        context: context,
        parse: (data) => data['ok'] as bool,
      );

      expect(result.errorOrNull, isA<CancelledFailure>());
      expect(called, isFalse);
    });

    test('K11: a slow answer is a typed timeout', () async {
      final built = _build(
        MockClient((request) => Completer<http.Response>().future),
        config: const VendureConfig(
          endpoint: 'https://shop.example.com/shop-api',
          timeout: Duration(milliseconds: 50),
        ),
      );

      final result = await built.client.query<bool>(
        'query { ok }',
        context: _context,
        parse: (data) => data['ok'] as bool,
      );

      expect(result.errorOrNull, isA<TimeoutFailure>());
    });

    test('K12: two clients keep separate sessions (no static state)', () async {
      final first = _build(
        MockClient(
          (request) async => http.Response('{"data": {"ok": 1}}', 200),
        ),
      );
      final second = _build(
        MockClient(
          (request) async => http.Response('{"data": {"ok": 2}}', 200),
        ),
      );
      await first.session.capture(<String, String>{
        'vendure-auth-token': 'first-token',
      });

      expect(first.client.session.value.authToken, 'first-token');
      expect(second.client.session.value.authToken, isNull);
    });
  });
}
