import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:vendure/vendure.dart' hide GraphqlOperation;
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

import 'req_helpers.dart';

Future<String?> req01ConfigModuleAndMoney() async {
  final resolverCalls = <String>[];
  final config = VendureConfig(
    endpoint: 'https://shop.example.com/shop-api',
    channelToken: 'default-channel',
    defaultLanguageCode: 'en',
    channelTokenResolver: (ctx) {
      final country = ctx.market?.countryCode ?? '';
      resolverCalls.add(country);
      return switch (country) {
        'TR' => 'channel-tr',
        'AT' => 'channel-eu',
        _ => null,
      };
    },
  );
  final module = VendureModule(config: config);
  final rootCtx = ZfaContext.root(market: usMarket);

  // Accessing client before start() throws StateError.
  expectThrows<StateError>(() => module.client, 'client before start()');

  // Descriptor registration.
  final registry = ZfaTypeRegistry();
  module.registerDescriptors(registry);
  expectTrue(
    vendureEntityDescriptors.isNotEmpty,
    'vendureEntityDescriptors non-empty',
  );
  expectTrue(registry.contains('Product'), 'Product descriptor registered');
  expectTrue(registry.contains('Order'), 'Order descriptor registered');
  expectTrue(registry.contains('Customer'), 'Customer descriptor registered');
  expectEq(module.id, 'vendure', 'module id');
  expectEq(module.dependsOn.length, 0, 'module dependsOn empty');

  // Start / client / idempotent stop.
  unwrapOk(await module.start(rootCtx), 'VendureModule.start');
  final client = module.client;
  expectEq(client.config.endpoint, config.endpoint, 'client exposes config');
  expectEq(client.activeSubscriptionCount, 0, 'no active subscriptions');
  await module.stop();
  await module.stop(); // idempotent second stop

  // endpointFor market query parameter.
  expectEq(
    config.endpointFor(rootCtx).queryParameters['languageCode'],
    'en',
    'endpointFor US',
  );
  expectEq(
    config
        .endpointFor(ZfaContext.root(market: trMarket))
        .queryParameters['languageCode'],
    'tr',
    'endpointFor TR',
  );
  expectEq(
    config.endpointFor(ZfaContext.root()).queryParameters['languageCode'],
    'en',
    'endpointFor falls back to defaultLanguageCode',
  );

  // vendureLanguageCodeFor mapping & battle-test probes.
  expectEq(vendureLanguageCodeFor('en-US'), 'en', 'en-US -> en');
  expectEq(vendureLanguageCodeFor('tr-TR'), 'tr', 'tr-TR -> tr');
  expectEq(vendureLanguageCodeFor('de'), 'de', 'de -> de');
  expectEq(vendureLanguageCodeFor('de-AT'), 'de_AT', 'de-AT -> de_AT');
  expectEq(vendureLanguageCodeFor('pt_BR'), 'pt_BR', 'pt_BR -> pt_BR');
  expectEq(vendureLanguageCodeFor('zh-TW'), 'zh_Hant', 'zh-TW -> zh_Hant');
  expectEq(vendureLanguageCodeFor('zh-CN'), 'zh_Hans', 'zh-CN -> zh_Hans');
  expectEq(
    vendureLanguageCodeFor('xx-YY'),
    'en',
    'unknown tag falls back to en',
  );
  expectEq(vendureLanguageCodeFor(''), '', 'empty tag -> empty string');

  // Money conversion round-trips across exponents, zero, negative, and large values.
  for (final sample in <(num, String, int)>[
    (0, 'USD', 0),
    (1299, 'usd', 1299),
    (-500, 'EUR', -500),
    (3500, 'JPY', 3500),
    (12345, 'KWD', 12345),
    (999999999999, 'TRY', 999999999999),
    (420.0, 'GBP', 420),
  ]) {
    final money = vendureMoneyToZfaMoney(sample.$1, sample.$2);
    expectEq(money.amountMinor, sample.$3, 'money minor for ${sample.$2}');
    expectEq(
      money.currencyCode,
      sample.$2.trim().toUpperCase(),
      'money currency uppercased',
    );
    expectEq(
      zfaMoneyToVendureMinor(money),
      sample.$3,
      'money round-trip ${sample.$2}',
    );
  }
  expectThrows<ArgumentError>(
    () => vendureMoneyToZfaMoney(12.5, 'USD'),
    'fractional minor unit rejected',
  );
  expectThrows<ArgumentError>(
    () => vendureMoneyToZfaMoney(100, '   '),
    'empty currency rejected',
  );
  return null;
}

