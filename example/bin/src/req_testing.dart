import 'package:vendure/testing.dart';
import 'package:vendure/vendure.dart' hide GraphqlOperation;
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

import 'req_helpers.dart';

/// REQ-10 — the deterministic, zero-network testing harness.
Future<String?> req10TestingHarness() async {
  final ctx = ZfaContext.root();

  // --- rootFieldOf ----------------------------------------------------------
  const cases = <String, String?>{
    'query Q { a }': 'a',
    'query { a }': 'a',
    '{ a }': 'a',
    'mutation M(\$x: Int) { b }': 'b',
    'mutation { b }': 'b',
    'subscription S { c }': 'c',
    'query Q(\$a: Int, \$b: [String!]!) { f(a: \$a, b: \$b) }': 'f',
    '  \n\t query Q { a }': 'a',
    '# leading comment\nquery Q { a }': 'a',
    'query Q { # inline comment\n a }': 'a',
    'query Q { alias: real }': 'alias',
    'fragment F on T { x }\nquery Q { hero: ...F }': 'hero',
    'fragment A on T { x }\nfragment B on T { y }\nquery Q { a }': 'a',
    'query Q { a b c }': 'a',
    'query Q { f(x: "(not a paren)") }': 'f',
    'mutation Add(\$id: ID!, \$qty: Int!) { addItemToOrder(productVariantId: \$id, quantity: \$qty) { id } }':
        'addItemToOrder',
    'query GetCustomerOrderHistory {\n  activeCustomer { id }\n}':
        'activeCustomer',
  };
  for (final entry in cases.entries) {
    expectEq(rootFieldOf(entry.key), entry.value, 'rootFieldOf(${entry.key})');
  }
  // Unreadable documents answer null: nothing to key a script by. A selection
  // set that opens with an anonymous fragment spread has no single first root
  // field (an aliased spread above does), so the harness cannot name it.
  for (final empty in <String>[
    '',
    '   ',
    '# only a comment',
    'query Q',
    'query Q(\$a: Int)',
    'fragment F on T { x }',
    'fragment F on T { x }\nquery Q { ...F }',
  ]) {
    expectEq(rootFieldOf(empty), null, 'rootFieldOf("$empty") -> null');
  }

  // --- InMemoryVendureServer ------------------------------------------------
  final server = InMemoryVendureServer();
  expectEq(server.calls, 0, 'starts with no calls');
  expectTrue(server.requiredToken == null, 'starts open');
  server.set('products', <String, Object?>{'items': <Object?>[]});
  expectEq(server.get('products'), <String, Object?>{'items': <Object?>[]});
  expectTrue(server.get('nothing') == null, 'an unset root field is null');
  const pingCall = FakeGraphqlCall(
    kind: 'query',
    document: 'query { products }',
    variables: <String, Object?>{},
    rootField: 'products',
    token: null,
  );
  expectEq(server.handle(pingCall), <String, Object?>{
    'products': <String, Object?>{'items': <Object?>[]},
  }, 'a seeded root field is answered under its own key');
  expectEq(server.calls, 1, 'every answer is counted');
  expectEq(
    server.handle(
      const FakeGraphqlCall(
        kind: 'query',
        document: 'query { x }',
        variables: <String, Object?>{},
        rootField: 'x',
        token: null,
      ),
    ),
    <String, Object?>{'x': null},
    'an unset root field answers an explicit null',
  );
  expectEq(
    server.handle(
      const FakeGraphqlCall(
        kind: 'query',
        document: '{ ... }',
        variables: <String, Object?>{},
        rootField: null,
        token: null,
      ),
    ),
    <String, Object?>{
      'products': <String, Object?>{'items': <Object?>[]},
    },
    'no root field answers the whole seeded data',
  );
  server.requiredToken = 'secret';
  final refused = raisedFailure(() => server.handle(pingCall), 'refused');
  expectTrue(refused is UnauthenticatedFailure, 'a wrong token is refused');
  expectEq(refused.code, 'UNAUTHORIZED');
  expectEq(
    server.handle(
      const FakeGraphqlCall(
        kind: 'query',
        document: 'query { products }',
        variables: <String, Object?>{},
        rootField: 'products',
        token: 'secret',
      ),
    )['products'],
    <String, Object?>{'items': <Object?>[]},
    'the required token is accepted',
  );
  server.clear();
  expectTrue(server.get('products') == null, 'clear forgets every seed');

  // --- FakeGraphqlCall ------------------------------------------------------
  expectEq(pingCall.toString(), 'FakeGraphqlCall(query products)');
  expectEq(
    const FakeGraphqlCall(
      kind: 'mutation',
      document: '',
      variables: <String, Object?>{},
      rootField: null,
      token: 't',
    ).toString(),
    'FakeGraphqlCall(mutation ?)',
    'an unreadable root field prints ?',
  );

  // --- FakeGraphqlPort ------------------------------------------------------
  final port = FakeGraphqlPort();
  expectEq(port.sent.length, 0, 'starts with an empty log');
  expectEq(port.latency, Duration.zero, 'no latency by default');
  expectTrue(port.offlineError == null, 'online by default');
  port.enqueue('ping', <String, Object?>{'ping': 'pong'});
  port.enqueueFailure('boom', AppFailure.timeout(message: 't', code: 'to'));
  expectEq(port.count('ping'), 0, 'count reads the log, not the script');
  final pingOp = GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
    document: 'query Ping { ping }',
    decodeData: (data) => BoundaryOk<Map<String, Object?>>(data),
  );
  final pongEnvelope = unwrapOk(
    await port.execute(
      pingOp,
      variables: const <String, Object?>{},
      context: ctx,
    ),
    'scripted execute',
  );
  expectEq(pongEnvelope.data, <String, Object?>{'ping': 'pong'});
  expectEq(port.count('ping'), 1, 'the call was recorded');
  final logged = port.sent.single;
  expectEq(logged.kind, 'query');
  expectEq(logged.rootField, 'ping');
  expectEq(logged.document, 'query Ping { ping }');
  expectEq(logged.variables, const <String, Object?>{});
  expectTrue(logged.token == null, 'no token provider -> null token');
  expectEq(
    unwrapErr(
      await port.execute(
        pingOp,
        variables: const <String, Object?>{},
        context: ctx,
      ),
      'script consumed',
    ).code,
    'vendure.fake_unscripted',
    'a scripted response is consumed once',
  );
  final boomOp = GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
    document: 'query Boom { boom }',
    decodeData: (data) => BoundaryOk<Map<String, Object?>>(data),
  );
  final scriptedFailure = unwrapErr(
    await boomOp.executeOn(port, ctx),
    'scripted failure',
  );
  expectTrue(scriptedFailure is TimeoutFailure, 'a scripted failure is typed');
  expectEq(scriptedFailure.code, 'to');
  expectEq(port.count('boom'), 1, 'a failed call is still recorded');

  port.enqueue('x', const <String, Object?>{});
  port.clearScript();
  expectEq(
    unwrapErr(
      await port.execute(
        GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
          document: 'query X { x }',
          decodeData: (data) => BoundaryOk<Map<String, Object?>>(data),
        ),
        variables: const <String, Object?>{},
        context: ctx,
      ),
      'cleared script',
    ).code,
    'vendure.fake_unscripted',
    'clearScript drops queued responses and failures',
  );

  port.offlineError = AppFailure.network(message: 'down', code: 'net');
  expectEq(
    unwrapErr(
      await port.execute(
        pingOp,
        variables: const <String, Object?>{},
        context: ctx,
      ),
      'offline',
    ).code,
    'net',
    'offlineError short-circuits every call',
  );
  port.offlineError = null;

  final handlerPort = FakeGraphqlPort(
    handler: (call) {
      if (call.rootField == 'throw') {
        throw AppFailure.conflict(message: 'c', code: 'cc');
      }
      return <String, Object?>{call.rootField ?? '': 'handled'};
    },
  );
  expectEq(
    unwrapOk(
      await handlerPort.execute(
        pingOp,
        variables: const <String, Object?>{},
        context: ctx,
      ),
      'handler',
    ).data,
    <String, Object?>{'ping': 'handled'},
    'the fallback handler answers unscripted calls',
  );
  final handlerThrown = unwrapErr(
    await handlerPort.execute(
      GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
        document: 'query T { throw }',
        decodeData: (data) => BoundaryOk<Map<String, Object?>>(data),
      ),
      variables: const <String, Object?>{},
      context: ctx,
    ),
    'handler throw',
  );
  expectTrue(
    handlerThrown is ConflictFailure && handlerThrown.code == 'cc',
    'an AppFailure thrown by the handler is returned as Err',
  );
  handlerPort.enqueue('ping', <String, Object?>{'ping': 'scripted'});
  expectEq(
    unwrapOk(
      await handlerPort.execute(
        pingOp,
        variables: const <String, Object?>{},
        context: ctx,
      ),
      'script wins',
    ).data,
    <String, Object?>{'ping': 'scripted'},
    'a scripted response wins over the handler',
  );
  final strictOp = GraphqlOperation<Map<String, Object?>, int>(
    document: 'query N { n }',
    decodeData: (data) => data['n'] is int
        ? BoundaryOk<int>(data['n'] as int)
        : const BoundaryErr<int>(
            targetType: 'int',
            violations: <FieldViolation>[
              FieldViolation(path: '/n', expected: 'int', actual: 'other'),
            ],
          ),
  );
  handlerPort.enqueue('n', <String, Object?>{'n': 'str'});
  expectTrue(
    unwrapErr(
      await handlerPort.execute(
        strictOp,
        variables: const <String, Object?>{},
        context: ctx,
      ),
      'violation',
    ) is BoundaryViolationFailure,
    'a BoundaryErr from decodeData is a typed violation failure',
  );
  final crashOp = GraphqlOperation<Map<String, Object?>, int>(
    document: 'query C { c }',
    decodeData: (data) => BoundaryOk<int>(data['c'] as int),
  );
  handlerPort.enqueue('c', <String, Object?>{'c': 'not-an-int'});
  expectEq(
    unwrapErr(
      await handlerPort.execute(
        crashOp,
        variables: const <String, Object?>{},
        context: ctx,
      ),
      'crash',
    ).code,
    'vendure.boundary',
    'a cast crash inside decodeData becomes a typed failure',
  );
  final subscriptionEvents = await handlerPort
      .subscribe(pingOp, variables: const <String, Object?>{}, context: ctx)
      .toList();
  expectEq(subscriptionEvents.length, 1, 'subscribe yields exactly one event');
  expectEq(unwrapOk(subscriptionEvents.single, 'sub').data?['ping'], 'handled');

  final latencyClock = ZfaVirtualClock(0);
  final latencyStart = latencyClock.nowMillis;
  final latencyPort = FakeGraphqlPort(
    handler: (call) => <String, Object?>{call.rootField ?? '': 1},
    clock: latencyClock,
  )..latency = const Duration(seconds: 5);
  await latencyPort.execute(
    pingOp,
    variables: const <String, Object?>{},
    context: ZfaContext.root(clock: latencyClock),
  );
  expectEq(
    latencyClock.nowMillis - latencyStart,
    5000,
    'latency is paid on the injected virtual clock',
  );
  var token = 'tok-A';
  final tokenPort = FakeGraphqlPort(
    handler: (call) => <String, Object?>{call.rootField ?? '': 1},
    tokenProvider: () => token,
  );
  await tokenPort.execute(
    pingOp,
    variables: const <String, Object?>{},
    context: ctx,
  );
  token = 'tok-B';
  await tokenPort.execute(
    pingOp,
    variables: const <String, Object?>{},
    context: ctx,
  );
  expectEq(tokenPort.sent.map((call) => call.token).toList(), <String?>[
    'tok-A',
    'tok-B',
  ], 'the token is read per request, never captured at construction');

  // --- VendureFixtures decode through the generated codecs ------------------
  final product = unwrapBoundaryOk(
    Product.fromWire(VendureFixtures.productWire(seed: 3)),
    'product fixture',
  );
  expectEq(product.id, 'id-3');
  final collection = unwrapBoundaryOk(
    Collection.fromWire(VendureFixtures.collectionWire(seed: 2)),
    'collection fixture',
  );
  expectEq(collection.id, 'id-2');
  final order = unwrapBoundaryOk(
    Order.fromWire(VendureFixtures.orderWire(seed: 5)),
    'order fixture',
  );
  expectEq(order.code, 'order-5');
  expectEq(order.id, 'order-5');
  expectTrue(order.lines.isEmpty, 'order fixture has empty lines');
  final address = unwrapBoundaryOk(
    Address.fromWire(VendureFixtures.addressWire(seed: 1)),
    'address fixture',
  );
  expectEq(address.id, 'address-1');
  expectEq(address.streetLine1, '1 Test Street');
  final customer = unwrapBoundaryOk(
    Customer.fromWire(VendureFixtures.customerWire(seed: 1)),
    'customer fixture',
  );
  expectEq(customer.id, 'id-1');
  final currentUser = unwrapBoundaryOk(
    CurrentUser.fromWire(VendureFixtures.currentUser(seed: 2)),
    'currentUser fixture',
  );
  expectEq(currentUser.id, 'id-2');
  expectEq(
    VendureFixtures.productWire(seed: 1),
    VendureFixtures.productWire(seed: 1),
    'a seed is deterministic',
  );
  expectTrue(
    !deepEq(
      VendureFixtures.productWire(seed: 1),
      VendureFixtures.productWire(seed: 2),
    ),
    'different seeds differ',
  );
  expectEq(
    VendureFixtures.connection(<Map<String, Object?>>[
      <String, Object?>{'id': 'a'},
      <String, Object?>{'id': 'b'},
    ]),
    <String, Object?>{
      'items': <Object?>[
        <String, Object?>{'id': 'a'},
        <String, Object?>{'id': 'b'},
      ],
      'totalItems': 2,
    },
  );
  expectEq(
    VendureFixtures.connection(
      const <Map<String, Object?>>[],
      totalItems: 9,
    )['totalItems'],
    9,
    'an explicit total wins',
  );
  final errorUnion = VendureFixtures.errorUnion(
    'InsufficientStockError',
    errorCode: 'E',
    message: 'm',
    extra: <String, Object?>{'x': 1},
  );
  expectEq(errorUnion, <String, Object?>{
    '__typename': 'InsufficientStockError',
    'errorCode': 'E',
    'message': 'm',
    'x': 1,
  });
  expectTrue(
    isVendureErrorPayload(errorUnion),
    'the fixture is an error union',
  );
  expectEq(
    VendureFixtures.errorUnion('T', errorCode: 'E')['message'],
    'The operation failed',
    'default message',
  );
  expectEq(
    VendureFixtures.invalidCredentials()['errorCode'],
    'INVALID_CREDENTIALS_ERROR',
  );
  expectEq(
    unwrapBoundaryOk(Product.fromWire(product.toWire()), 'product round-trip'),
    product,
  );
  expectEq(
    unwrapBoundaryOk(Order.fromWire(order.toWire()), 'order round-trip'),
    order,
  );
  expectEq(
    unwrapBoundaryOk(Address.fromWire(address.toWire()), 'address round-trip'),
    address,
  );
  expectEq(
    unwrapBoundaryOk(
      CurrentUser.fromWire(currentUser.toWire()),
      'user round-trip',
    ),
    currentUser,
  );
  expectEq(product.copyWith(name: 'X').name, 'X');
  expectEq(product.copyWith(), product, 'copyWith with no change is equal');
  expectTrue(product.copyWith(name: 'X') != product);

  // --- FakeVendureClient ----------------------------------------------------
  final client = FakeVendureClient();
  expectEq(
    client.clock.now,
    DateTime.utc(2026, 1, 1),
    'the seed-0 clock starts pinned to its epoch',
  );
  expectTrue(client.commerce.gateway.idempotency != null, 'idempotency on');
  expectTrue(client.commerce.gateway.flightRecorder != null, 'recorder on');
  expectEq(
    client.commerce.gateway.flightRecorder?.entryCount,
    0,
    'the recorder starts empty',
  );
  final bare = FakeVendureClient(
    withIdempotency: false,
    withFlightRecorder: false,
  );
  expectTrue(bare.commerce.gateway.idempotency == null, 'idempotency off');
  expectTrue(bare.commerce.gateway.flightRecorder == null, 'recorder off');
  final customStore = ZfaStore(
    registry: ZfaTypeRegistry(defaultCommerceDescriptors),
  );
  final customStorage = InMemoryOutboxStorage();
  final custom = FakeVendureClient(
    store: customStore,
    outboxStorage: customStorage,
  );
  expectTrue(identical(custom.commerce.store, customStore), 'store honored');
  expectTrue(identical(custom.outboxStorage, customStorage), 'storage honored');
  expectTrue(
    identical(custom.outbox.outbox, custom.commerce.order.outbox?.outbox),
  );
  expectTrue(
    identical(client.commerce.session, client.session),
    'the domains share the client session',
  );

  final clientCtx = ZfaContext.root(clock: client.clock);
  final before = client.clock.now;
  client.advance(const Duration(minutes: 5));
  expectEq(
    client.clock.now.difference(before),
    const Duration(minutes: 5),
    'advance moves the simulated clock',
  );
  expectEq(
    clientCtx.clock.nowMillis,
    client.clock.nowMillis,
    'a context over the clock sees the same time',
  );

  client.goOffline();
  final offline = unwrapErr(
    await client.commerce.catalog.products(context: clientCtx),
    'offline',
  );
  expectTrue(offline is NetworkFailure);
  expectEq(offline.code, 'vendure.offline');
  client.goOnline();
  client.server.set('products', VendureFixtures.connection(const []));
  unwrapOk(
    await client.commerce.catalog.products(context: clientCtx),
    'online',
  );
  expectEq(client.server.calls, 1, 'only the online call reached the server');

  client.requireToken('t1');
  expectEq(client.session.token, 't1');
  expectEq(client.server.requiredToken, 't1');
  await client.commerce.catalog.products(context: clientCtx);
  expectEq(
    client.port.sent.last.token,
    't1',
    'the port read the session token',
  );
  client.rotateToken('t2');
  expectEq(client.session.token, 't2');
  expectEq(client.server.requiredToken, 't2');
  await client.commerce.catalog.products(context: clientCtx);
  expectEq(
    client.port.sent.last.token,
    't2',
    'rotation is visible per request',
  );
  client.expireToken();
  expectEq(client.server.requiredToken, 'expired-t2');
  expectEq(client.session.token, 't2', 'expireToken only moves the server');
  final expired = unwrapErr(
    await client.commerce.catalog.products(context: clientCtx),
    'expired',
  );
  expectTrue(expired is UnauthenticatedFailure);
  expectEq(expired.code, 'UNAUTHORIZED');
  client.server.requiredToken = null;

  client.goOffline();
  final queued = await client.commerce.order.addVariant(
    'v',
    1,
    context: clientCtx,
  );
  switch (queued) {
    case VendureQueued<Order>(:final requestId):
      expectTrue(requestId.startsWith('auto-'), 'auto id: $requestId');
    case VendureApplied<Order>() || VendureRejected<Order>():
      throw StateError('expected the offline edit to be queued');
  }
  final pending = await client.outboxStorage.readPending();
  expectEq(pending.length, 1, 'the outbox storage holds the queued edit');
  expectEq(await client.outbox.pendingCount, 1);

  // Zero network: every call above crossed FakeGraphqlPort only, and the
  // in-memory server counted exactly the ones that were not short-circuited.
  expectTrue(
    client.port.sent.length > client.server.calls,
    'offline calls never reach the server',
  );
  expectTrue(client.server.calls > 0, 'the server answered online calls');
  return null;
}

extension on GraphqlOperation<Map<String, Object?>, Map<String, Object?>> {
  /// Runs this operation on [port] with empty variables (test sugar).
  Future<Result<GraphqlResponseEnvelope<Map<String, Object?>>, AppFailure>>
  executeOn(GraphqlPort port, ZfaContext context) => port.execute(
    this,
    variables: const <String, Object?>{},
    context: context,
  );
}
