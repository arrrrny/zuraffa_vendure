import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:vendure/v8.dart' hide GraphqlOperation;
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

/// Test shorthand: run [document] through the port as a query, decoding with
/// [parse]. It builds the [GraphqlOperation] the port contract takes.
extension on VendureClient {
  Future<Result<GraphqlResponseEnvelope<T>, AppFailure>> query<T>(
    String document, {
    Map<String, Object?> variables = const <String, Object?>{},
    required ZfaContext context,
    required T Function(Map<String, Object?> data) parse,
  }) => execute(
    GraphqlOperation<Map<String, Object?>, T>(
      document: document,
      decodeData: (Map<String, Object?> data) => BoundaryOk<T>(parse(data)),
    ),
    variables: variables,
    context: context,
  );
}

const ZfaMarketContext _europe = ZfaMarketContext(
  languageTag: 'de_AT',
  countryCode: 'AT',
  currencyCode: 'EUR',
  timeZoneId: 'Europe/Vienna',
  isRtl: false,
);

const ZfaMarketContext _america = ZfaMarketContext(
  languageTag: 'en_US',
  countryCode: 'US',
  currencyCode: 'USD',
  timeZoneId: 'America/New_York',
  isRtl: false,
);

const VendureConfig _config = VendureConfig(
  endpoint: 'https://shop.example.com/shop-api',
  channelToken: 'channel-eu',
);

final ZfaContext _context = ZfaContext.root(market: _europe);

/// A subscription port that records what the client handed it.
final class _RecordingSubscriptionPort implements GraphqlPort {
  String? document;
  Map<String, Object?>? variables;
  ZfaContext? context;

  @override
  Stream<Result<GraphqlResponseEnvelope<TData>, AppFailure>>
  subscribe<TVariables, TData>(
    GraphqlOperation<TVariables, TData> operation, {
    TVariables? variables,
    required ZfaContext context,
  }) {
    document = operation.document;
    this.variables = operation.encode(variables);
    this.context = context;
    final decoded = operation.decodeData(<String, Object?>{'ok': true});
    return switch (decoded) {
      BoundaryOk<TData>(:final value) =>
        Stream<Result<GraphqlResponseEnvelope<TData>, AppFailure>>.value(
          Ok<GraphqlResponseEnvelope<TData>, AppFailure>(
            GraphqlResponseEnvelope<TData>(data: value),
          ),
        ),
      BoundaryErr<TData>() =>
        Stream<Result<GraphqlResponseEnvelope<TData>, AppFailure>>.value(
          Err<GraphqlResponseEnvelope<TData>, AppFailure>(
            AppFailure.unexpected(message: 'decode failed'),
          ),
        ),
    };
  }

  @override
  Future<Result<GraphqlResponseEnvelope<TData>, AppFailure>>
  execute<TVariables, TData>(
    GraphqlOperation<TVariables, TData> operation, {
    TVariables? variables,
    required ZfaContext context,
  }) => throw UnsupportedError('execute is not the port under test');
}