Future<String?> req02ClientAndExchangeWire() async {
  var responseMode = 'ok';
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((request) async {
    await utf8.decoder.bind(request).join();
    request.response.headers.contentType = ContentType.json;
    switch (responseMode) {
      case 'ok':
        request.response
          ..statusCode = 200
          ..write(
            jsonEncode(<String, Object?>{
              'data': <String, Object?>{'ping': 'pong'},
            }),
          );
      case 'gql_error':
        request.response
          ..statusCode = 200
          ..write(
            jsonEncode(<String, Object?>{
              'errors': <Map<String, Object?>>[
                <String, Object?>{
                  'message': 'Forbidden action',
                  'path': <Object?>['secret'],
                  'extensions': <String, Object?>{'code': 'FORBIDDEN'},
                },
              ],
            }),
          );
      case 'http_500':
        request.response
          ..statusCode = 500
          ..write('Internal Server Error');
      case 'malformed_json':
        request.response
          ..statusCode = 200
          ..write('{not valid json');
      case 'malformed_error_payload':
        request.response
          ..statusCode = 200
          ..write(
            jsonEncode(<String, Object?>{
              'errors': <Object?>[
                'not-a-map',
                <String, Object?>{
                  'message': 'Weird error',
                  'extensions': 'not-a-map',
                },
              ],
            }),
          );
    }
    await request.response.close();
  });

  final httpClient = http.Client();
  try {
    final module = VendureModule(
      config: VendureConfig(
        endpoint: 'http://127.0.0.1:${server.port}/shop-api',
        channelToken: 'loopback-ch',
      ),
      httpClient: httpClient,
    );
    final ctx = ZfaContext.root(market: usMarket);
    unwrapOk(await module.start(ctx), 'start loopback module');

    final pingOp = GraphqlOperation<Map<String, Object?>, String>(
      document: 'query Ping { ping }',
      operationName: 'Ping',
      decodeData: (data) => data['ping'] is String
          ? BoundaryOk<String>(data['ping'] as String)
          : const BoundaryErr<String>(
              targetType: 'String',
              violations: <FieldViolation>[
                FieldViolation(
                  path: '/ping',
                  expected: 'String',
                  actual: 'other',
                ),
              ],
            ),
    );

    // Valid query.
    final okEnv = unwrapOk(
      await module.client.execute(pingOp, context: ctx),
      'ping ok',
    );
    expectEq(okEnv.data, 'pong', 'ping response data');
    expectEq(okEnv.statusCode, 200, 'ping statusCode');

    // GraphQL error mapped to typed AppFailure.
    responseMode = 'gql_error';
    final gqlFailure = unwrapErr(
      await module.client.execute(pingOp, context: ctx),
      'gql error',
    );
    expectEq(gqlFailure.code, 'FORBIDDEN', 'gql error code');

    // HTTP 500 mapped to AppFailure.
    responseMode = 'http_500';
    final httpFailure = unwrapErr(
      await module.client.execute(pingOp, context: ctx),
      'http 500',
    );
    expectTrue(httpFailure is NetworkFailure, '500 maps to NetworkFailure');

    // Malformed JSON mapped to AppFailure without throwing FormatException.
    responseMode = 'malformed_json';
    final badJsonFailure = unwrapErr(
      await module.client.execute(pingOp, context: ctx),
      'malformed json',
    );
    expectTrue(
      badJsonFailure is BoundaryViolationFailure,
      'malformed JSON maps to BoundaryViolationFailure',
    );

    // Malformed error payload entries do not throw TypeError.
    responseMode = 'malformed_error_payload';
    final weirdErrFailure = unwrapErr(
      await module.client.execute(pingOp, context: ctx),
      'malformed error payload',
    );
    expectTrue(
      weirdErrFailure.message.contains('Weird error'),
      'malformed error list handled cleanly',
    );

    // Direct exchange wire value types.
    final req =
        const VendureRequest(
          kind: VendureOperationKind.mutation,
          document: 'mutation M { ok }',
          operationName: 'M',
          variables: <String, Object?>{'a': 1},
          headers: <String, String>{'x-a': '1'},
        ).copyWith(
          variables: const <String, Object?>{'b': 2},
          headers: const <String, String>{'x-b': '2'},
        );
    expectEq(req.kind, VendureOperationKind.mutation, 'request kind');
    expectEq(req.variables['a'], 1, 'request keeps existing variable');
    expectEq(req.variables['b'], 2, 'request merges new variable');
    expectTrue(req.toString().contains('mutation'), 'request toString');

    const gqlErr = VendureGraphqlError(
      'boom',
      path: <Object?>['activeOrder', 'state'],
      extensions: <String, Object?>{'code': 'BAD_STATE'},
    );
    expectEq(gqlErr.code, 'BAD_STATE', 'VendureGraphqlError.code');
    expectTrue(gqlErr.toString().contains('activeOrder.state'), 'error path');

    const partial = VendureResponse(
      data: <String, Object?>{'id': '1'},
      errors: <VendureGraphqlError>[gqlErr],
      statusCode: 200,
    );
    expectTrue(partial.isPartial, 'partial response detected');
    await module.stop();

    // PooledSubscriptionPort + VendureClient factory multiplexing & teardown.
    var closes = 0;
    final upstream =
        StreamController<
          Result<GraphqlResponseEnvelope<Map<String, Object?>>, AppFailure>
        >.broadcast();
    final port = _StubSubscriptionPort(upstream.stream);
    final factoryClient = VendureClient(
      config: VendureConfig(
        endpoint: 'http://127.0.0.1:${server.port}/shop-api',
      ),
      httpClient: httpClient,
      channelInterceptor: VendureChannelInterceptor(
        config: VendureConfig(
          endpoint: 'http://127.0.0.1:${server.port}/shop-api',
        ),
      ),
      sessionInterceptor: VendureSessionInterceptor(
        credentialStore: VendureMemoryCredentialProvider(),
        owner: Object(),
      ),
      subscriptionPortFactory: (_, _) => PooledSubscriptionPort(port, () async {
        closes++;
      }),
    );
    final subOp = GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
      document: 'subscription Tick { tick }',
      kind: GraphqlOperationKind.subscription,
      decodeData: (data) => BoundaryOk<Map<String, Object?>>(data),
    );
    final received1 = <Object?>[];
    final received2 = <Object?>[];
    final s1 = factoryClient
        .subscribe(subOp, context: ctx)
        .listen((e) => received1.add(e.valueOrNull?.data?['tick']));
    final s2 = factoryClient
        .subscribe(subOp, context: ctx)
        .listen((e) => received2.add(e.valueOrNull?.data?['tick']));
    expectEq(factoryClient.activeSubscriptionCount, 2, '2 active subs');
    upstream.add(
      const Ok<GraphqlResponseEnvelope<Map<String, Object?>>, AppFailure>(
        GraphqlResponseEnvelope<Map<String, Object?>>(
          data: <String, Object?>{'tick': 42},
        ),
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expectEq(received1.single, 42, 'sub1 received tick');
    expectEq(received2.single, 42, 'sub2 received tick');
    await s1.cancel();
    expectEq(factoryClient.activeSubscriptionCount, 1, '1 sub after s1 cancel');
    expectEq(closes, 0, 'not closed while s2 active');
    await s2.cancel();
    expectEq(
      factoryClient.activeSubscriptionCount,
      0,
      '0 subs after s2 cancel',
    );
    await factoryClient.dispose();
    expectEq(closes, 1, 'pooled port closed once on dispose');
    await upstream.close();
  } finally {
    httpClient.close();
    await server.close(force: true);
  }
  return null;
}

Future<String?> req03ChannelAndAppCheckInterceptors() async {
  final captured = <Map<String, Object?>>[];
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((request) async {
    final body = await utf8.decoder.bind(request).join();
    final jsonBody = jsonDecode(body) as Map<String, Object?>;
    final headers = <String, String>{};
    request.headers.forEach((name, values) {
      headers[name.toLowerCase()] = values.join(',');
    });
    captured.add(<String, Object?>{
      'query': request.uri.queryParameters,
      'headers': headers,
      'variables': jsonBody['variables'],
    });
    request.response
      ..statusCode = 200
      ..headers.contentType = ContentType.json
      ..write(
        jsonEncode(<String, Object?>{
          'data': <String, Object?>{'ok': true},
        }),
      );
    await request.response.close();
  });

  String? nextAppCheck = 'appcheck-token-1';
  final httpClient = http.Client();
  try {
    final module = VendureModule(
      config: VendureConfig(
        endpoint: 'http://127.0.0.1:${server.port}/shop-api',
        channelToken: 'fallback-token',
        channelTokenResolver: (ctx) =>
            ctx.market?.countryCode == 'TR' ? 'tr-channel-token' : null,
        appCheckTokenProvider: (_) async => nextAppCheck,
      ),
      httpClient: httpClient,
    );
    final trCtx = ZfaContext.root(market: trMarket);
    final usCtx = ZfaContext.root(market: usMarket);
    unwrapOk(await module.start(trCtx), 'start channel module');

    final varsOp = GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
      document: r'query Localized($languageCode: LanguageCode, $currencyCode: CurrencyCode) { ok }',
      decodeData: (data) => BoundaryOk<Map<String, Object?>>(data),
    );
    final noVarsOp =
        GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
          document: 'query Plain { ok }',
          decodeData: (data) => BoundaryOk<Map<String, Object?>>(data),
        );

    // 1. TR market with resolver token + App Check + injected variables.
    unwrapOk(await module.client.execute(varsOp, context: trCtx), 'tr call');
    // 2. US market falls back to default channelToken, empty App Check skipped,
    //    explicit caller variable wins.
    nextAppCheck = '';
    unwrapOk(
      await module.client.execute(
        varsOp,
        variables: const <String, Object?>{'languageCode': 'fr'},
        context: usCtx,
      ),
      'us call explicit lang',
    );
    // 3. Document without declared vars is not polluted; null App Check skipped.
    nextAppCheck = null;
    unwrapOk(
      await module.client.execute(noVarsOp, context: trCtx),
      'plain call',
    );

    final c1 = captured[0];
    final h1 = c1['headers'] as Map<String, String>;
    final v1 = c1['variables'] as Map<String, Object?>;
    final q1 = c1['query'] as Map<String, String>;
    expectEq(h1['vendure-token'], 'tr-channel-token', 'TR resolved token');
    expectEq(h1['accept-language'], 'tr-TR', 'Accept-Language');
    expectEq(h1['x-country-code'], 'TR', 'X-Country-Code');
    expectEq(h1['x-currency-code'], 'TRY', 'X-Currency-Code');
    expectEq(h1['x-language-code'], 'tr', 'X-Language-Code');
    expectEq(h1['x-firebase-appcheck'], 'appcheck-token-1', 'App Check header');
    expectEq(q1['languageCode'], 'tr', 'query param languageCode');
    expectEq(v1['languageCode'], 'tr', 'injected languageCode');
    expectEq(v1['currencyCode'], 'TRY', 'injected currencyCode');

    final c2 = captured[1];
    final h2 = c2['headers'] as Map<String, String>;
    final v2 = c2['variables'] as Map<String, Object?>;
    expectEq(h2['vendure-token'], 'fallback-token', 'fallback token used');
    expectTrue(
      !h2.containsKey('x-firebase-appcheck'),
      'empty App Check omitted',
    );
    expectEq(v2['languageCode'], 'fr', 'explicit caller languageCode wins');
    expectEq(v2['currencyCode'], 'USD', 'missing currencyCode still injected');

    final c3 = captured[2];
    final h3 = c3['headers'] as Map<String, String>;
    final v3 = c3['variables'] as Map<String, Object?>;
    expectTrue(
      !h3.containsKey('x-firebase-appcheck'),
      'null App Check omitted',
    );
    expectTrue(
      !v3.containsKey('languageCode'),
      'undeclared languageCode omitted',
    );
    expectTrue(
      !v3.containsKey('currencyCode'),
      'undeclared currencyCode omitted',
    );

    await module.stop();
  } finally {
    httpClient.close();
    await server.close(force: true);
  }
  return null;
}

