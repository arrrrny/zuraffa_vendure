import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:vendure/v8.dart';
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
  GraphqlPort Function(
    String connectionKey,
    Future<Map<String, Object?>> Function() connectionParamsProvider,
  )?
  subscriptionPortFactory,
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
      subscriptionPortFactory: subscriptionPortFactory,
    ),
    session: session,
  );
}

/// A per-key fake subscription port: records the key and the
/// connectionParamsProvider the client supplied, counts subscriptions, and can
/// be closed like a pooled transport. Its stream stays open (never completes on
/// its own) so the client's active count reflects a live subscription.
class _KeyedRecordingPort implements GraphqlPort {
  _KeyedRecordingPort(this.key, this.connectionParamsProvider);

  final String key;
  final Future<Map<String, Object?>> Function() connectionParamsProvider;
  int subscribeCount = 0;
  bool closed = false;

  @override
  Stream<Result<GraphqlResponseEnvelope<TData>, AppFailure>>
  subscribe<TVariables, TData>(
    GraphqlOperation<TVariables, TData> operation, {
    TVariables? variables,
    required ZfaContext context,
  }) {
    subscribeCount++;
    final controller =
        StreamController<Result<GraphqlResponseEnvelope<TData>, AppFailure>>();
    final decoded = operation.decodeData(<String, Object?>{'ok': true});
    switch (decoded) {
      case BoundaryOk<TData>(:final value):
        controller.add(
          Ok<GraphqlResponseEnvelope<TData>, AppFailure>(
            GraphqlResponseEnvelope<TData>(data: value),
          ),
        );
      case BoundaryErr<TData>():
        controller.add(
          Err<GraphqlResponseEnvelope<TData>, AppFailure>(
            AppFailure.unexpected(message: 'decode failed'),
          ),
        );
    }
    // Deliberately not closed: the wrapper cancels it on downstream cancel,
    // mirroring a live subscription that stays open until cancelled.
    return controller.stream;
  }

  @override
  Future<Result<GraphqlResponseEnvelope<TData>, AppFailure>>
  execute<TVariables, TData>(
    GraphqlOperation<TVariables, TData> operation, {
    TVariables? variables,
    required ZfaContext context,
  }) async => throw UnimplementedError();

  Future<void> close() async => closed = true;
}

/// A factory that builds one closable, recording port per connection key and
/// keeps each key's provider so a test can simulate a (re)connect per transport.
class _KeyedRecordingFactory {
  final Map<String, _KeyedRecordingPort> ports =
      <String, _KeyedRecordingPort>{};
  final Map<String, Future<Map<String, Object?>> Function()> providers =
      <String, Future<Map<String, Object?>> Function()>{};

  /// Connection key whose pooled close throws a [StateError] (issue #90
  /// review: a failing close must not abort the dispose close loop, and the
  /// remaining port must still be closed).
  String? failingCloseKey;

  GraphqlPort call(
    String connectionKey,
    Future<Map<String, Object?>> Function() connectionParamsProvider,
  ) {
    final port = _KeyedRecordingPort(connectionKey, connectionParamsProvider);
    ports[connectionKey] = port;
    providers[connectionKey] = connectionParamsProvider;
    return PooledSubscriptionPort(port, () async {
      if (connectionKey == failingCloseKey) {
        throw StateError('close bug for $connectionKey');
      }
      await port.close();
    });
  }
}

/// Subscribes [context] and returns the raw stream; the caller listens and
/// cancels to control lifetime.
Stream<Result<GraphqlResponseEnvelope<bool>, AppFailure>> _subscribeOk(
  VendureClient client,
  ZfaContext context,
) => client.subscribe(
  GraphqlOperation<Map<String, Object?>, bool>(
    document: 'subscription { ok }',
    decodeData: (data) => BoundaryOk(data['ok'] as bool),
  ),
  context: context,
);

// Reads of ZfaContext.abortFailure, bumped by _CountingAbortContext. The buggy
// _raceWithCancellation attaches an onCancel.then closure that is never
// detached; on a late cancel that closure reads abortFailure (and so bumps this
// counter) even though the request already completed. The fixed code detaches
// the listener, so a late cancel after a completed request reads abortFailure
// zero additional times. This makes the leak observable without relying on
// cancelListenerCount, which counts only addCancelListener registrations and
// stays 0 for the .then form.
int _abortFailureReads = 0;