/// A client plus the session interceptor it runs, so a test can seed or read
/// the session.
({VendureClient client, VendureSessionInterceptor session}) _build(
  MockClient httpClient, {
  VendureConfig config = _config,
  VendureMemoryCredentialProvider? store,
  GraphqlPort? subscriptionPort,
}) {
  final session = VendureSessionInterceptor(
    credentialStore: store ?? VendureMemoryCredentialProvider(),
    owner: Object(),
  );
  return (
    client: VendureClient(
      config: config,
      httpClient: httpClient,
      channelInterceptor: VendureChannelInterceptor(config: config),
      sessionInterceptor: session,
      subscriptionPort: subscriptionPort,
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

      expect(result.valueOrNull?.data, <String, dynamic>{'id': 'o1'});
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
        store: VendureMemoryCredentialProvider(<String, String>{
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
          .subscribe(
            GraphqlOperation<Map<String, Object?>, bool>(
              document: 'subscription { ok }',
              decodeData: (data) => BoundaryOk(data['ok'] as bool),
            ),
            context: _context,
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

    test(
      'K13: a subscription reaches the port with the market variables',
      () async {
        var httpCalled = false;
        final port = _RecordingSubscriptionPort();
        final built = _build(
          MockClient((request) async {
            httpCalled = true;
            return http.Response('{"data": {"ok": true}}', 200);
          }),
          store: VendureMemoryCredentialProvider(<String, String>{
            'vendure.authToken': 'persisted',
          }),
          subscriptionPort: port,
        );
        await built.session.restore();

        final results = await built.client
            .subscribe(
              GraphqlOperation<Map<String, Object?>, bool>(
                document:
                    r'subscription Watch($languageCode: LanguageCode) { ok }',
                decodeData: (data) => BoundaryOk(data['ok'] as bool),
              ),
              context: _context,
            )
            .toList();

        expect(results.single.valueOrNull?.data, isTrue);
        expect(port.document, contains('Watch'));
        expect(port.variables, <String, Object?>{'languageCode': 'de_AT'});
        expect(port.context, same(_context));
        // A subscription never borrows the HTTP pipeline: its auth rides the
        // WebSocket connection_init payload, not this port's HTTP request.
        expect(httpCalled, isFalse);
      },
    );

    test(
      'K14: a non-JSON 401 is unauthenticated, not a boundary violation',
      () async {
        final built = _build(
          MockClient(
            (request) async => http.Response('<html>login</html>', 401),
          ),
        );

        final result = await built.client.query<bool>(
          'query { ok }',
          context: _context,
          parse: (data) => data['ok'] as bool,
        );

        expect(result.errorOrNull, isA<UnauthenticatedFailure>());
        expect(result.errorOrNull!.code, '401');
        expect(result.errorOrNull!.isRetryable, isFalse);
      },
    );

    test('K15: a non-JSON 429 is a rate-limit failure', () async {
      final built = _build(
        MockClient(
          (request) async => http.Response('<html>slow down</html>', 429),
        ),
      );

      final result = await built.client.query<bool>(
        'query { ok }',
        context: _context,
        parse: (data) => data['ok'] as bool,
      );

      expect(result.errorOrNull, isA<RateLimitFailure>());
    });

    test('K16: a non-JSON 502 is a network failure', () async {
      final built = _build(
        MockClient(
          (request) async => http.Response('<html>bad gateway</html>', 502),
        ),
      );

      final result = await built.client.query<bool>(
        'query { ok }',
        context: _context,
        parse: (data) => data['ok'] as bool,
      );

      expect(result.errorOrNull, isA<NetworkFailure>());
      expect(result.errorOrNull!.isRetryable, isTrue);
    });

    test('K17: the operation name reaches the HTTP body', () async {
      final bodies = <Map<String, dynamic>>[];
      final built = _build(
        MockClient((request) async {
          bodies.add(jsonDecode(request.body) as Map<String, dynamic>);
          return http.Response('{"data": {"ok": true}}', 200);
        }),
      );

      await built.client.execute(
        GraphqlOperation<Map<String, Object?>, bool>(
          document: 'query First { ok } query Second { ok }',
          operationName: 'Second',
          decodeData: (data) => BoundaryOk(data['ok'] as bool),
        ),
        context: _context,
      );
      await built.client.query<bool>(
        'query { ok }',
        context: _context,
        parse: (data) => data['ok'] as bool,
      );

      expect(bodies.first['operationName'], 'Second');
      expect(bodies.last.containsKey('operationName'), isFalse);
    });

    test('K18: a non-map variable type without an encoder is a typed '
        'failure', () async {
      var called = false;
      final built = _build(
        MockClient((request) async {
          called = true;
          return http.Response('{"data": {"ok": true}}', 200);
        }),
      );

      final result = await built.client.execute(
        GraphqlOperation<List<int>, bool>(
          document: 'query { ok }',
          decodeData: (data) => BoundaryOk(data['ok'] as bool),
        ),
        variables: <int>[1, 2],
        context: _context,
      );

      expect(result.errorOrNull, isA<UnexpectedFailure>());
      expect(result.errorOrNull!.message, contains('encodeVariables'));
      expect(called, isFalse);
    });

    test('K19: an HTTP 401 clears the restored session', () async {
      final store = VendureMemoryCredentialProvider(<String, String>{
        'vendure.authToken': 'stale',
      });
      final built = _build(
        MockClient(
          (request) async =>
              http.Response('{"errors": [{"message": "not logged in"}]}', 401),
        ),
        store: store,
      );
      await built.session.restore();
      expect(built.session.state.value.isAuthenticated, isTrue);

      final result = await built.client.query<bool>(
        'query { ok }',
        context: _context,
        parse: (data) => data['ok'] as bool,
      );

      expect(result.errorOrNull, isA<UnauthenticatedFailure>());
      expect(built.session.state.value.isAuthenticated, isFalse);
      expect((await store.read('vendure.authToken')).valueOrNull, isNull);
    });

    test(
      'K20: a GraphQL UNAUTHENTICATED clears the restored session',
      () async {
        final store = VendureMemoryCredentialProvider(<String, String>{
          'vendure.authToken': 'stale',
        });
        final built = _build(
          MockClient(
            (request) async => http.Response(
              '{"errors": [{"message": "no session",'
              ' "extensions": {"code": "UNAUTHENTICATED"}}]}',
              200,
            ),
          ),
          store: store,
        );
        await built.session.restore();

        final result = await built.client.query<bool>(
          'query { ok }',
          context: _context,
          parse: (data) => data['ok'] as bool,
        );

        expect(result.errorOrNull, isA<UnauthenticatedFailure>());
        expect(built.session.state.value.isAuthenticated, isFalse);
        expect((await store.read('vendure.authToken')).valueOrNull, isNull);
      },
    );

    test('K21: subscription connection params carry the session, '
        'channel and market', () async {
      final built = _build(
        MockClient((request) async => http.Response('', 200)),
        store: VendureMemoryCredentialProvider(<String, String>{
          'vendure.authToken': 'persisted',
        }),
        subscriptionPort: _RecordingSubscriptionPort(),
      );
      await built.session.restore();
      await built.client
          .subscribe(
            GraphqlOperation<Map<String, Object?>, bool>(
              document: 'subscription { ok }',
              decodeData: (data) => BoundaryOk(data['ok'] as bool),
            ),
            context: _context,
          )
          .toList();

      final params = await built.client.subscriptionConnectionParams();

      expect(params['Authorization'], 'Bearer persisted');
      expect(params['vendure-token'], 'channel-eu');
      expect(params['Accept-Language'], 'de_AT');
    });

    test(
      'K22: subscription connection params refresh on a token rotation',
      () async {
        final built = _build(
          MockClient((request) async => http.Response('', 200)),
          store: VendureMemoryCredentialProvider(<String, String>{
            'vendure.authToken': 'persisted',
          }),
          subscriptionPort: _RecordingSubscriptionPort(),
        );
        await built.session.restore();
        await built.client
            .subscribe(
              GraphqlOperation<Map<String, Object?>, bool>(
                document: 'subscription { ok }',
                decodeData: (data) => BoundaryOk(data['ok'] as bool),
              ),
              context: _context,
            )
            .toList();
        expect(
          (await built.client.subscriptionConnectionParams())['Authorization'],
          'Bearer persisted',
        );

        await built.session.capture(<String, String>{
          'vendure-auth-token': 'rotated',
        });

        expect(
          (await built.client.subscriptionConnectionParams())['Authorization'],
          'Bearer rotated',
        );
      },
    );

    test(
      'K23: a second subscription in another channel is refused, not rebound',
      () async {
        final port = _RecordingSubscriptionPort();
        final built = _build(
          MockClient((request) async => http.Response('', 200)),
          config: VendureConfig(
            endpoint: 'https://shop.example.com/shop-api',
            channelTokenResolver: (context) =>
                context.market?.countryCode == 'US'
                ? 'channel-us'
                : 'channel-eu',
          ),
          subscriptionPort: port,
        );

        await built.client
            .subscribe(
              GraphqlOperation<Map<String, Object?>, bool>(
                document: 'subscription { ok }',
                decodeData: (data) => BoundaryOk(data['ok'] as bool),
              ),
              context: _context,
            )
            .toList();

        final conflicting = await built.client
            .subscribe(
              GraphqlOperation<Map<String, Object?>, bool>(
                document: 'subscription { ok }',
                decodeData: (data) => BoundaryOk(data['ok'] as bool),
              ),
              context: ZfaContext.root(market: _america),
            )
            .toList();

        expect(
          conflicting.single.errorOrNull?.code,
          'subscription_channel_conflict',
        );
        // The refused subscription never reached the shared port.
        expect(port.context, same(_context));
      },
    );
  });
}