Future<String?> req04SessionRotationAndCredentials() async {
  final store = VendureMemoryCredentialProvider();
  final authHeadersSeen = <String?>[];
  var step = 0;
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((request) async {
    await utf8.decoder.bind(request).join();
    authHeadersSeen.add(request.headers.value('authorization'));
    request.response.headers.contentType = ContentType.json;
    switch (step) {
      case 0:
        request.response
          ..statusCode = 200
          ..headers.add('Vendure-Auth-Token', 'tok-1')
          ..write(
            jsonEncode(<String, Object?>{
              'data': <String, Object?>{'ok': true},
            }),
          );
      case 1:
        request.response
          ..statusCode = 200
          ..headers.add(vendureAuthTokenHeader, 'tok-2')
          ..write(
            jsonEncode(<String, Object?>{
              'data': <String, Object?>{'ok': true},
            }),
          );
      case 2:
        request.response
          ..statusCode = 401
          ..write(jsonEncode(<String, Object?>{'errors': <Object?>[]}));
      default:
        request.response
          ..statusCode = 200
          ..write(
            jsonEncode(<String, Object?>{
              'data': <String, Object?>{'ok': true},
            }),
          );
    }
    step++;
    await request.response.close();
  });

  final expiredSnapshots = <VendureSessionState>[];
  final httpClient = http.Client();
  try {
    final module = VendureModule(
      config: VendureConfig(
        endpoint: 'http://127.0.0.1:${server.port}/shop-api',
      ),
      httpClient: httpClient,
      credentialStore: store,
      onSessionExpired: (expired) async {
        expiredSnapshots.add(expired);
      },
    );
    final ctx = ZfaContext.root(market: usMarket);
    unwrapOk(await module.start(ctx), 'start session module');
    final op = GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
      document: 'query Me { ok }',
      decodeData: (data) => BoundaryOk<Map<String, Object?>>(data),
    );

    expectTrue(!module.client.sessionState.isAuthenticated, 'starts guest');
    // Step 0: login captures mixed-case Vendure-Auth-Token header.
    unwrapOk(await module.client.execute(op, context: ctx), 'login step');
    expectEq(
      module.client.session.value.authToken,
      'tok-1',
      'signal updated tok-1',
    );
    expectEq(
      unwrapOk(await store.read('vendure.authToken'), 'store read tok-1'),
      'tok-1',
      'persisted tok-1',
    );

    // Step 1: replays Bearer tok-1 and rotates to tok-2.
    unwrapOk(await module.client.execute(op, context: ctx), 'rotate step');
    expectEq(authHeadersSeen[1], 'Bearer tok-1', 'replayed Bearer tok-1');
    expectEq(
      module.client.session.value.authToken,
      'tok-2',
      'rotated to tok-2',
    );
    expectEq(
      unwrapOk(await store.read('vendure.authToken'), 'store read tok-2'),
      'tok-2',
      'persisted tok-2',
    );

    // Step 2: 401 expires session and invokes callback.
    final err = unwrapErr(
      await module.client.execute(op, context: ctx),
      '401 step',
    );
    expectTrue(err is UnauthenticatedFailure, '401 -> UnauthenticatedFailure');
    expectEq(expiredSnapshots.length, 1, 'expiry callback fired once');
    expectEq(expiredSnapshots.single.authToken, 'tok-2', 'expired snapshot');
    expectTrue(
      !module.client.session.value.isAuthenticated,
      'cleared to guest',
    );
    expectEq(
      unwrapOk(await store.read('vendure.authToken'), 'store cleared'),
      null,
      'persisted token removed',
    );

    // Step 3: guest call carries no stale Authorization header.
    unwrapOk(await module.client.execute(op, context: ctx), 'guest step');
    expectEq(authHeadersSeen[3], null, 'no stale Bearer header after expiry');
    await module.stop();
  } finally {
    httpClient.close();
    await server.close(force: true);
  }
  return null;
}

final class _StubSubscriptionPort implements GraphqlPort {
  _StubSubscriptionPort(this._stream);

  final Stream<
    Result<GraphqlResponseEnvelope<Map<String, Object?>>, AppFailure>
  >
  _stream;

  @override
  Future<Result<GraphqlResponseEnvelope<TData>, AppFailure>>
  execute<TVariables, TData>(
    GraphqlOperation<TVariables, TData> operation, {
    TVariables? variables,
    required ZfaContext context,
  }) => throw UnimplementedError();

  @override
  Stream<Result<GraphqlResponseEnvelope<TData>, AppFailure>>
  subscribe<TVariables, TData>(
    GraphqlOperation<TVariables, TData> operation, {
    TVariables? variables,
    required ZfaContext context,
  }) => _stream.cast<Result<GraphqlResponseEnvelope<TData>, AppFailure>>();
}