/// A [ZfaContext] that counts reads of its public [abortFailure] getter.
///
/// The override delegates to the base implementation (no recursion) and only
/// observes; it does not change cancellation semantics.
@immutable
class _CountingAbortContext extends ZfaContext {
  const _CountingAbortContext({
    required super.traceId,
    required super.spanId,
    required super.deadline,
    required super.cancellation,
    required super.budget,
    super.market,
  });

  @override
  AppFailure? get abortFailure {
    _abortFailureReads++;
    return super.abortFailure;
  }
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

    test('K7: a parse Exception is a typed boundary violation', () async {
      final built = _build(
        MockClient(
          (request) async => http.Response('{"data": {"ok": 1}}', 200),
        ),
      );

      final result = await built.client.query<bool>(
        'query { ok }',
        context: _context,
        parse: (data) => throw FormatException('bad parse'),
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

    test(
      'K134: a completed request detaches its cancellation listener (no leak)',
      () async {
        _abortFailureReads = 0;
        final cancellation = CancellationToken();
        final context = _CountingAbortContext(
          traceId: 'k21-trace',
          spanId: 'k21-span',
          deadline: null,
          cancellation: cancellation,
          budget: const CostBudget.unlimited(),
          market: _europe,
        );
        expect(cancellation.cancelListenerCount, 0);

        final built = _build(
          MockClient(
            (request) async => http.Response('{"data": {"ok": true}}', 200),
          ),
        );

        final result = await built.client.query<bool>(
          'query { ok }',
          context: context,
          parse: (data) => data['ok'] as bool,
        );
        expect(result.valueOrNull?.data, isTrue);

        final readsAfterDone = _abortFailureReads;

        // A late cancel after completion: the fixed code detached the listener,
        // so abortFailure is not read again. The buggy onCancel.then closure
        // still fires and reads it (issue #134) — the leak this test pins.
        cancellation.cancel('late cancel after completion');
        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(
          _abortFailureReads,
          readsAfterDone,
          reason:
              'a completed request must not leave a cancellation listener '
              'that fires (and reads abortFailure) on a later cancel',
        );
        expect(
          cancellation.cancelListenerCount,
          0,
          reason: 'a completed request must leave no listener attached',
        );
      },
    );

    test('K135: a mid-flight cancellation still fails with AppFailure.cancelled '
        'and detaches', () async {
      final cancellation = CancellationToken();
      final context = ZfaContext.root(
        market: _europe,
        cancellation: cancellation,
      );
      final built = _build(
        // A response that never resolves on its own, so the request stays in
        // flight and the cancellation listener is live when the token cancels.
        MockClient((request) => Completer<http.Response>().future),
      );

      final pending = built.client.query<bool>(
        'query { ok }',
        context: context,
        parse: (data) => data['ok'] as bool,
      );
      // Let the request reach the race so the cancellation listener is registered.
      await Future<void>.delayed(Duration.zero);

      cancellation.cancel('cancelled mid-flight');
      final result = await pending;

      expect(result.errorOrNull, isA<CancelledFailure>());
      expect(
        cancellation.cancelListenerCount,
        0,
        reason:
            'the cancellation listener must detach even when the request fails',
      );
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

    test('K18: a non-map variable type without an encoder propagates the '
        'ArgumentError (not swallowed)', () async {
      var called = false;
      final built = _build(
        MockClient((request) async {
          called = true;
          return http.Response('{"data": {"ok": true}}', 200);
        }),
      );

      await expectLater(
        built.client.execute(
          GraphqlOperation<List<int>, bool>(
            document: 'query { ok }',
            decodeData: (data) => BoundaryOk(data['ok'] as bool),
          ),
          variables: <int>[1, 2],
          context: _context,
        ),
        throwsA(isA<ArgumentError>()),
      );
      expect(called, isFalse);
    });

    test(
      'decode: a throwing decodeData propagates its Error (not swallowed)',
      () async {
        final built = _build(
          MockClient(
            (request) async => http.Response('{"data": {"ok": 1}}', 200),
          ),
        );
        await expectLater(
          built.client.execute(
            GraphqlOperation<Map<String, Object?>, bool>(
              document: 'query { ok }',
              decodeData: (data) => throw StateError('decode bug'),
            ),
            variables: const <String, Object?>{},
            context: _context,
          ),
          throwsStateError,
        );
      },
    );

    test(
      'network fallback: a non-HTTP Error from the transport propagates',
      () async {
        final built = _build(
          MockClient((request) async => throw StateError('transport bug')),
        );
        await expectLater(
          built.client.query<bool>(
            'query { ok }',
            context: _context,
            parse: (data) => data['ok'] as bool,
          ),
          throwsStateError,
        );
      },
    );

    test(
      'dispose: a pooled port whose close throws an Error propagates',
      () async {
        final built = _build(
          MockClient(
            (request) async => http.Response('{"data": {"ok": 1}}', 200),
          ),
          subscriptionPortFactory:
              (String key, Future<Map<String, Object?>> Function() provider) =>
                  PooledSubscriptionPort(
                    _RecordingSubscriptionPort(),
                    () async => throw StateError('close bug'),
                  ),
        );
        final sub = built.client.subscribe(
          GraphqlOperation<Map<String, Object?>, bool>(
            document: 'subscription { ok }',
            decodeData: (data) => BoundaryOk(data['ok'] as bool),
          ),
          variables: const <String, Object?>{},
          context: _context,
        );
        await sub.toList();
        await expectLater(built.client.dispose(), throwsStateError);
      },
    );

    test('factory mode: dispose closes every port even when a close throws an Error', () async {
      final factory = _KeyedRecordingFactory();
      final built = _build(
        MockClient((request) async => http.Response('', 200)),
        subscriptionPortFactory: factory.call,
      );

      final europeSub = _subscribeOk(built.client, _context).listen((_) {});
      final americaSub = _subscribeOk(
        built.client,
        ZfaContext.root(market: _america),
      ).listen((_) {});
      addTearDown(() {
        unawaited(europeSub.cancel());
        unawaited(americaSub.cancel());
      });

      expect(factory.ports.length, 2);
      // Fail the close of the first-created port (europe, subscribed first).
      factory.failingCloseKey = factory.ports.keys.first;
      final failingKey = factory.failingCloseKey!;
      await europeSub.cancel();
      await americaSub.cancel();
      await Future<void>.delayed(Duration.zero);

      // The first pooled close throws a StateError; dispose must still close
      // the remaining port (no leak) and surface the Error once at the end.
      await expectLater(built.client.dispose(), throwsStateError);
      expect(factory.ports[failingKey]!.closed, isFalse); // its close threw
      for (final entry in factory.ports.entries) {
        if (entry.key == failingKey) continue;
        expect(
          entry.value.closed,
          isTrue,
          reason: 'dispose must close the remaining port after a failing close',
        );
      }
      expect(built.client.activeSubscriptionCount, 0);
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

    // Issue #112: malformed GraphQL envelopes must not escape VendureClient.execute
    // as a raw TypeError. These three pin the fixed shapes (red on the unfixed
    // tree, passing once vendure_exchange.dart's `code` getter and
    // vendure_client.dart's _read/_decode/_send guards land).
    test('K24: a string errors envelope is a typed boundary failure', () async {
      final built = _build(
        MockClient(
          (request) async => http.Response('{"data":{},"errors":"oops"}', 200),
        ),
      );

      final result = await built.client.query<bool>(
        'query { ok }',
        context: _context,
        parse: (data) => data['ok'] as bool,
      );

      final failure = result.errorOrNull!;
      expect(failure, isA<BoundaryViolationFailure>());
      expect(failure.code, '200');
    });

    test('K25: a string path inside an error entry is tolerated', () async {
      final built = _build(
        MockClient(
          (request) async => http.Response(
            '{"data":{},"errors":[{"message":"m","path":"activeOrder"}]}',
            200,
          ),
        ),
      );

      final result = await built.client.query<bool>(
        'query { ok }',
        context: _context,
        parse: (data) => data['ok'] as bool,
      );

      // The string path is tolerated (becomes []), and the error is still
      // classified from its message — never a thrown TypeError. The message is
      // exactly 'm': the unfixed tree surfaces the internal cast artifact
      // (which happens to contain 'm' inside "dynamic"), so exact equality is
      // what makes this a true red-green.
      final failure = result.errorOrNull!;
      expect(failure.message, 'm');
      expect(failure, isA<UnexpectedFailure>());
    });

    test('K26: a non-string extensions.code is ignored', () async {
      // The getter itself must be total: an int code yields null, not a
      // TypeError. Direct call — on the unfixed tree the cast throws here
      // (the genuine red for the `code` getter, acceptance item 2).
      expect(
        VendureGraphqlError(
          'probe',
          extensions: const <String, Object?>{'code': 42},
        ).code,
        isNull,
      );

      final built = _build(
        MockClient(
          (request) async => http.Response(
            '{"data":{},"errors":[{"message":"m","extensions":{"code":42}}]}',
            200,
          ),
        ),
      );

      final result = await built.client.query<bool>(
        'query { ok }',
        context: _context,
        parse: (data) => data['ok'] as bool,
      );

      final failure = result.errorOrNull!;
      expect(failure, isA<UnexpectedFailure>());
      // The int code is ignored (the getter returns null), so this is the
      // `_ =>` branch — never code '42'.
      expect(failure.code, isNull);
      expect(failure.code, isNot('42'));
    });

    test('single-port: same channel but a different market is refused, not rebound', () async {
      final port = _RecordingSubscriptionPort();
      final built = _build(
        MockClient((request) async => http.Response('', 200)),
        subscriptionPort: port,
      );

      // First subscription: Europe (de_AT/AT/EUR) on the fixed channel-eu.
      await built.client
          .subscribe(
            GraphqlOperation<Map<String, Object?>, bool>(
              document: 'subscription { ok }',
              decodeData: (data) => BoundaryOk(data['ok'] as bool),
            ),
            context: _context,
          )
          .toList();

      // Second subscription: the SAME channel token (fixed 'channel-eu') but a
      // different market (_america = en_US/US/USD). The shared single port
      // cannot carry two markets; the old code silently overwrote
      // _subscriptionContext with this one. It must refuse instead.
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
        reason:
            'a same-channel different-market subscription must not '
            'silently overwrite the shared subscription context',
      );
      // The refused subscription never reached the shared port, and the
      // first (Europe) context is still the live one.
      expect(port.context, same(_context));
    });

    test('factory mode: two markets get isolated transports, each keeping its own '
        'headers and the rotated token on reconnect', () async {
      final factory = _KeyedRecordingFactory();
      final built = _build(
        MockClient((request) async => http.Response('', 200)),
        subscriptionPortFactory: factory.call,
      );

      final europeSub = _subscribeOk(built.client, _context).listen((_) {});
      final americaSub = _subscribeOk(
        built.client,
        ZfaContext.root(market: _america),
      ).listen((_) {});
      addTearDown(() {
        unawaited(europeSub.cancel());
        unawaited(americaSub.cancel());
      });

      // Two isolated transports under two distinct keys — not one shared port.
      expect(factory.ports.length, 2);
      expect(factory.ports.values.toSet().length, 2);
      expect(built.client.activeSubscriptionCount, 2);

      // Rotate the bearer token, then simulate a (re)connect per pooled
      // transport: each provider must resolve its OWN market headers plus the
      // live rotated token, with no cross-contamination.
      await built.session.capture(<String, String>{
        'vendure-auth-token': 'rotated',
      });
      final inits = <Map<String, Object?>>[
        for (final provider in factory.providers.values) await provider(),
      ];

      expect(inits.map((p) => p['Accept-Language']).toSet(), {
        'de_AT',
        'en_US',
      });
      for (final params in inits) {
        expect(params['Authorization'], 'Bearer rotated');
        expect(params['vendure-token'], 'channel-eu');
      }
    });

    test(
      'factory mode: dispose closes every pooled transport and clears counts',
      () async {
        final factory = _KeyedRecordingFactory();
        final built = _build(
          MockClient((request) async => http.Response('', 200)),
          subscriptionPortFactory: factory.call,
        );

        final europeSub = _subscribeOk(built.client, _context).listen((_) {});
        final americaSub = _subscribeOk(
          built.client,
          ZfaContext.root(market: _america),
        ).listen((_) {});
        addTearDown(() {
          unawaited(europeSub.cancel());
          unawaited(americaSub.cancel());
        });

        expect(factory.ports.length, 2);
        expect(built.client.activeSubscriptionCount, 2);
        // Pooled but not yet torn down.
        expect(factory.ports.values.every((p) => !p.closed), isTrue);

        // Cancelling each subscription releases its slot; the transports stay
        // pooled until dispose.
        await europeSub.cancel();
        await americaSub.cancel();
        await Future<void>.delayed(Duration.zero);
        expect(built.client.activeSubscriptionCount, 0);

        // dispose closes every pooled transport, one close per key, and leaves
        // none open.
        await built.client.dispose();
        expect(factory.ports.length, 2);
        expect(factory.ports.values.every((p) => p.closed), isTrue);
        expect(built.client.activeSubscriptionCount, 0);
      },
    );

    test('factory mode: an unlistened subscribe holds no count, a listened '
        'subscription counts once, and cancel releases it', () async {
      final factory = _KeyedRecordingFactory();
      final built = _build(
        MockClient((request) async => http.Response('', 200)),
        subscriptionPortFactory: factory.call,
      );
      addTearDown(() => built.client.dispose());

      // subscribe() without listening: the transport exists but nothing is
      // counted yet (issue #135: the old code incremented here, before any
      // downstream listened, and never counted an abandoned stream down).
      final stream = _subscribeOk(built.client, _context);
      expect(
        built.client.activeSubscriptionCount,
        0,
        reason: 'a stream that is never listened must not hold a count',
      );

      final sub = stream.listen((_) {});
      expect(
        built.client.activeSubscriptionCount,
        1,
        reason: 'a listened subscription counts once',
      );

      await sub.cancel();
      await Future<void>.delayed(Duration.zero);
      expect(
        built.client.activeSubscriptionCount,
        0,
        reason: 'cancelling releases the count',
      );
    });

    test('factory mode: two listened subscriptions on one key count two and '
        'release one at a time', () async {
      final factory = _KeyedRecordingFactory();
      final built = _build(
        MockClient((request) async => http.Response('', 200)),
        subscriptionPortFactory: factory.call,
      );
      addTearDown(() => built.client.dispose());

      final first = _subscribeOk(built.client, _context).listen((_) {});
      final second = _subscribeOk(built.client, _context).listen((_) {});
      expect(
        factory.ports.length,
        1,
        reason: 'one connection key shares one pooled transport',
      );
      expect(built.client.activeSubscriptionCount, 2);

      await first.cancel();
      await Future<void>.delayed(Duration.zero);
      expect(
        built.client.activeSubscriptionCount,
        1,
        reason: 'cancelling one of two leaves the other counted',
      );

      await second.cancel();
      await Future<void>.delayed(Duration.zero);
      expect(
        built.client.activeSubscriptionCount,
        0,
        reason: 'cancelling the last one releases the count',
      );
    });

    test('single-port: dispose clears the recorded context so a later '
        'different-key subscribe is accepted instead of refused', () async {
      final port = _RecordingSubscriptionPort();
      final built = _build(
        MockClient((request) async => http.Response('', 200)),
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
      expect(built.client.activeSubscriptionCount, 1);

      await built.client.dispose();
      expect(
        built.client.activeSubscriptionCount,
        0,
        reason: 'dispose clears the single-port context',
      );

      // A different market on the same shared channel must now be accepted
      // instead of refused with subscription_channel_conflict (issue #135:
      // the old dispose left _singlePortKey/_singlePortContext set).
      final after = await built.client
          .subscribe(
            GraphqlOperation<Map<String, Object?>, bool>(
              document: 'subscription { ok }',
              decodeData: (data) => BoundaryOk(data['ok'] as bool),
            ),
            context: ZfaContext.root(market: _america),
          )
          .toList();
      expect(after, isNotEmpty);
      expect(
        after.single.errorOrNull,
        isNull,
        reason:
            'after dispose the different market must not be refused '
            'with subscription_channel_conflict',
      );
    });
    // Issue #132: a malformed GraphQL error envelope — a non-list `path` or a
    // non-string `extensions.code` — must arrive as a typed Err, never as a
    // raw cast exception out of `execute`. Each test below is RED on the
    // unfixed tree and GREEN once the safe-read fixes land.
    test(
      'malformed error path: a non-list path is a typed Err, not a throw',
      () async {
        final built = _build(
          MockClient(
            (request) async => http.Response(
              '{"errors": [{"message": "boom", "path": "not-a-list"}]}',
              200,
            ),
          ),
        );

        final result = await built.client.query<bool>(
          'query { ok }',
          context: _context,
          parse: (data) => data['ok'] as bool,
        );

        expect(result, isA<Err<GraphqlResponseEnvelope<bool>, AppFailure>>());
        expect(result.errorOrNull, isA<UnexpectedFailure>());
        expect(result.errorOrNull!.message, contains('boom'));
      },
    );

    test('malformed extensions code: a non-string code is ignored, not a '
        'throw', () async {
      final built = _build(
        MockClient(
          (request) async => http.Response(
            '{"errors": [{"message": "boom",'
            ' "extensions": {"code": 500}}]}',
            200,
          ),
        ),
      );

      final result = await built.client.query<bool>(
        'query { ok }',
        context: _context,
        parse: (data) => data['ok'] as bool,
      );

      expect(result.errorOrNull, isA<UnexpectedFailure>());
      expect(result.errorOrNull!.code, isNull);
      // The safe read on the typed error itself: a non-string code is null.
      expect(
        const VendureGraphqlError('boom', extensions: {'code': 500}).code,
        isNull,
      );
    });

    test(
      'partial data + malformed errors: Ok with the partial data, and the '
      'malformed envelope entry carries an empty path and no string code',
      () async {
        final built = _build(
          MockClient(
            (request) async => http.Response(
              '{"data": {"ok": true},'
              ' "errors": [{"message": "partial boom",'
              ' "path": "not-a-list",'
              ' "extensions": {"code": 500}}]}',
              200,
            ),
          ),
        );

        final result = await built.client.query<Map<String, Object?>>(
          'query { ok }',
          context: _context,
          parse: (data) => data,
        );

        expect(
          result,
          isA<Ok<GraphqlResponseEnvelope<Map<String, Object?>>, AppFailure>>(),
        );
        expect(result.valueOrNull!.data, <String, Object?>{'ok': true});
        final errors = result.valueOrNull!.errors;
        expect(errors, hasLength(1));
        expect(
          errors.first.path,
          isEmpty,
        ); // malformed path normalized to empty
        expect(
          errors.first.extensions['code'],
          isNot(isA<String>()),
        ); // non-string code not surfaced as a code
        expect(
          const VendureGraphqlError(
            'partial boom',
            extensions: {'code': 500},
          ).code,
          isNull,
        );
      },
    );

    test('multi-error envelope: a first code-less error does not hide a later '
        'UNAUTHENTICATED', () async {
      final built = _build(
        MockClient(
          (request) async => http.Response(
            '{"errors": [{"message": "first"},'
            ' {"message": "second",'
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
      expect(result.errorOrNull!.code, 'UNAUTHENTICATED');
    });

    test('multi-error envelope: the FIRST error carrying a code wins — a later '
        'UNAUTHENTICATED does not override an earlier FORBIDDEN', () async {
      final built = _build(
        MockClient(
          (request) async => http.Response(
            '{"errors": [{"message": "first",'
            ' "extensions": {"code": "FORBIDDEN"}},'
            ' {"message": "second",'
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

      expect(result.errorOrNull, isA<PolicyDeniedFailure>());
      expect(result.errorOrNull!.code, 'FORBIDDEN');
    });
  });
}
