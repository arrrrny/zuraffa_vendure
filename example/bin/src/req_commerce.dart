import 'dart:async';

import 'package:vendure/testing.dart';
import 'package:vendure/vendure.dart' as vendure show VendureGraphqlOperation;
import 'package:vendure/vendure.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

import 'req_helpers.dart';

/// REQ-05 — gateway, decode helpers, admin registry, custom ops and system.
Future<String?> req05CommerceGatewayAndDecodeHelpers() async {
  final client = FakeVendureClient();
  final ctx = ZfaContext.root(clock: client.clock);
  final commerce = client.commerce;

  // --- composition root & defaultCommerceDescriptors -----------------------
  expectEq(defaultCommerceDescriptors.length, 7, 'seven default descriptors');
  for (final descriptor in defaultCommerceDescriptors) {
    expectTrue(
      commerce.store.registry.contains(descriptor.typeName),
      '${descriptor.typeName} registered in the store registry',
    );
  }
  expectTrue(
    identical(commerce.auth.session, commerce.session),
    'auth shares the rotating session',
  );
  expectTrue(
    identical(commerce.registry.listChannels.gateway, commerce.gateway),
    'admin registry shares the gateway when no adminPort is given',
  );
  expectTrue(
    identical(commerce.custom.gateway, commerce.gateway),
    'custom operations share the gateway',
  );
  expectThrows<ArgumentError>(
    () => VendureCommerce.create(
      port: client.port,
      store: ZfaStore(
        registry: ZfaTypeRegistry(const <ZorphyEntityDescriptor>[]),
      ),
    ),
    'a store missing a default descriptor is refused',
  );

  // VendureCommercePayload is the untyped JSON map every decoder reads.
  const VendureCommercePayload payload = <String, Object?>{'k': 'v'};
  expectEq(payload['k'], 'v', 'payload typedef is a JSON map');

  // --- pruneNulls (one level, keeps falsy non-null values) ------------------
  final pruned = pruneNulls(<String, Object?>{
    'a': null,
    'b': false,
    'c': 0,
    'd': '',
    'e': 'keep',
    'f': <String, Object?>{'inner': null},
  });
  expectEq(pruned.length, 5, 'pruneNulls drops exactly the null entries');
  expectTrue(!pruned.containsKey('a'), 'null entry dropped');
  expectEq(pruned['b'], false, 'false kept');
  expectEq(pruned['c'], 0, 'zero kept');
  expectEq(pruned['d'], '', 'empty string kept');
  expectEq(pruned['e'], 'keep', 'value kept');
  expectTrue(
    (pruned['f'] as Map<String, Object?>).containsKey('inner'),
    'nested nulls are untouched (prune is one level)',
  );

  // --- decodeConnection -----------------------------------------------------
  final page = decodeConnection<String>(
    <String, Object?>{
      'items': <Object?>[
        <String, Object?>{'id': 'a'},
        <String, Object?>{'id': 'b'},
      ],
      'totalItems': 42,
    },
    path: '/conn',
    decodeItem: (item, _) => '${item['id']}',
  );
  expectEq(page.items, <String>['a', 'b'], 'connection items decode');
  expectEq(page.totalItems, 42, 'connection totalItems');
  expectThrows<UnsupportedError>(
    () => page.items.add('c'),
    'connection items are unmodifiable',
  );
  final noTotal = decodeConnection<String>(
    <String, Object?>{
      'items': <Object?>[
        <String, Object?>{'id': 'a'},
      ],
    },
    path: '/conn',
    decodeItem: (item, _) => '${item['id']}',
  );
  expectEq(noTotal.totalItems, 1, 'missing totalItems falls back to count');
  final badTotal = decodeConnection<String>(
    <String, Object?>{'items': <Object?>[], 'totalItems': 'x'},
    path: '/conn',
    decodeItem: (item, _) => '',
  );
  expectEq(badTotal.totalItems, 0, 'non-numeric totalItems falls back');
  expectEq(
    raisedFailure(
      () => decodeConnection<String>(
        <String, Object?>{'items': 'no'},
        path: '/conn',
        decodeItem: (item, _) => '',
      ),
      'items',
    ).code,
    'vendure.boundary',
    'items must be a list',
  );
  expectEq(
    raisedFailure(
      () => decodeConnection<String>(
        <String, Object?>{
          'items': <Object?>[1],
        },
        path: '/conn',
        decodeItem: (item, _) => '',
      ),
      'item',
    ).code,
    'vendure.boundary',
    'items must be objects',
  );
  expectEq(
    raisedFailure(
      () => decodeConnection<String>(
        const <String, Object?>{},
        path: '/conn',
        decodeItem: (item, _) => '',
      ),
      'missing',
    ).code,
    'vendure.boundary',
    'missing items is a boundary failure',
  );

  // --- commerceObject / commerceList / commerceField / commerceFieldList ---
  expectEq(commerceObject(<String, Object?>{'k': 1}, path: '/o')['k'], 1);
  expectEq(
    commerceObject(<Object?, Object?>{1: 'one'}, path: '/o')['1'],
    'one',
    'non-string keys are stringified',
  );
  for (final bad in <Object?>['str', null, <Object?>[], 3]) {
    expectEq(
      raisedFailure(() => commerceObject(bad, path: '/o'), 'object').code,
      'vendure.boundary',
      'commerceObject rejects ${bad.runtimeType}',
    );
  }
  expectEq(commerceList(<Object?>[1, 2], path: '/l').length, 2);
  expectEq(
    raisedFailure(
      () => commerceList(<String, Object?>{}, path: '/l'),
      'list',
    ).code,
    'vendure.boundary',
    'commerceList rejects a map',
  );
  expectEq(
    commerceField(<String, Object?>{
      'f': <String, Object?>{'k': 'v'},
    }, 'f')['k'],
    'v',
  );
  for (final bad in <Object?>[null, 3, <Object?>[]]) {
    expectEq(
      raisedFailure(
        () => commerceField(<String, Object?>{'f': bad}, 'f'),
        'field',
      ).code,
      'vendure.boundary',
      'commerceField rejects ${bad.runtimeType}',
    );
  }
  expectEq(
    raisedFailure(
      () => commerceField(const <String, Object?>{}, 'f'),
      'f',
    ).code,
    'vendure.boundary',
    'missing field is a boundary failure',
  );
  expectEq(
    commerceFieldList(<String, Object?>{
      'f': <Object?>[1],
    }, 'f').length,
    1,
  );
  expectEq(
    raisedFailure(
      () => commerceFieldList(<String, Object?>{'f': 'x'}, 'f'),
      'list',
    ).code,
    'vendure.boundary',
    'commerceFieldList rejects a non-list',
  );

  // --- commerceEntity -------------------------------------------------------
  expectEq(
    commerceEntity<int>(const BoundaryOk<int>(7), path: '/e'),
    7,
    'entity ok',
  );
  final entityFailure = raisedFailure(
    () => commerceEntity(
      const BoundaryErr<int>(
        targetType: 'int',
        violations: <FieldViolation>[
          FieldViolation(path: '/e/x', expected: 'int', actual: 'str'),
        ],
      ),
      path: '/e',
    ),
    'entity',
  );
  expectEq(entityFailure.code, 'vendure.boundary', 'entity failure code');
  expectTrue(
    entityFailure.message.contains('/e/x expected int got str'),
    'entity failure names every violation: ${entityFailure.message}',
  );

  // --- error-union vocabulary -----------------------------------------------
  expectEq(vendureErrorTypenames.length, 26, 'error typenames');
  for (final name in <String>[
    'ErrorResult',
    'InsufficientStockError',
    'OrderModificationError',
    'NoActiveOrderError',
    'InvalidCredentialsError',
    'CouponCodeLimitError',
    'OrderTaxModeError',
  ]) {
    expectTrue(vendureErrorTypenames.contains(name), '$name is an error');
  }
  expectTrue(
    isVendureErrorPayload(<String, Object?>{'__typename': 'OrderLimitError'}),
    'typename match',
  );
  expectTrue(
    isVendureErrorPayload(<String, Object?>{'errorCode': 'ANY'}),
    'errorCode match',
  );
  expectTrue(
    isVendureErrorPayload(<String, Object?>{
      '__typename': 'Unknown',
      'errorCode': 'X',
    }),
    'errorCode wins over an unknown typename',
  );
  expectTrue(
    !isVendureErrorPayload(<String, Object?>{'__typename': 'Order'}),
    'success typename is not an error',
  );
  expectTrue(
    !isVendureErrorPayload(<String, Object?>{'__typename': 42}),
    'non-string typename ignored',
  );
  expectTrue(
    !isVendureErrorPayload(<String, Object?>{'errorCode': 42}),
    'non-string errorCode ignored',
  );
  expectTrue(
    !isVendureErrorPayload(const <String, Object?>{}),
    'empty payload is not an error',
  );

  // --- commerceUnionError maps server codes onto the kernel's failure union --
  AppFailure unionError(Map<String, Object?> error) =>
      raisedFailure(() => commerceUnionError(error, operation: 'op'), 'union');
  final unauthenticated = unionError(<String, Object?>{
    'errorCode': 'INVALID_CREDENTIALS_ERROR',
    'message': 'nope',
  });
  expectTrue(
    unauthenticated is UnauthenticatedFailure,
    'INVALID_CREDENTIALS_ERROR -> UnauthenticatedFailure',
  );
  expectEq(unauthenticated.code, 'INVALID_CREDENTIALS_ERROR');
  expectEq(unauthenticated.message, 'nope');
  for (final code in <String>[
    'NOT_AUTHENTICATED_ERROR',
    'NATIVE_AUTH_STRATEGY_ERROR',
  ]) {
    expectTrue(
      unionError(<String, Object?>{'errorCode': code})
          is UnauthenticatedFailure,
      '$code -> UnauthenticatedFailure',
    );
  }
  expectTrue(
    unionError(<String, Object?>{'errorCode': 'FORBIDDEN_ERROR'})
        is PolicyDeniedFailure,
    'FORBIDDEN_ERROR -> PolicyDeniedFailure',
  );
  for (final code in <String>[
    'ORDER_MODIFICATION_ERROR',
    'ORDER_STATE_TRANSITION_ERROR',
    'EMAIL_ADDRESS_CONFLICT_ERROR',
    'ALREADY_LOGGED_IN_ERROR',
  ]) {
    expectTrue(
      unionError(<String, Object?>{'errorCode': code}) is ConflictFailure,
      '$code -> ConflictFailure',
    );
  }
  for (final code in <String>[
    'PASSWORD_VALIDATION_ERROR',
    'NEGATIVE_QUANTITY_ERROR',
    'INSUFFICIENT_STOCK_ERROR',
    'ORDER_LIMIT_ERROR',
    'COUPON_CODE_INVALID_ERROR',
    'COUPON_CODE_EXPIRED_ERROR',
    'COUPON_CODE_LIMIT_ERROR',
    'INELIGIBLE_SHIPPING_METHOD_ERROR',
    'INELIGIBLE_PAYMENT_METHOD_ERROR',
    'PAYMENT_FAILED_ERROR',
    'PAYMENT_DECLINED_ERROR',
  ]) {
    final failure = unionError(<String, Object?>{
      'errorCode': code,
      'message': 'm',
    });
    expectTrue(failure is UnexpectedFailure, '$code -> UnexpectedFailure');
    expectEq(failure.code, code, '$code keeps its code');
    expectEq(failure.message, 'm', '$code keeps its message');
  }
  expectEq(
    unionError(<String, Object?>{'message': 'odd'}).code,
    'vendure.error',
    'no code -> vendure.error',
  );
  expectEq(
    unionError(<String, Object?>{'__typename': 'SomethingError'}).code,
    'SomethingError',
    'typename is used when no errorCode is present',
  );
  expectEq(
    unionError(const <String, Object?>{}).message,
    'The op operation failed',
    'default message names the operation',
  );

  // --- commerceUnion --------------------------------------------------------
  expectEq(
    commerceUnion<String>(
      <String, Object?>{'__typename': 'Order', 'id': 'o1'},
      operation: 'x',
      decode: (success) => '${success['id']}',
    ),
    'o1',
    'commerceUnion decodes the success branch',
  );
  expectThrows<UnauthenticatedFailure>(
    () => commerceUnion<int>(
      <String, Object?>{'errorCode': 'INVALID_CREDENTIALS_ERROR'},
      operation: 'x',
      decode: (_) => 1,
    ),
    'commerceUnion raises the error branch',
  );

  // --- VendureCommerceGateway -----------------------------------------------
  final gateway = commerce.gateway;
  expectTrue(gateway.flightRecorder != null, 'flight recorder wired');
  expectTrue(gateway.idempotency != null, 'idempotency store wired');
  client.server.set(
    'products',
    VendureFixtures.connection(<Map<String, Object?>>[
      VendureFixtures.productWire(seed: 1),
      VendureFixtures.productWire(seed: 2),
    ], totalItems: 2),
  );
  final productsPage = unwrapOk(
    await commerce.catalog.products(context: ctx),
    'catalog.products',
  );
  expectEq(productsPage.items.length, 2, 'two products decoded');
  expectEq(productsPage.totalItems, 2, 'page total');
  expectEq(
    productsPage.items[0].id,
    VendureFixtures.product(seed: 1).id,
    'summary id',
  );
  expectTrue(productsPage.items[0].assets.isEmpty, 'summary relations empty');

  final decoderThrow = unwrapErr(
    await gateway.dispatch<int>(
      vendureIntent(VendureCommerceOperation.products),
      ctx,
      decode: (_) => throw StateError('boom'),
    ),
    'decoder throw',
  );
  expectTrue(
    decoderThrow is UnexpectedFailure,
    'a non-AppFailure decoder throw becomes Err(UnexpectedFailure)',
  );
  final decoderFailure = unwrapErr(
    await gateway.dispatch<int>(
      vendureIntent(VendureCommerceOperation.products),
      ctx,
      decode: (_) => throw AppFailure.conflict(message: 'c', code: 'cc'),
    ),
    'decoder AppFailure',
  );
  expectTrue(
    decoderFailure is ConflictFailure && decoderFailure.code == 'cc',
    'an AppFailure decoder throw is returned as-is',
  );

  // An unset seed is an explicit null envelope (an empty resource), which
  // decodes as `vendure.empty`/`vendure.not_found`; a port with no handler at
  // all is what answers `vendure.fake_unscripted`.
  client.server.clear();
  final nullProduct = unwrapErr(
    await gateway.dispatch<VendureCommercePayload>(
      vendureIntent(
        VendureCommerceOperation.productById,
        variables: <String, Object?>{'id': 'x'},
      ),
      ctx,
      decode: (p) => commerceField(p, 'product'),
    ),
    'null product',
  );
  expectEq(nullProduct.code, 'vendure.boundary', 'a null field is a boundary');
  final unscripted = unwrapErr(
    await VendureCommerceGateway(port: FakeGraphqlPort())
        .dispatch<VendureCommercePayload>(
          vendureIntent(
            VendureCommerceOperation.productById,
            variables: <String, Object?>{'id': 'x'},
          ),
          ctx,
          decode: (p) => p,
        ),
    'unscripted',
  );
  expectTrue(unscripted is NotFoundFailure, 'unscripted -> NotFoundFailure');
  expectEq(unscripted.code, 'vendure.fake_unscripted', 'unscripted code');

  final emptySubscription = unwrapErr(
    await VendureCommerceGateway(port: _EmptySubscriptionPort())
        .dispatch<VendureCommercePayload>(
          vendureCustomIntent(
            document: 'subscription Tick { tick }',
            rootField: 'tick',
            kind: VendureCommerceKind.subscription,
          ),
          ctx,
          decode: (p) => p,
        ),
    'empty subscription',
  );
  expectEq(
    emptySubscription.code,
    'vendure.subscription_empty',
    'an empty subscription is a typed failure',
  );

  client.server.set('addItemToOrder', VendureFixtures.orderWire());
  final keyedIntent = vendureIntent(
    VendureCommerceOperation.addItem,
    variables: <String, Object?>{'productVariantId': 'v', 'quantity': 1},
    idempotencyKey: 'idem-1',
  );
  final beforeKeyed = client.port.count('addItemToOrder');
  unwrapOk(
    await gateway.dispatch<VendureCommercePayload>(
      keyedIntent,
      ctx,
      decode: (p) => p,
    ),
    'keyed first',
  );
  unwrapOk(
    await gateway.dispatch<VendureCommercePayload>(
      keyedIntent,
      ctx,
      decode: (p) => p,
    ),
    'keyed replay',
  );
  expectEq(
    client.port.count('addItemToOrder'),
    beforeKeyed + 1,
    'a replay-safe keyed intent is sent once',
  );

  // --- VendureAdminRegistry -------------------------------------------------
  final channelWire = ChannelMockData.single().toWire();
  client.server.set('channels', <String, Object?>{
    'items': <Object?>[channelWire],
    'totalItems': 1,
  });
  final channels = unwrapOk(
    await commerce.registry.channels(context: ctx),
    'registry.channels',
  );
  expectEq(channels.channels.items.single.id, ChannelMockData.single().id);
  expectEq(channels.channels.totalItems, 1);
  expectEq(client.port.sent.last.rootField, 'channels');
  expectEq(client.port.sent.last.kind, 'query');

  final endpointWire = UrlEndpointMockData.single().toWire();
  client.server.set('getAllUrlEndpoints', <Object?>[endpointWire]);
  final endpoints = unwrapOk(
    await commerce.registry.urlEndpoints(context: ctx),
    'registry.urlEndpoints',
  );
  expectEq(endpoints.getAllUrlEndpoints.single.id, endpointWire['id']);

  client.server.set(
    'getUrlEndpoint',
    UrlEndpointMockData.single(seed: 4).toWire(),
  );
  final fetchedEndpoint = unwrapOk(
    await commerce.registry.urlEndpoint('ue-4', context: ctx),
    'registry.urlEndpoint',
  );
  expectEq(
    fetchedEndpoint.getUrlEndpoint?.id,
    UrlEndpointMockData.single(seed: 4).id,
  );
  expectEq(client.port.sent.last.variables['id'], 'ue-4');

  client.server.set(
    'updateUrlEndpoint',
    UrlEndpointMockData.single(seed: 5).toWire(),
  );
  final savedEndpoint = unwrapOk(
    await commerce.registry.updateUrlEndpoint(
      'ue-5',
      UpdateUrlEndpointInput.fromTrusted(urlPattern: '/new', priority: 3),
      idempotencyKey: 'save-1',
      context: ctx,
    ),
    'registry.updateUrlEndpoint',
  );
  expectEq(
    savedEndpoint.updateUrlEndpoint.id,
    UrlEndpointMockData.single(seed: 5).id,
  );
  final saveCall = client.port.sent.last;
  expectEq(saveCall.kind, 'mutation', 'save is a mutation');
  expectEq(saveCall.rootField, 'updateUrlEndpoint');
  expectEq(saveCall.variables['id'], 'ue-5');
  expectEq(
    (saveCall.variables['input'] as Map<String, Object?>)['urlPattern'],
    '/new',
  );

  client.server.clear();
  expectEq(
    unwrapErr(
      await VendureAdminRegistry(
        gateway: VendureCommerceGateway(port: FakeGraphqlPort()),
      ).channels(context: ctx),
      'registry unscripted',
    ).code,
    'vendure.fake_unscripted',
    'an unscripted admin call is a typed failure',
  );

  // --- VendureCustomOperations ----------------------------------------------
  // `decode` takes a JSON object, so a root field must select an object; a
  // scalar rides `rootField: null` (the whole `data` object) instead.
  final pingOperation =
      vendure.VendureGraphqlOperation<
        Map<String, Object?>,
        Map<String, Object?>
      >(
        document: 'query Ping { ping }',
        variables: const <String, Object?>{},
        encodeVariables: (variables) => variables,
        decode: (data) => data,
        rootField: 'ping',
        operationName: 'Ping',
      );
  client.server.set('ping', <String, Object?>{'value': 'pong', 'n': 1});
  expectEq(
    unwrapOk(await commerce.custom.query(pingOperation, ctx), 'custom.query'),
    <String, Object?>{'value': 'pong', 'n': 1},
  );
  expectEq(client.port.sent.last.rootField, 'ping');
  expectEq(client.port.sent.last.kind, 'query');
  client.server.set('ping', 'pong');
  expectEq(
    unwrapErr(
      await commerce.custom.query(pingOperation, ctx),
      'scalar root field',
    ).code,
    'vendure.boundary',
    'a scalar under an object root field is a boundary failure',
  );

  final scalarOperation =
      vendure.VendureGraphqlOperation<Map<String, Object?>, String>(
        document: 'query PingScalar { ping }',
        variables: const <String, Object?>{},
        encodeVariables: (variables) => variables,
        decode: (data) => '${data['ping']}',
      );
  expectEq(
    unwrapOk(await commerce.custom.query(scalarOperation, ctx), 'scalar'),
    'pong',
    'a scalar rides the whole data object',
  );

  final flagOperation =
      vendure.VendureGraphqlOperation<Map<String, Object?>, bool>(
        document: 'mutation Flag { ok }',
        variables: const <String, Object?>{},
        encodeVariables: (variables) => variables,
        decode: (data) => data['ok'] == true,
      );
  client.server.set('ok', true);
  expectEq(
    unwrapOk(
      await commerce.custom.mutate(flagOperation, ctx, idempotencyKey: 'f1'),
      'custom.mutate',
    ),
    true,
  );
  expectEq(client.port.sent.last.kind, 'mutation');

  final wholeOperation =
      vendure.VendureGraphqlOperation<
        Map<String, Object?>,
        Map<String, Object?>
      >(
        document: 'query Whole { a }',
        variables: const <String, Object?>{},
        encodeVariables: (variables) => variables,
        decode: (data) => data,
      );
  client.server.set('a', 1);
  expectEq(
    unwrapOk(
      await commerce.custom.query(wholeOperation, ctx),
      'custom whole',
    )['a'],
    1,
    'a document naming no root field decodes the whole data object',
  );

  final badOperation =
      vendure.VendureGraphqlOperation<
        Map<String, Object?>,
        Map<String, Object?>
      >(
        document: 'query Bad { b }',
        variables: const <String, Object?>{},
        encodeVariables: (variables) => variables,
        decode: (data) => data,
        rootField: 'b',
      );
  client.server.set('b', 12345);
  expectEq(
    unwrapErr(
      await commerce.custom.query(badOperation, ctx),
      'custom wrong type',
    ).code,
    'vendure.boundary',
    'a wrong-typed custom payload is a typed failure',
  );

  // --- VendureSystem: cache-first, refresh, countries, currencies -----------
  client.server.set('activeChannel', channelWire);
  final channel = unwrapOk(
    await commerce.system.activeChannel(context: ctx),
    'system.activeChannel',
  );
  expectEq(channel.id, ChannelMockData.single().id);
  final channelCalls = client.port.count('activeChannel');
  final channelAgain = unwrapOk(
    await commerce.system.activeChannel(context: ctx),
    'system.activeChannel cached',
  );
  expectEq(channelAgain, channel, 'cached channel served');
  expectEq(
    client.port.count('activeChannel'),
    channelCalls,
    'a cache hit skips the port',
  );
  unwrapOk(
    await commerce.system.activeChannel(refresh: true, context: ctx),
    'system.activeChannel refresh',
  );
  expectEq(
    client.port.count('activeChannel'),
    channelCalls + 1,
    'refresh bypasses the cache',
  );

  client.server.set('availableCountries', <Object?>[
    CountryMockData.single(seed: 0).toWire(),
    CountryMockData.single(seed: 1).toWire(),
  ]);
  final countries = unwrapOk(
    await commerce.system.getAvailableCountries(
      vendureIntent(VendureCommerceOperation.availableCountries),
      ctx,
    ),
    'system.getAvailableCountries',
  );
  expectEq(countries.length, 2);
  expectEq(countries[0].id, CountryMockData.single().id);
  client.server.set('availableCountries', 'not-a-list');
  expectEq(
    unwrapErr(
      await commerce.system.getAvailableCountries(
        vendureIntent(VendureCommerceOperation.availableCountries),
        ctx,
      ),
      'countries bad',
    ).code,
    'vendure.boundary',
  );

  client.server.set('activeChannel', <String, Object?>{
    'id': 'ch',
    'defaultCurrencyCode': 'USD',
    'availableCurrencyCodes': <Object?>['USD', 'EUR', 'TRY'],
  });
  final policy = unwrapOk(
    await commerce.system.getCurrencies(
      vendureIntent(VendureCommerceOperation.currencies),
      ctx,
    ),
    'system.getCurrencies',
  );
  expectEq(policy.defaultCurrencyCode, 'USD');
  expectEq(policy.availableCurrencyCodes, <String>['USD', 'EUR', 'TRY']);
  expectThrows<UnsupportedError>(
    () => policy.availableCurrencyCodes.add('X'),
    'policy list is unmodifiable',
  );
  expectEq(
    client.port.sent.last.rootField,
    'activeChannel',
    'the currencies query rides the activeChannel root field',
  );
  client.server.set('activeChannel', <String, Object?>{'id': 'ch'});
  expectEq(
    unwrapErr(
      await commerce.system.getCurrencies(
        vendureIntent(VendureCommerceOperation.currencies),
        ctx,
      ),
      'currencies missing',
    ).code,
    'vendure.boundary',
    'a channel without currency codes is a boundary failure',
  );

  // WORKAROUND(tax-rates-query-rate-field): https://github.com/arrrrny/zuraffa_vendure/issues/94 — .workarounds/tax-rates-query-rate-field/workaround.md
  // `getTaxRatesQuery` selects `TaxRate.rate`, a field the schema does not
  // define (it is `value`). The fake server does not validate documents, so the
  // seed uses the schema's `value` key to exercise the real decoding path.
  client.server.set('taxRates', <String, Object?>{
    'items': <Object?>[
      <String, Object?>{
        'id': 'tax-1',
        'name': 'VAT',
        'enabled': true,
        'value': 20.0,
        'zone': <String, Object?>{'id': 'z', 'name': 'EU'},
      },
      <String, Object?>{'id': 'tax-2', 'name': 'Old', 'enabled': false},
    ],
    'totalItems': 2,
  });
  final regions = unwrapOk(
    await commerce.system.getTaxRegions(
      vendureIntent(VendureCommerceOperation.taxRates),
      ctx,
    ),
    'system.getTaxRegions',
  );
  expectEq(regions.length, 2);
  final (:id, :name, :enabled, :value, :zoneName) = regions[0];
  expectEq(id, 'tax-1');
  expectEq(name, 'VAT');
  expectTrue(enabled);
  expectEq(value, 20.0, 'rate decoded from the schema field');
  expectEq(zoneName, 'EU');
  expectEq(regions[1].value, 0.0, 'a missing value decodes as 0');
  expectEq(regions[1].zoneName, null, 'a missing zone decodes as null');
  expectTrue(!regions[1].enabled);
  final taxDocument = client.port.sent.last.document;
  expectTrue(
    RegExp(r'\brate\b').hasMatch(taxDocument) &&
        !RegExp(r'\bvalue\b').hasMatch(taxDocument),
    'Drift probe (#94): the shipped document selects `rate`',
  );
  return 'WORKAROUND arrrrny/zuraffa_vendure#94';
}

/// REQ-06 — intents, wire codecs, semantics and the built-in query documents.
Future<String?> req06CommerceIntentsAndQueries() async {
  final client = FakeVendureClient();
  final ctx = ZfaContext.root(clock: client.clock);

  // --- VendureCommerceKind / VendureCommerceOperation catalog ---------------
  expectEq(VendureCommerceKind.values.length, 4, 'four commerce kinds');
  expectEq(VendureCommerceKind.values, <VendureCommerceKind>[
    VendureCommerceKind.query,
    VendureCommerceKind.mutation,
    VendureCommerceKind.list,
    VendureCommerceKind.subscription,
  ]);
  expectEq(VendureCommerceOperation.values.length, 52, 'operation catalog');
  expectEq(VendureCommerceOperation.custom.document, '', 'custom document');
  expectEq(VendureCommerceOperation.custom.name, 'custom');
  expectTrue(VendureCommerceOperation.addItem.isMutation);
  expectTrue(!VendureCommerceOperation.addItem.isSubscription);
  expectTrue(VendureCommerceOperation.addItem.offlineQueueable);
  expectTrue(!VendureCommerceOperation.addPayment.offlineQueueable);
  expectTrue(!VendureCommerceOperation.products.isMutation);
  expectEq(VendureCommerceOperation.addItem.rootField, 'addItemToOrder');
  expectEq(VendureCommerceOperation.addItem.kind, VendureCommerceKind.mutation);
  expectEq(VendureCommerceOperation.search.kind, VendureCommerceKind.query);

  // --- vendureIntent & semantics --------------------------------------------
  final plain = vendureIntent(VendureCommerceOperation.products);
  expectEq(plain.operation, VendureCommerceOperation.products);
  expectEq(plain.variables, const <String, Object?>{});
  expectTrue(plain.idempotencyKey == null);
  expectTrue(plain.rootField == null);
  expectTrue(plain.customDocument == null);
  expectTrue(plain.kind == null);
  expectTrue(plain.operationName == null);
  expectTrue(!plain.refresh);
  expectEq(plain.effectiveKind, VendureCommerceKind.list);
  expectEq(plain.effectiveRootField, 'products');
  expectEq(plain.effectiveOperationName, 'products');
  expectEq(plain.document, VendureCommerceOperation.products.document);
  expectTrue(!plain.isMutation);
  expectTrue(plain.isReplaySafe, 'queries replay safely');
  expectTrue(!plain.isOfflineQueueable);
  expectEq(plain.describe(), 'VendureCommerceIntent(products)');
  expectThrows<UnsupportedError>(
    () => plain.variables['x'] = 1,
    'variables are unmodifiable',
  );

  final keyed = vendureIntent(
    VendureCommerceOperation.addItem,
    variables: <String, Object?>{'productVariantId': 'v1', 'quantity': 2},
    idempotencyKey: 'k-1',
    refresh: true,
  );
  expectTrue(keyed.isMutation);
  expectTrue(keyed.isReplaySafe, 'a keyed mutation replays safely');
  expectTrue(keyed.isOfflineQueueable);
  expectTrue(keyed.refresh);
  expectEq(keyed.describe(), 'VendureCommerceIntent(addItem, key: k-1)');
  final unkeyed = vendureIntent(VendureCommerceOperation.addItem);
  expectTrue(!unkeyed.isReplaySafe, 'an unkeyed mutation is replay-unsafe');

  final custom = vendureCustomIntent(
    document: 'query P { ping }',
    rootField: 'ping',
    variables: <String, Object?>{'a': 1},
    idempotencyKey: 'idem',
    operationName: 'P',
  );
  expectEq(custom.operation, VendureCommerceOperation.custom);
  expectEq(custom.document, 'query P { ping }', 'customDocument is used');
  expectEq(custom.kind, VendureCommerceKind.query);
  expectEq(custom.effectiveKind, VendureCommerceKind.query);
  expectEq(custom.effectiveRootField, 'ping');
  expectEq(custom.effectiveOperationName, 'P');
  final customMutation = vendureCustomIntent(
    document: 'mutation M { ok }',
    rootField: 'ok',
    kind: VendureCommerceKind.mutation,
  );
  expectTrue(customMutation.isMutation);
  expectTrue(!customMutation.isReplaySafe);
  expectTrue(!customMutation.isOfflineQueueable, 'custom is not queueable');
  expectTrue(
    vendureCustomIntent(
          document: 'query W { a }',
          rootField: '',
        ).effectiveRootField ==
        null,
    'an empty root field means the whole data object',
  );
  expectEq(
    vendureIntent(
      VendureCommerceOperation.products,
      rootField: 'alias',
    ).effectiveRootField,
    'alias',
    'an explicit root field wins',
  );
  expectEq(
    vendureIntent(
      VendureCommerceOperation.custom,
      kind: VendureCommerceKind.subscription,
      customDocument: 'subscription S { s }',
    ).effectiveKind,
    VendureCommerceKind.subscription,
  );
  expectEq(
    vendureIntent(
      VendureCommerceOperation.custom,
      operationName: 'OpName',
      customDocument: 'query OpName { q }',
    ).effectiveOperationName,
    'OpName',
  );

  // --- wire round-trips ------------------------------------------------------
  final samples = <VendureCommerceIntent>[
    plain,
    keyed,
    unkeyed,
    custom,
    customMutation,
    vendureCustomIntent(document: 'query W { a }', rootField: ''),
    vendureIntent(VendureCommerceOperation.products, rootField: 'alias'),
    vendureIntent(
      VendureCommerceOperation.custom,
      kind: VendureCommerceKind.subscription,
      customDocument: 'subscription S { s }',
    ),
  ];
  for (final intent in samples) {
    final wire = intent.toWire();
    expectEq(wire['intentKind'], 'vendure_commerce_intent');
    final back = unwrapBoundaryOk(
      VendureCommerceIntent.fromWire(wire),
      'intent fromWire',
    );
    expectEq(back, intent, 'intent round-trips losslessly');
    expectEq(back.hashCode, intent.hashCode, 'hash stable');
    expectEq(back.describe(), intent.describe(), 'describe stable');
    expectEq(
      VendureCommerceIntentWireCodecs.table.typeNameOf(intent),
      'vendure_commerce_intent',
      'codec table names the intent',
    );
    expectEq(
      VendureCommerceIntentWireCodecs.table.encodeWire(intent),
      wire,
      'codec table encodes',
    );
    expectEq(
      VendureCommerceIntentWireCodecs.table.decodeWire(
        'vendure_commerce_intent',
        wire,
      ),
      intent,
      'codec table decodes',
    );
    expectEq(
      VendureCommerceIntentWireCodecs.table.decodeWire('unknown', wire),
      null,
      'unknown type name decodes null',
    );
    expectEq(
      VendureCommerceIntentWireCodecs.table.decodeWire(
        'vendure_commerce_intent',
        const <String, Object?>{'operation': 'nope'},
      ),
      null,
      'a rejected map decodes null (never a cast error)',
    );
  }
  expectEq(VendureCommerceIntentWireCodecs.table.encodeWire(42), null);
  expectEq(
    VendureCommerceIntentWireCodecs.table.typeNames.single,
    'vendure_commerce_intent',
  );
  expectTrue(VendureCommerceIntentWireCodecs.table.entryFor('nope') == null);

  // copyWith
  final copied = keyed.copyWith(idempotencyKey: 'k-2');
  expectEq(copied.idempotencyKey, 'k-2');
  expectEq(copied.operation, keyed.operation);
  expectEq(copied.variables, keyed.variables);
  expectEq(keyed.idempotencyKey, 'k-1', 'original untouched');
  expectTrue(copied != keyed);
  expectEq(keyed.copyWith(), keyed, 'copyWith with no change is equal');

  // digests are stable and drive the outbox's auto ids
  final digestA = vendureIntent(
    VendureCommerceOperation.addItem,
    variables: <String, Object?>{'a': 1},
  ).intentDigest();
  final digestB = vendureIntent(
    VendureCommerceOperation.addItem,
    variables: <String, Object?>{'a': 1},
  ).intentDigest();
  expectTrue(digestA.isNotEmpty, 'digest non-empty');
  expectEq(digestA, digestB, 'equal intents share a digest');
  expectTrue(
    vendureIntent(
          VendureCommerceOperation.addItem,
          variables: <String, Object?>{'a': 2},
        ).intentDigest() !=
        digestA,
    'different variables differ',
  );

  // --- legacy wire rehydrates through the migration decoder -----------------
  final legacy = <String, Object?>{
    'operation': 'addItem',
    'operationName': 'addItemToOrder',
    'kind': 'mutation',
    'rootField': 'addItemToOrder',
    'variables': <String, Object?>{'productVariantId': 'v1'},
    'idempotencyKey': 'k',
    'customDocument': null,
    'refresh': false,
  };
  final revived = vendureIntentFromWire(legacy);
  expectEq(revived.operation, VendureCommerceOperation.addItem);
  expectEq(revived.kind, VendureCommerceKind.mutation);
  expectEq(revived.effectiveOperationName, 'addItemToOrder');
  expectEq(revived.idempotencyKey, 'k');
  expectEq(revived.refresh, false);
  final withoutRefresh = vendureIntentFromWire(
    <String, Object?>{...legacy}..remove('refresh'),
  );
  expectEq(withoutRefresh.refresh, false, 'legacy without refresh -> false');
  expectEq(
    vendureIntentFromWire(<String, Object?>{...legacy, 'refresh': true})
        .refresh,
    true,
    'an explicit refresh is kept',
  );
  expectThrows<StateError>(
    () => vendureIntentFromWire(<String, Object?>{'operation': 'nope'}),
    'unknown operation',
  );
  expectThrows<StateError>(
    () => vendureIntentFromWire(<String, Object?>{'operation': 12345}),
    'wrong-typed operation',
  );
  expectThrows<StateError>(
    () => vendureIntentFromWire(const <String, Object?>{}),
    'missing fields',
  );
  expectThrows<StateError>(
    () => vendureIntentFromWire(<String, Object?>{
      ...legacy,
      'refresh': 'not-a-bool',
    }),
    'wrong-typed refresh',
  );
  expectThrows<StateError>(
    () => vendureIntentFromWire(<String, Object?>{
      ...legacy,
      'intentKind': 'something_else',
    }),
    'a foreign intentKind',
  );
  unwrapBoundaryErr(
    VendureCommerceIntent.fromWire(const <String, Object?>{}),
    'direct fromWire rejects an empty map',
  );

  // --- built-in query documents ---------------------------------------------
  final documents = <String, String>{
    'getCurrenciesQuery': getCurrenciesQuery,
    'getTaxRatesQuery': getTaxRatesQuery,
    'getCustomerOrderHistoryQuery': getCustomerOrderHistoryQuery,
    'getCustomerAddressesQuery': getCustomerAddressesQuery,
  };
  for (final entry in documents.entries) {
    expectTrue(entry.value.trim().isNotEmpty, '${entry.key} non-empty');
    expectTrue(rootFieldOf(entry.value) != null, '${entry.key} parses');
  }
  expectEq(rootFieldOf(getCurrenciesQuery), 'activeChannel');
  expectEq(rootFieldOf(getTaxRatesQuery), 'taxRates');
  expectEq(rootFieldOf(getCustomerOrderHistoryQuery), 'activeCustomer');
  expectEq(rootFieldOf(getCustomerAddressesQuery), 'activeCustomer');
  expectEq(VendureCommerceOperation.currencies.document, getCurrenciesQuery);
  expectEq(VendureCommerceOperation.taxRates.document, getTaxRatesQuery);
  expectEq(
    VendureCommerceOperation.customerOrderHistory.document,
    getCustomerOrderHistoryQuery,
  );
  expectEq(
    VendureCommerceOperation.customerAddresses.document,
    getCustomerAddressesQuery,
  );
  expectTrue(
    getCustomerOrderHistoryQuery.contains('fragment Order on Order'),
    'history query composes the order fragment',
  );
  expectTrue(
    getCustomerAddressesQuery.contains('fragment Address on Address'),
    'addresses query composes the address fragment',
  );

  // Execute the four as VendureCommerceOperation through the gateway.
  client.server.set('activeChannel', <String, Object?>{
    'id': 'ch',
    'defaultCurrencyCode': 'USD',
    'availableCurrencyCodes': <Object?>['USD'],
  });
  unwrapOk(
    await client.commerce.system.getCurrencies(
      vendureIntent(VendureCommerceOperation.currencies),
      ctx,
    ),
    'currencies op',
  );
  expectEq(client.port.sent.last.rootField, 'activeChannel');
  client.server.set('taxRates', <String, Object?>{
    'items': <Object?>[],
    'totalItems': 0,
  });
  unwrapOk(
    await client.commerce.system.getTaxRegions(
      vendureIntent(VendureCommerceOperation.taxRates),
      ctx,
    ),
    'taxRates op',
  );
  client.server.set('activeCustomer', <String, Object?>{
    ...VendureFixtures.customerWire(),
    'orders': VendureFixtures.connection(<Map<String, Object?>>[
      VendureFixtures.orderWire(),
    ]),
    'addresses': <Object?>[VendureFixtures.addressWire()],
  });
  final history = unwrapOk(
    await client.commerce.customer.getOrderHistory(
      vendureIntent(VendureCommerceOperation.customerOrderHistory),
      ctx,
    ),
    'history op',
  );
  expectEq(history.single.code, VendureFixtures.order().code);
  final addresses = unwrapOk(
    await client.commerce.customer.getAddresses(
      vendureIntent(VendureCommerceOperation.customerAddresses),
      ctx,
    ),
    'addresses op',
  );
  expectEq(addresses.single.id, VendureFixtures.address().id);
  client.server.set('activeCustomer', <String, Object?>{
    'id': 'c',
    'orders': 'nope',
  });
  expectEq(
    unwrapErr(
      await client.commerce.customer.getOrderHistory(
        vendureIntent(VendureCommerceOperation.customerOrderHistory),
        ctx,
      ),
      'malformed history',
    ).code,
    'vendure.boundary',
  );
  return null;
}

/// REQ-07 — use cases, cache-first reads, stream helpers.
Future<String?> req07CommerceUseCasesAndCaching() async {
  final client = FakeVendureClient();
  final ctx = ZfaContext.root(clock: client.clock);

  // --- unwrapCommerceResult / emptyAsNull / checkCommerceOperation ----------
  expectEq(unwrapCommerceResult<int>(const Ok<int, AppFailure>(3)), 3);
  expectThrows<ConflictFailure>(
    () => unwrapCommerceResult<int>(
      Err<int, AppFailure>(AppFailure.conflict(message: 'c', code: 'x')),
    ),
    'unwrap rethrows the typed failure',
  );
  expectEq(
    unwrapOk(
      emptyAsNull<int>(
        Err<int, AppFailure>(
          AppFailure.notFound(message: 'none', code: 'vendure.empty'),
        ),
      ),
      'emptyAsNull',
    ),
    null,
    'vendure.empty becomes null',
  );
  expectEq(
    unwrapOk(emptyAsNull<int>(const Ok<int, AppFailure>(5)), 'passthrough'),
    5,
  );
  expectEq(
    unwrapOk(
      emptyAsNull<int>(
        Err<int, AppFailure>(
          AppFailure.unexpected(message: 'e', code: 'vendure.empty'),
        ),
      ),
      'code match',
    ),
    null,
    'the code, not the failure type, decides emptiness',
  );
  final otherFailure = AppFailure.timeout(message: 't', code: 'other');
  expectTrue(
    identical(
      unwrapErr(emptyAsNull<int>(Err<int, AppFailure>(otherFailure)), 'other'),
      otherFailure,
    ),
    'other failures pass through untouched',
  );
  checkCommerceOperation(
    vendureIntent(VendureCommerceOperation.products),
    VendureCommerceOperation.products,
  );
  final mismatch = raisedFailure(
    () => checkCommerceOperation(
      vendureIntent(VendureCommerceOperation.products),
      VendureCommerceOperation.addItem,
    ),
    'mismatch',
  );
  expectEq(mismatch.code, 'vendure.operation_mismatch');
  expectTrue(
    mismatch.message.contains('addItem') &&
        mismatch.message.contains('products'),
    'mismatch names both operations',
  );

  // --- VendureCommerceUseCase ------------------------------------------------
  var onValueCalls = 0;
  ZfaContext? seenContext;
  final countUseCase = VendureCommerceUseCase<int>(
    gateway: client.commerce.gateway,
    operation: VendureCommerceOperation.products,
    onValue: (_, context) {
      onValueCalls++;
      seenContext = context;
    },
    decode: (payload) => decodeConnection<Map<String, Object?>>(
      commerceField(payload, 'products'),
      path: '/products',
      decodeItem: (item, _) => item,
    ).items.length,
  );
  client.server.set(
    'products',
    VendureFixtures.connection(<Map<String, Object?>>[
      VendureFixtures.productWire(seed: 1),
      VendureFixtures.productWire(seed: 2),
    ]),
  );
  expectEq(
    unwrapOk(
      await countUseCase(vendureIntent(VendureCommerceOperation.products), ctx),
      'use case',
    ),
    2,
  );
  expectEq(onValueCalls, 1, 'onValue ran once');
  expectTrue(identical(seenContext, ctx), 'onValue saw the context');
  expectEq(
    unwrapErr(
      await countUseCase(vendureIntent(VendureCommerceOperation.addItem), ctx),
      'use case mismatch',
    ).code,
    'vendure.operation_mismatch',
  );
  expectEq(onValueCalls, 1, 'onValue skipped on mismatch');
  final throwingUseCase = VendureCommerceUseCase<int>(
    gateway: client.commerce.gateway,
    operation: VendureCommerceOperation.products,
    decode: (_) => throw StateError('x'),
  );
  expectTrue(
    unwrapErr(
      await throwingUseCase(
        vendureIntent(VendureCommerceOperation.products),
        ctx,
      ),
      'throwing use case',
    ) is UnexpectedFailure,
    'a decoder throw surfaces as Err(UnexpectedFailure)',
  );
  final failingUseCase = VendureCommerceUseCase<int>(
    gateway: client.commerce.gateway,
    operation: VendureCommerceOperation.products,
    decode: (_) => throw AppFailure.conflict(message: 'c', code: 'cc'),
  );
  expectTrue(
    unwrapErr(
      await failingUseCase(
        vendureIntent(VendureCommerceOperation.products),
        ctx,
      ),
      'failing use case',
    ) is ConflictFailure,
    'a decoder AppFailure surfaces as Err with that failure',
  );

  // --- VendureCachedUseCase: cache-first, refresh, no TTL -------------------
  final productStore = ZfaStore(
    registry: ZfaTypeRegistry(defaultCommerceDescriptors),
  );
  final productRepo = VendureStoreRepository<Product>(
    store: productStore,
    descriptor: Product.descriptor,
  );
  final cachedUseCase = VendureCachedUseCase<Product>(
    gateway: client.commerce.gateway,
    operation: VendureCommerceOperation.productById,
    repository: productRepo,
    keyOf: (intent) => intent.variables['id'] ?? '',
    decode: (payload) => commerceEntity(
      Product.fromWire(commerceField(payload, 'product')),
      path: '/product',
    ),
  );
  final productWire = VendureFixtures.productWire(seed: 3);
  final productId = productWire['id'] as String;
  client.server.set('product', productWire);
  final byIdIntent = vendureIntent(
    VendureCommerceOperation.productById,
    variables: <String, Object?>{'id': productId},
  );
  final first = unwrapOk(await cachedUseCase(byIdIntent, ctx), 'cached first');
  final productCalls = client.port.count('product');
  expectEq(productCalls, 1, 'a miss fetches');
  final second = unwrapOk(
    await cachedUseCase(byIdIntent, ctx),
    'cached second',
  );
  expectEq(second, first, 'the cached entity is served');
  expectEq(client.port.count('product'), productCalls, 'a hit skips the port');
  client.advance(const Duration(days: 7));
  unwrapOk(await cachedUseCase(byIdIntent, ctx), 'cached after 7 days');
  expectEq(
    client.port.count('product'),
    productCalls,
    'no TTL: the cache survives simulated time',
  );
  unwrapOk(
    await cachedUseCase(
      vendureIntent(
        VendureCommerceOperation.productById,
        variables: <String, Object?>{'id': productId},
        refresh: true,
      ),
      ctx,
    ),
    'refresh',
  );
  expectEq(
    client.port.count('product'),
    productCalls + 1,
    'refresh=true re-fetches',
  );
  client.server.set('product', VendureFixtures.productWire(seed: 4));
  unwrapOk(
    await cachedUseCase(
      vendureIntent(
        VendureCommerceOperation.productById,
        variables: <String, Object?>{'id': 'id-4'},
      ),
      ctx,
    ),
    'other key',
  );
  expectEq(
    client.port.count('product'),
    productCalls + 2,
    'a different key misses',
  );
  expectTrue(
    unwrapOk(productRepo.cached(productId, ctx), 'repo cached') != null,
    'the fetched entity was written to the store',
  );
  client.server.set('product', null);
  expectEq(
    unwrapErr(
      await cachedUseCase(
        vendureIntent(
          VendureCommerceOperation.productById,
          variables: <String, Object?>{'id': 'missing-product'},
        ),
        ctx,
      ),
      'cached miss',
    ).code,
    'vendure.boundary',
    'a null product is a boundary failure for a raw decoder',
  );
  expectEq(
    unwrapErr(
      await client.commerce.catalog.productById(
        'missing-product',
        context: ctx,
      ),
      'catalog miss',
    ).code,
    'vendure.not_found',
    'the catalog decoder maps a null product to not_found',
  );

  // --- VendureCommerceStreamUseCase & watchAsStream -------------------------
  final customerDomain = client.commerce.customer;
  client.server.set('activeCustomer', VendureFixtures.customerWire(seed: 1));
  final watched = <Customer?>[];
  final watchSub = customerDomain
      .watchActiveCustomer(
        vendureIntent(VendureCommerceOperation.activeCustomer),
        ctx,
      )
      .listen(watched.add);
  await Future<void>.delayed(Duration.zero);
  expectEq(watched.length, 1, 'the watch emits the current store state');
  final secondCustomer = unwrapBoundaryOk(
    Customer.fromWire(VendureFixtures.customerWire(seed: 2)),
    'customer wire',
  );
  unwrapOk(customerDomain.customerStore.put(secondCustomer, ctx), 'put');
  await Future<void>.delayed(Duration.zero);
  expectEq(watched.length, 2, 'a store change emits');
  expectEq(watched.last?.id, secondCustomer.id, 'the new value is first');
  await watchSub.cancel();
  final foreignStream = customerDomain.watchActiveCustomer(
    vendureIntent(VendureCommerceOperation.currentUser),
    ctx,
  );
  AppFailure? streamFailure;
  try {
    await foreignStream.drain<void>();
  } on AppFailure catch (failure) {
    streamFailure = failure;
  }
  expectEq(
    streamFailure?.code,
    'vendure.operation_mismatch',
    'a foreign intent fails the stream',
  );
  // Pull the seeded customer through the cache-first read so the store holds
  // both entities before the page watch starts.
  expectEq(
    (unwrapOk(
      await customerDomain.activeCustomer(context: ctx),
      'fetch seeded customer',
    ))?.id,
    'id-1',
  );
  final allWatch = unwrapOk(
    customerDomain.customerStore.watchAll(ctx),
    'watchAll',
  );
  final pages = <List<Customer>>[];
  final pageSub = watchAsStream(
    allWatch,
    customerDomain.customerStore.store,
  ).listen(pages.add);
  await Future<void>.delayed(Duration.zero);
  expectEq(pages.length, 1, 'watchAsStream emits the current page');
  expectEq(pages.single.length, 2, 'two customers cached');
  unwrapOk(
    customerDomain.customerStore.put(
      unwrapBoundaryOk(
        Customer.fromWire(VendureFixtures.customerWire(seed: 3)),
        'third',
      ),
      ctx,
    ),
    'put third',
  );
  await Future<void>.delayed(Duration.zero);
  expectEq(pages.length, 2, 'watchAsStream emits on change');
  expectEq(pages.last.length, 3);
  await pageSub.cancel();
  return null;
}

/// REQ-08 — auth, session, customer and currency/tax policy facades.
Future<String?> req08AuthCustomerAndPolicyFacades() async {
  final client = FakeVendureClient();
  final ctx = ZfaContext.root(clock: client.clock);
  final auth = client.commerce.auth;
  final customerDomain = client.commerce.customer;

  // --- decodeCurrentUserUnion ------------------------------------------------
  final userWire = VendureFixtures.currentUser(seed: 1);
  final decodedUser = decodeCurrentUserUnion(
    <String, Object?>{'login': userWire},
    'login',
    'login',
  );
  expectEq(decodedUser.id, CurrentUserMockData.single(seed: 1).id);
  AppFailure currentUserFailure(Map<String, Object?> payload) => raisedFailure(
    () => decodeCurrentUserUnion(payload, 'login', 'login'),
    'currentUser',
  );
  final invalid = currentUserFailure(<String, Object?>{
    'login': VendureFixtures.invalidCredentials(),
  });
  expectTrue(invalid is UnauthenticatedFailure);
  expectEq(invalid.code, 'INVALID_CREDENTIALS_ERROR');
  final notVerified = currentUserFailure(<String, Object?>{
    'login': VendureFixtures.errorUnion(
      'NotVerifiedError',
      errorCode: 'NOT_VERIFIED_ERROR',
      extra: <String, Object?>{'identifier': 'a@b.c'},
    ),
  });
  expectTrue(notVerified is UnexpectedFailure);
  expectEq(notVerified.code, 'NOT_VERIFIED_ERROR');
  expectEq(
    currentUserFailure(const <String, Object?>{}).code,
    'vendure.boundary',
  );
  expectEq(
    currentUserFailure(<String, Object?>{'login': 42}).code,
    'vendure.boundary',
  );
  final malformedUser = currentUserFailure(<String, Object?>{
    'login': <String, Object?>{'id': 12345},
  });
  expectEq(malformedUser.code, 'vendure.boundary');
  expectTrue(
    malformedUser.message.contains('Boundary decode failed at /login'),
    'the failure names the decode path',
  );

  // --- decodeUnionSuccess ----------------------------------------------------
  expectTrue(
    decodeUnionSuccess(
      <String, Object?>{
        'registerCustomerAccount': <String, Object?>{
          '__typename': 'Success',
          'success': true,
        },
      },
      'registerCustomerAccount',
      'registerCustomerAccount',
    ),
    'success branch',
  );
  final passwordError = raisedFailure(
    () => decodeUnionSuccess(
      <String, Object?>{
        'registerCustomerAccount': VendureFixtures.errorUnion(
          'PasswordValidationError',
          errorCode: 'PASSWORD_VALIDATION_ERROR',
          extra: <String, Object?>{'validationErrorMessage': 'weak'},
        ),
      },
      'registerCustomerAccount',
      'registerCustomerAccount',
    ),
    'union success',
  );
  expectTrue(passwordError is UnexpectedFailure);
  expectEq(passwordError.code, 'PASSWORD_VALIDATION_ERROR');

  // --- VendureAuthSession ----------------------------------------------------
  final session = VendureAuthSession();
  expectTrue(!session.isAuthenticated);
  expectTrue(session.token == null);
  final rotations = <String?>[];
  final changesSub = session.changes.listen(rotations.add);
  session.rotate('t1');
  expectEq(session.token, 't1');
  expectTrue(session.isAuthenticated);
  session.rotate('t1');
  await Future<void>.delayed(Duration.zero);
  expectEq(rotations, <String?>['t1'], 'an identical rotation is skipped');
  session.rotate('t2');
  session.clear();
  await Future<void>.delayed(Duration.zero);
  expectEq(rotations, <String?>['t1', 't2', null]);
  expectTrue(!session.isAuthenticated);
  await session.dispose();
  await changesSub.cancel();

  // --- VendureAuth -----------------------------------------------------------
  client.server.set('login', userWire);
  final user = unwrapOk(
    await auth.loginNative('a@b.c', 'pw', ctx, renewToken: () async => 'rot-1'),
    'loginNative',
  );
  expectEq(user.id, CurrentUserMockData.single(seed: 1).id);
  expectEq(client.session.token, 'rot-1', 'renewToken rotated the session');
  expectEq(client.port.sent.last.rootField, 'login');
  expectEq(client.port.sent.last.kind, 'mutation');
  expectEq(client.port.sent.last.token, null, 'the pre-login token was sent');
  expectEq(client.port.sent.last.variables['username'], 'a@b.c');
  expectEq(client.port.sent.last.variables['password'], 'pw');
  expectTrue(
    unwrapOk(auth.currentUsers.cached(user.id, ctx), 'currentUsers cached') !=
        null,
    'login cached the user',
  );
  client.server.set('login', VendureFixtures.invalidCredentials());
  final loginFailure = unwrapErr(
    await auth.loginNative('a@b.c', 'bad', ctx),
    'bad login',
  );
  expectTrue(loginFailure is UnauthenticatedFailure);
  expectEq(loginFailure.code, 'INVALID_CREDENTIALS_ERROR');

  client.server.set('authenticate', VendureFixtures.currentUser(seed: 2));
  final authenticated = unwrapOk(
    await auth.authenticateNative('u', 'p', ctx),
    'authenticateNative',
  );
  expectEq(authenticated.id, CurrentUserMockData.single(seed: 2).id);
  expectEq(client.port.sent.last.rootField, 'authenticate');

  client.server.set('registerCustomerAccount', <String, Object?>{
    '__typename': 'Success',
    'success': true,
  });
  expectEq(
    unwrapOk(
      await auth.register(
        'a@b.c',
        ctx,
        firstName: 'A',
        lastName: 'B',
        password: 'pw',
      ),
      'register',
    ),
    true,
  );
  expectEq(client.port.sent.last.variables['input'], <String, Object?>{
    'emailAddress': 'a@b.c',
    'firstName': 'A',
    'lastName': 'B',
    'password': 'pw',
  });
  await auth.register('x@y.z', ctx);
  expectEq(client.port.sent.last.variables['input'], <String, Object?>{
    'emailAddress': 'x@y.z',
  }, 'optional inputs are omitted');
  client.server.set(
    'registerCustomerAccount',
    VendureFixtures.errorUnion(
      'PasswordValidationError',
      errorCode: 'PASSWORD_VALIDATION_ERROR',
      message: 'too weak',
      extra: <String, Object?>{'validationErrorMessage': 'min 8'},
    ),
  );
  final registerFailure = unwrapErr(
    await auth.register('x@y.z', ctx, password: '1'),
    'register failure',
  );
  expectEq(registerFailure.code, 'PASSWORD_VALIDATION_ERROR');
  expectEq(registerFailure.message, 'too weak');

  client.server.set('resetPassword', <String, Object?>{
    '__typename': 'CurrentUser',
    'id': 'u1',
    'identifier': 'a@b.c',
    'channels': [
      {
        'id': 'c1',
        'token': 't1',
        'code': 'default',
        'permissions': <Object?>[],
      },
    ],
  });
  expectEq(
    unwrapOk(
      await auth.resetPassword(
        vendureIntent(
          VendureCommerceOperation.resetPassword,
          variables: <String, Object?>{'token': 't', 'password': 'p'},
        ),
        ctx,
      ),
      'resetPassword CurrentUser',
    ),
    true,
  );
  client.server.set(
    'resetPassword',
    VendureFixtures.errorUnion(
      'PasswordResetTokenExpiredError',
      errorCode: 'PASSWORD_RESET_TOKEN_EXPIRED_ERROR',
    ),
  );
  expectEq(
    unwrapErr(
      await auth.resetPassword(
        vendureIntent(VendureCommerceOperation.resetPassword),
        ctx,
      ),
      'expired reset',
    ).code,
    'PASSWORD_RESET_TOKEN_EXPIRED_ERROR',
  );

  client.server.set('requestPasswordReset', <String, Object?>{
    '__typename': 'Success',
    'success': true,
  });
  expectEq(
    unwrapOk(
      await auth.requestPasswordReset(
        vendureIntent(
          VendureCommerceOperation.requestPasswordReset,
          variables: <String, Object?>{'emailAddress': 'a@b.c'},
        ),
        ctx,
      ),
      'requestPasswordReset',
    ),
    true,
  );
  client.server.set(
    'requestPasswordReset',
    VendureFixtures.errorUnion(
      'MissingPasswordError',
      errorCode: 'MISSING_PASSWORD_ERROR',
    ),
  );
  expectEq(
    unwrapErr(
      await auth.requestPasswordReset(
        vendureIntent(VendureCommerceOperation.requestPasswordReset),
        ctx,
      ),
      'missing password',
    ).code,
    'MISSING_PASSWORD_ERROR',
  );

  client.server.set(
    'verifyCustomerAccount',
    VendureFixtures.currentUser(seed: 3),
  );
  expectEq(
    unwrapOk(
      await auth.verifyCustomerAccount(
        vendureIntent(
          VendureCommerceOperation.verifyCustomerAccount,
          variables: <String, Object?>{'token': 't', 'password': 'p'},
        ),
        ctx,
      ),
      'verify',
    ).id,
    CurrentUserMockData.single(seed: 3).id,
  );
  client.server.set(
    'verifyCustomerAccount',
    VendureFixtures.errorUnion(
      'VerificationTokenInvalidError',
      errorCode: 'VERIFICATION_TOKEN_INVALID_ERROR',
    ),
  );
  expectEq(
    unwrapErr(
      await auth.verifyCustomerAccount(
        vendureIntent(VendureCommerceOperation.verifyCustomerAccount),
        ctx,
      ),
      'bad verify',
    ).code,
    'VERIFICATION_TOKEN_INVALID_ERROR',
  );

  final boolMutations =
      <
        (
          VendureCommerceUseCase<bool>,
          VendureCommerceOperation,
          Map<String, Object?>,
          String,
        )
      >[
        (
          auth.refreshCustomerVerification,
          VendureCommerceOperation.refreshCustomerVerification,
          <String, Object?>{'emailAddress': 'a@b.c'},
          'refreshCustomerVerification',
        ),
        (
          auth.updateCustomerPassword,
          VendureCommerceOperation.updateCustomerPassword,
          <String, Object?>{'currentPassword': 'a', 'newPassword': 'b'},
          'updateCustomerPassword',
        ),
        (
          auth.requestUpdateCustomerEmailAddress,
          VendureCommerceOperation.requestUpdateCustomerEmailAddress,
          <String, Object?>{'password': 'a', 'newEmailAddress': 'n@b.c'},
          'requestUpdateCustomerEmailAddress',
        ),
        (
          auth.updateCustomerEmailAddress,
          VendureCommerceOperation.updateCustomerEmailAddress,
          <String, Object?>{'token': 't'},
          'updateCustomerEmailAddress',
        ),
      ];
  for (final (useCase, operation, variables, rootField) in boolMutations) {
    client.server.set(rootField, <String, Object?>{
      '__typename': 'Success',
      'success': true,
    });
    expectEq(
      unwrapOk(
        await useCase(vendureIntent(operation, variables: variables), ctx),
        rootField,
      ),
      true,
      '$rootField success',
    );
    expectEq(client.port.sent.last.variables, variables);
  }
  client.server.set(
    'updateCustomerPassword',
    VendureFixtures.errorUnion(
      'PasswordValidationError',
      errorCode: 'PASSWORD_VALIDATION_ERROR',
    ),
  );
  expectEq(
    unwrapErr(
      await auth.updateCustomerPassword(
        vendureIntent(VendureCommerceOperation.updateCustomerPassword),
        ctx,
      ),
      'password change failure',
    ).code,
    'PASSWORD_VALIDATION_ERROR',
  );

  // WORKAROUND(bool-decode-of-object-envelope): https://github.com/arrrrny/zuraffa_vendure/issues/96 — .workarounds/bool-decode-of-object-envelope/workaround.md
  // The SDK's `mutation Logout { logout { success } }` answers an object, but
  // the facade decodes `payload['logout'] == true`, so a real success reports
  // `false` today. The seeds use the real envelope.
  client.session.rotate('tok-9');
  client.server.set('logout', <String, Object?>{'success': true});
  expectEq(
    unwrapOk(await auth.logoutAndClear(ctx), 'logout'),
    false,
    'Drift probe (#96): a real success envelope decodes as false',
  );
  expectTrue(
    client.session.token == null,
    'logoutAndClear clears the session on any Ok',
  );
  // A refused logout (no session to destroy) is still a successful exchange,
  // so the local session is cleared either way.
  client.session.rotate('tok-10');
  client.server.set('logout', <String, Object?>{'success': false});
  expectEq(unwrapOk(await auth.logoutAndClear(ctx), 'logout false'), false);
  expectTrue(client.session.token == null, 'any Ok clears the session');
  // The bare Boolean is the only shape the decoder was written to read.
  client.server.set('logout', true);
  expectEq(
    unwrapOk(
      await auth.logout(vendureIntent(VendureCommerceOperation.logout), ctx),
      'bare logout',
    ),
    true,
    'the bare-Boolean shape is the one the decoder expects',
  );
  // A pinned server credential the caller no longer holds is a typed
  // unauthenticated failure from the harness, surfaced unchanged.
  client.requireToken('pinned-token');
  client.session.clear();
  final refusedLogout = unwrapErr(
    await auth.logoutAndClear(ctx),
    'refused logout',
  );
  expectTrue(refusedLogout is UnauthenticatedFailure);
  expectEq(refusedLogout.code, 'UNAUTHORIZED');
  client.server.requiredToken = null;

  client.server.set('setCustomerForOrder', VendureFixtures.orderWire(seed: 5));
  final upgraded = unwrapOk(
    await auth.upgradeGuest(
      vendureIntent(
        VendureCommerceOperation.setCustomerForOrder,
        variables: <String, Object?>{
          'input': <String, Object?>{'emailAddress': 'a@b.c'},
        },
      ),
      ctx,
    ),
    'upgradeGuest',
  );
  expectEq(upgraded.code, 'order-5');
  client.server.set(
    'setCustomerForOrder',
    VendureFixtures.errorUnion(
      'AlreadyLoggedInError',
      errorCode: 'ALREADY_LOGGED_IN_ERROR',
    ),
  );
  expectTrue(
    unwrapErr(
      await auth.upgradeGuest(
        vendureIntent(VendureCommerceOperation.setCustomerForOrder),
        ctx,
      ),
      'upgradeGuest conflict',
    ) is ConflictFailure,
    'AlreadyLoggedInError -> ConflictFailure',
  );

  // --- VendureCustomer -------------------------------------------------------
  client.server.set('activeCustomer', VendureFixtures.customerWire(seed: 1));
  final activeCustomer = unwrapOk(
    await customerDomain.activeCustomer(context: ctx),
    'activeCustomer',
  );
  expectEq(activeCustomer?.id, 'id-1');
  final customerCalls = client.port.count('activeCustomer');
  unwrapOk(await customerDomain.activeCustomer(context: ctx), 'cached');
  expectEq(client.port.count('activeCustomer'), customerCalls, 'cached');
  client.server.set('activeCustomer', null);
  expectEq(
    unwrapOk(
      await customerDomain.activeCustomer(refresh: true, context: ctx),
      'guest',
    ),
    null,
    'an explicit null is a guest',
  );

  client.server.set('updateCustomer', VendureFixtures.customerWire(seed: 2));
  final updatedCustomer = unwrapOk(
    await customerDomain.updateProfile(<String, Object?>{
      'firstName': 'New',
    }, context: ctx),
    'updateProfile',
  );
  expectEq(updatedCustomer.id, 'id-2');
  expectEq(client.port.sent.last.variables['input'], <String, Object?>{
    'firstName': 'New',
  });
  expectTrue(
    customerDomain.customerStore.cached('id-2', ctx).valueOrNull != null,
    'the update was written to the store',
  );
  client.server.set(
    'updateCustomer',
    VendureFixtures.errorUnion(
      'EmailAddressConflictError',
      errorCode: 'EMAIL_ADDRESS_CONFLICT_ERROR',
    ),
  );
  expectTrue(
    unwrapErr(
      await customerDomain.updateProfile(
        const <String, Object?>{},
        context: ctx,
      ),
      'conflict',
    ) is ConflictFailure,
  );

  client.server.set(
    'createCustomerAddress',
    VendureFixtures.addressWire(seed: 1),
  );
  final createdAddress = unwrapOk(
    await customerDomain.createAddress(
      vendureIntent(
        VendureCommerceOperation.createAddress,
        variables: <String, Object?>{
          'input': CreateAddressInput.fromTrusted(
            countryCode: 'US',
            streetLine1: '1 St',
            city: 'NY',
          ).toWire(),
        },
      ),
      ctx,
    ),
    'createAddress',
  );
  expectEq(createdAddress.id, 'address-1');
  expectEq(
    (client.port.sent.last.variables['input']
        as Map<String, Object?>)['countryCode'],
    'US',
  );
  client.server.set(
    'updateCustomerAddress',
    VendureFixtures.addressWire(seed: 2),
  );
  final updatedAddress = unwrapOk(
    await customerDomain.updateAddress(
      vendureIntent(
        VendureCommerceOperation.updateAddress,
        variables: <String, Object?>{
          'input': UpdateAddressInput.fromTrusted(
            id: 'address-2',
            streetLine1: '2 St',
          ).toWire(),
        },
      ),
      ctx,
    ),
    'updateAddress',
  );
  expectEq(updatedAddress.id, 'address-2');
  // WORKAROUND(bool-decode-of-object-envelope): https://github.com/arrrrny/zuraffa_vendure/issues/96 — .workarounds/bool-decode-of-object-envelope/workaround.md
  // `deleteCustomerAddress { ... on Success { success } }` answers an object;
  // the facade compares it to `true`, so a real success reports `false` today.
  client.server.set('deleteCustomerAddress', <String, Object?>{
    'success': true,
  });
  expectEq(
    unwrapOk(
      await customerDomain.deleteAddress(
        vendureIntent(
          VendureCommerceOperation.deleteAddress,
          variables: <String, Object?>{'id': 'address-2'},
        ),
        ctx,
      ),
      'deleteAddress',
    ),
    false,
    'Drift probe (#96): a real success envelope decodes as false',
  );
  client.server.set('deleteCustomerAddress', <String, Object?>{
    'success': false,
  });
  expectEq(
    unwrapOk(
      await customerDomain.deleteAddress(
        vendureIntent(VendureCommerceOperation.deleteAddress),
        ctx,
      ),
      'deleteAddress false',
    ),
    false,
  );
  client.server.set('deleteCustomerAddress', true);
  expectEq(
    unwrapOk(
      await customerDomain.deleteAddress(
        vendureIntent(VendureCommerceOperation.deleteAddress),
        ctx,
      ),
      'bare delete',
    ),
    true,
    'the bare-Boolean shape is the one the decoder expects',
  );

  client.server.set('me', VendureFixtures.currentUser(seed: 4));
  expectEq(
    unwrapOk(await customerDomain.currentUser(context: ctx), 'currentUser')?.id,
    'id-4',
  );
  final meCalls = client.port.count('me');
  unwrapOk(await customerDomain.currentUser(context: ctx), 'me cached');
  expectEq(client.port.count('me'), meCalls, 'me is served from the store');

  // --- currency policy & tax regions across markets ------------------------
  client.server.set('activeChannel', <String, Object?>{
    'id': 'ch-eu',
    'defaultCurrencyCode': 'EUR',
    'availableCurrencyCodes': <Object?>['EUR', 'GBP'],
  });
  final euPolicy = unwrapOk(
    await client.commerce.system.getCurrencies(
      vendureIntent(VendureCommerceOperation.currencies),
      ctx,
    ),
    'EUR policy',
  );
  final (:defaultCurrencyCode, :availableCurrencyCodes) = euPolicy;
  expectEq(defaultCurrencyCode, 'EUR');
  expectEq(availableCurrencyCodes, <String>['EUR', 'GBP']);
  client.server.set('taxRates', <String, Object?>{
    'items': <Object?>[
      <String, Object?>{
        'id': 't',
        'name': 'Off',
        'enabled': false,
        'value': 0.0,
      },
    ],
    'totalItems': 1,
  });
  final disabledRegion = unwrapOk(
    await client.commerce.system.getTaxRegions(
      vendureIntent(VendureCommerceOperation.taxRates),
      ctx,
    ),
    'disabled region',
  ).single;
  expectTrue(!disabledRegion.enabled);
  expectEq(disabledRegion.value, 0.0);
  expectEq(disabledRegion.zoneName, null);
  return 'WORKAROUND arrrrny/zuraffa_vendure#96';
}

/// REQ-09 — catalog, order outcomes, outbox and the store repository.
Future<String?> req09CatalogOrdersOutboxAndRepository() async {
  final client = FakeVendureClient();
  final ctx = ZfaContext.root(clock: client.clock);
  final catalog = client.commerce.catalog;
  final order = client.commerce.order;

  // --- VendureCatalog --------------------------------------------------------
  client.server.set(
    'products',
    VendureFixtures.connection(<Map<String, Object?>>[
      VendureFixtures.productWire(seed: 1),
      VendureFixtures.productWire(seed: 2),
    ], totalItems: 2),
  );
  final page = unwrapOk(
    await catalog.products(take: 2, skip: 1, context: ctx),
    'catalog.products',
  );
  expectEq(page.items.length, 2);
  expectEq(page.totalItems, 2);
  expectEq(client.port.sent.last.variables['options'], <String, Object?>{
    'take': 2,
    'skip': 1,
  }, 'pruneNulls drops the unset filter/sort');
  await catalog.products(
    filter: <String, Object?>{
      'name': <String, Object?>{'contains': 'a'},
    },
    context: ctx,
  );
  expectEq(
    (client.port.sent.last.variables['options']
        as Map<String, Object?>)['filter'],
    <String, Object?>{
      'name': <String, Object?>{'contains': 'a'},
    },
  );

  final productWire = VendureFixtures.productWire(seed: 3);
  final productId = productWire['id'] as String;
  client.server.set('product', productWire);
  final byId = unwrapOk(
    await catalog.productById(productId, context: ctx),
    'byId',
  );
  expectEq(byId.id, productId);
  final productCalls = client.port.count('product');
  unwrapOk(await catalog.productById(productId, context: ctx), 'byId cached');
  expectEq(client.port.count('product'), productCalls, 'byId is cache-first');
  // WORKAROUND(catalog-product-by-id-refresh): https://github.com/arrrrny/zuraffa_vendure/issues/95 — .workarounds/catalog-product-by-id-refresh/workaround.md
  // `productById(id, refresh: true)` drops the flag, so the real refresh path
  // is driven through the public use case with the flag on the intent.
  unwrapOk(
    await catalog.getProductById(
      vendureIntent(
        VendureCommerceOperation.productById,
        variables: <String, Object?>{'id': productId},
        refresh: true,
      ),
      ctx,
    ),
    'byId refresh',
  );
  expectEq(
    client.port.count('product'),
    productCalls + 1,
    'refresh on the intent re-fetches',
  );
  final beforeDropped = client.port.count('product');
  unwrapOk(
    await catalog.productById(productId, refresh: true, context: ctx),
    'convenience refresh',
  );
  expectEq(
    client.port.count('product'),
    beforeDropped,
    'Drift probe (#95): productById(refresh: true) does not re-fetch',
  );

  client.server.set('product', VendureFixtures.productWire(seed: 4));
  final bySlug = unwrapOk(
    await catalog.productBySlug('slug-4', context: ctx),
    'bySlug',
  );
  expectEq(client.port.sent.last.variables['slug'], 'slug-4');
  expectTrue(
    unwrapOk(catalog.productStore.cached(bySlug.id, ctx), 'slug cached') !=
        null,
    'a slug read is written to the store',
  );
  client.server.set('product', null);
  final noProduct = unwrapErr(
    await catalog.productBySlug('none', context: ctx),
    'missing product',
  );
  expectTrue(noProduct is NotFoundFailure);
  expectEq(noProduct.code, 'vendure.not_found');

  client.server.set(
    'collections',
    VendureFixtures.connection(<Map<String, Object?>>[
      VendureFixtures.collectionWire(seed: 1),
    ]),
  );
  final collections = unwrapOk(
    await catalog.getCollections(
      vendureIntent(VendureCommerceOperation.collections),
      ctx,
    ),
    'collections',
  );
  expectEq(collections.items.single.id, 'id-1');
  client.server.set(
    'facets',
    VendureFixtures.connection(<Map<String, Object?>>[
      FacetMockData.single().toWire(),
    ]),
  );
  expectEq(
    unwrapOk(
      await catalog.getFacets(
        vendureIntent(VendureCommerceOperation.facets),
        ctx,
      ),
      'facets',
    ).items.single.id,
    FacetMockData.single().id,
  );
  final facetWire = FacetMockData.single(seed: 2).toWire();
  client.server.set('facet', facetWire);
  final facet = unwrapOk(
    await catalog.getFacet(
      vendureIntent(
        VendureCommerceOperation.facet,
        variables: <String, Object?>{'id': facetWire['id']},
      ),
      ctx,
    ),
    'facet',
  );
  expectEq(facet.id, facetWire['id']);
  expectEq(
    facet.code,
    FacetMockData.single(seed: 2).code,
    'getFacet decodes the full entity',
  );

  final searchWire = SearchCatalogDataMockData.single(seed: 0).toWire();
  client.server.set('search', searchWire['search']);
  final search = unwrapOk(
    await catalog.search(<String, Object?>{'term': 'shoe'}, context: ctx),
    'search',
  );
  expectEq(client.port.sent.last.variables['input'], <String, Object?>{
    'term': 'shoe',
  });
  expectEq(
    search.items.length,
    ((searchWire['search'] as Map<String, Object?>)['items'] as List<Object?>)
        .length,
    'search items mapped',
  );
  client.server.set('search', 'garbage');
  final searchFailure = unwrapErr(
    await catalog.search(const <String, Object?>{}, context: ctx),
    'bad search',
  );
  expectEq(searchFailure.code, 'vendure.boundary');

  // --- VendureOrder: reads ---------------------------------------------------
  client.server.set('activeOrder', VendureFixtures.orderWire());
  final active = unwrapOk(await order.activeOrder(context: ctx), 'activeOrder');
  expectEq(active?.code, VendureFixtures.order().code);
  client.server.set('activeOrder', null);
  expectEq(
    unwrapOk(
      await order.activeOrder(refresh: true, context: ctx),
      'empty cart',
    ),
    null,
    'an explicit null is an empty cart',
  );
  client.server.set('nextOrderStates', <Object?>[
    'ArrangingPayment',
    'Cancelled',
  ]);
  expectEq(
    unwrapOk(
      await order.getNextOrderStates(
        vendureIntent(VendureCommerceOperation.nextOrderStates),
        ctx,
      ),
      'nextOrderStates',
    ),
    <String>['ArrangingPayment', 'Cancelled'],
  );
  client.server.set('eligibleShippingMethods', <Object?>[
    ShippingMethodQuoteMockData.single().toWire(),
  ]);
  expectEq(
    unwrapOk(
      await order.getShippingMethods(
        vendureIntent(VendureCommerceOperation.eligibleShippingMethods),
        ctx,
      ),
      'shipping',
    ).single.id,
    ShippingMethodQuoteMockData.single().id,
  );
  client.server.set('eligiblePaymentMethods', <Object?>[
    PaymentMethodQuoteMockData.single().toWire(),
  ]);
  expectEq(
    unwrapOk(
      await order.getPaymentMethods(
        vendureIntent(VendureCommerceOperation.eligiblePaymentMethods),
        ctx,
      ),
      'payment',
    ).single.id,
    PaymentMethodQuoteMockData.single().id,
  );
  client.server.set('orderByCode', VendureFixtures.orderWire(seed: 7));
  expectEq(
    unwrapOk(
      await order.getOrderByCode(
        vendureIntent(
          VendureCommerceOperation.orderByCode,
          variables: <String, Object?>{'code': 'order-7'},
        ),
        ctx,
      ),
      'orderByCode',
    ).code,
    'order-7',
  );
  expectEq(client.port.sent.last.variables['code'], 'order-7');

  // --- VendureOrderOutcome: applied / rejected / queued ---------------------
  client.server.set('addItemToOrder', VendureFixtures.orderWire(seed: 1));
  final applied = await order.addVariant(
    'v-1',
    2,
    context: ctx,
    idempotencyKey: 'k-1',
  );
  switch (applied) {
    case VendureApplied<Order>(:final value):
      expectEq(value.code, 'order-1');
    case VendureQueued<Order>() || VendureRejected<Order>():
      throw StateError('expected VendureApplied');
  }
  expectEq(client.port.sent.last.kind, 'mutation');
  expectEq(client.port.sent.last.variables['productVariantId'], 'v-1');
  expectEq(client.port.sent.last.variables['quantity'], 2);
  expectTrue(
    unwrapOk(order.orderStore.cached('order-1', ctx), 'order cached') != null,
    'an applied mutation writes the order into the store',
  );

  client.server.set(
    'addItemToOrder',
    VendureFixtures.errorUnion(
      'InsufficientStockError',
      errorCode: 'INSUFFICIENT_STOCK_ERROR',
      extra: <String, Object?>{'quantityAvailable': 0},
    ),
  );
  final rejected = await order.addVariant('v-1', 5, context: ctx);
  switch (rejected) {
    case VendureRejected<Order>(:final failure):
      expectEq(failure.code, 'INSUFFICIENT_STOCK_ERROR');
      expectTrue(failure is UnexpectedFailure);
    case VendureApplied<Order>() || VendureQueued<Order>():
      throw StateError('expected VendureRejected');
  }
  client.server.set(
    'applyCouponCode',
    VendureFixtures.errorUnion(
      'OrderModificationError',
      errorCode: 'ORDER_MODIFICATION_ERROR',
    ),
  );
  final conflictRejected = await order.applyCouponCode('X', context: ctx);
  switch (conflictRejected) {
    case VendureRejected<Order>(:final failure):
      expectTrue(failure is ConflictFailure);
    case VendureApplied<Order>() || VendureQueued<Order>():
      throw StateError('expected VendureRejected');
  }

  client.goOffline();
  final queued = await order.addVariant(
    'v-2',
    1,
    context: ctx,
    idempotencyKey: 'cart-edit-1',
  );
  switch (queued) {
    case VendureQueued<Order>(:final requestId):
      expectEq(requestId, 'cart-edit-1');
    case VendureApplied<Order>() || VendureRejected<Order>():
      throw StateError('expected VendureQueued');
  }
  expectEq(await client.outbox.pendingCount, 1);
  final autoQueued = await order.applyCouponCode('SAVE10', context: ctx);
  switch (autoQueued) {
    case VendureQueued<Order>(:final requestId):
      expectTrue(requestId.startsWith('auto-'), 'auto id: $requestId');
    case VendureApplied<Order>() || VendureRejected<Order>():
      throw StateError('expected VendureQueued');
  }
  final notQueued = await order.selectShippingMethod(
    'sm-1',
    context: ctx,
    queueWhenOffline: false,
  );
  switch (notQueued) {
    case VendureRejected<Order>(:final failure):
      expectTrue(failure is NetworkFailure);
    case VendureApplied<Order>() || VendureQueued<Order>():
      throw StateError('expected VendureRejected');
  }
  expectEq(await client.outbox.pendingCount, 2, 'only queueable edits queued');

  // Three consecutive transport failures opened the gateway's circuit breaker,
  // so the first post-reconnect drain fails fast and stamps a retry backoff on
  // the queued entries. Both the breaker and the backoff run on the virtual
  // clock, so advancing past the window lets the replay through.
  client.goOnline();
  final fastFailed = unwrapErr(
    await order.drainOutbox(context: ctx),
    'drain while breaker open',
  );
  expectEq(fastFailed.code, 'circuit_open', 'an open breaker fails fast');
  expectEq(
    await client.outbox.pendingCount,
    2,
    'a fast-failed drain keeps every entry queued',
  );
  client.advance(const Duration(seconds: 31));
  client.server.set('addItemToOrder', VendureFixtures.orderWire());
  client.server.set('applyCouponCode', VendureFixtures.orderWire());
  expectEq(
    unwrapOk(await order.drainOutbox(context: ctx), 'drainOutbox'),
    2,
    'both queued edits pushed after the breaker reset',
  );
  expectEq(await client.outbox.pendingCount, 0);
  expectEq(
    unwrapOk(await order.drainOutbox(context: ctx), 'drain again'),
    0,
    'a second drain is a no-op (idempotent flush)',
  );
  final drainedCalls = client.port.sent.where(
    (call) =>
        call.rootField == 'addItemToOrder' ||
        call.rootField == 'applyCouponCode',
  );
  expectTrue(
    drainedCalls.every(
      (call) =>
          call.variables.isNotEmpty || call.rootField == 'applyCouponCode',
    ),
    'drained mutations carry their variables',
  );

  final bareOrder = VendureOrder(
    gateway: client.commerce.gateway,
    orderStore: order.orderStore,
  );
  expectEq(
    unwrapOk(await bareOrder.drainOutbox(context: ctx), 'bare drain'),
    0,
    'no outbox -> nothing to drain',
  );
  client.goOffline();
  final bareRejected = await bareOrder.addVariant('v', 1, context: ctx);
  client.goOnline();
  switch (bareRejected) {
    case VendureRejected<Order>(:final failure):
      expectTrue(failure is NetworkFailure);
    case VendureApplied<Order>() || VendureQueued<Order>():
      throw StateError('expected VendureRejected without an outbox');
  }

  String describeOutcome<T>(VendureOrderOutcome<T> outcome) =>
      switch (outcome) {
        VendureApplied<T>(:final value) => 'applied:$value',
        VendureQueued<T>(:final requestId) => 'queued:$requestId',
        VendureRejected<T>(:final failure) => 'rejected:${failure.code}',
      };
  expectTrue(describeOutcome(applied).startsWith('applied:'));
  expectEq(describeOutcome(queued), 'queued:cart-edit-1');
  expectEq(describeOutcome(rejected), 'rejected:INSUFFICIENT_STOCK_ERROR');

  // --- QueuedOrderMutation: Zorphy round-trips ------------------------------
  final mutation = QueuedOrderMutation.fromTrusted(
    id: 'q-1',
    operation: 'addItem',
    variables: <String, Object?>{'productVariantId': 'v1', 'quantity': 2},
    idempotencyKey: 'q-1',
    queuedAtMillis: 1700000000000,
  );
  final mutationWire = mutation.toWire();
  expectEq(mutationWire['id'], 'q-1');
  expectEq(mutationWire['operation'], 'addItem');
  expectEq(mutationWire['idempotencyKey'], 'q-1');
  final mutationBack = unwrapBoundaryOk(
    QueuedOrderMutation.fromWire(mutationWire),
    'mutation fromWire',
  );
  expectEq(mutationBack, mutation, 'mutation round-trips');
  expectEq(mutationBack.hashCode, mutation.hashCode);
  final renamed = mutation.copyWith(idempotencyKey: null);
  expectTrue(renamed.idempotencyKey == null);
  expectEq(renamed.id, 'q-1', 'other fields carried');
  expectEq(mutation.idempotencyKey, 'q-1', 'original untouched');
  expectTrue(renamed != mutation);
  expectEq(mutation.copyWith(), mutation);
  final patch = QueuedOrderMutationPatch(
    id: const PatchValue.set('q-2'),
    operation: const PatchValue.set('removeOrderLine'),
  );
  final patched = patch.apply(mutation);
  expectEq(patched.id, 'q-2');
  expectEq(patched.operation, 'removeOrderLine');
  expectEq(patched.variables, mutation.variables, 'unset fields carried');
  final patchWire = patch.toWire();
  expectEq(patchWire['id'], 'q-2');
  expectTrue(!patchWire.containsKey('variables'), 'unset fields omitted');
  final patchBack = QueuedOrderMutationPatch.fromWire(patchWire).getOrThrow();
  expectEq(patchBack.apply(mutation), patched, 'patch round-trips');
  unwrapBoundaryErr(
    QueuedOrderMutation.fromWire(const <String, Object?>{'id': 123}),
    'invalid mutation',
  );

  // --- VendureOrderOutbox & buildVendureOrderOutbox -------------------------
  final clock = ZfaVirtualClock(0);
  final outboxCtx = ZfaContext.root(clock: clock);
  final storage = InMemoryOutboxStorage();
  final queue = VendureOrderOutbox(
    outbox: buildVendureOrderOutbox(
      storage: storage,
      nowMillis: () => clock.nowMillis,
    ),
  );
  final queueIntent = vendureIntent(
    VendureCommerceOperation.addItem,
    variables: <String, Object?>{'productVariantId': 'v1', 'quantity': 1},
    idempotencyKey: 'q-1',
  );
  expectEq(await queue.enqueue(queueIntent, context: outboxCtx), 'q-1');
  expectEq(await queue.pendingCount, 1);
  expectEq(await queue.pendingKeys, <String>['q-1']);
  expectTrue(!(await queue.isEmpty));
  final autoIntent = vendureIntent(
    VendureCommerceOperation.removeOrderLine,
    variables: <String, Object?>{'orderLineId': 'l1'},
  );
  final autoId = await queue.enqueue(autoIntent, context: outboxCtx);
  expectTrue(autoId.startsWith('auto-'));
  expectEq(await queue.pendingCount, 2);
  var enqueueEvents = 0;
  queue.onEnqueued(() => enqueueEvents++);
  await queue.enqueue(
    vendureIntent(
      VendureCommerceOperation.applyCoupon,
      variables: <String, Object?>{'couponCode': 'X'},
    ),
    context: outboxCtx,
  );
  expectEq(enqueueEvents, 1, 'onEnqueued fired');
  final pushed = <VendureCommerceIntent>[];
  expectEq(
    unwrapOk(
      await queue.drain(
        context: outboxCtx,
        push: (intent) async {
          pushed.add(intent);
          return const Ok<VendureDrainPush, AppFailure>(
            VendureDrainPush.pushed,
          );
        },
      ),
      'drain',
    ),
    3,
  );
  expectEq(pushed.map((intent) => intent.operation.name).toSet(), <String>{
    'addItem',
    'removeOrderLine',
    'applyCoupon',
  });
  expectTrue(
    pushed.every((intent) => intent.idempotencyKey != null),
    'every drained intent is deduplicable',
  );
  expectEq(await queue.pendingCount, 0);
  expectTrue(await queue.isEmpty);
  expectEq(
    unwrapOk(
      await queue.drain(
        context: outboxCtx,
        push: (_) async =>
            const Ok<VendureDrainPush, AppFailure>(VendureDrainPush.pushed),
      ),
      'drain again',
    ),
    0,
    'an empty queue drains nothing',
  );

  final retryClock = ZfaVirtualClock(0);
  final retryCtx = ZfaContext.root(clock: retryClock);
  final retryQueue = VendureOrderOutbox(
    outbox: buildVendureOrderOutbox(nowMillis: () => retryClock.nowMillis),
  );
  await retryQueue.enqueue(queueIntent, context: retryCtx);
  var attempts = 0;
  final failedDrain = unwrapErr(
    await retryQueue.drain(
      context: retryCtx,
      retryBackoff: const Duration(seconds: 30),
      push: (_) async {
        attempts++;
        return Err<VendureDrainPush, AppFailure>(
          AppFailure.network(message: 'down', code: 'net'),
        );
      },
    ),
    'failed drain',
  );
  expectEq(failedDrain.code, 'net');
  expectEq(attempts, 1);
  expectEq(await retryQueue.pendingCount, 1, 'a failed push keeps the entry');
  retryClock.advance(const Duration(seconds: 10));
  expectEq(
    unwrapOk(
      await retryQueue.drain(
        context: retryCtx,
        retryBackoff: const Duration(seconds: 30),
        push: (_) async =>
            const Ok<VendureDrainPush, AppFailure>(VendureDrainPush.pushed),
      ),
      'early',
    ),
    0,
    'not due before the backoff',
  );
  retryClock.advance(const Duration(seconds: 30));
  expectEq(
    unwrapOk(
      await retryQueue.drain(
        context: retryCtx,
        retryBackoff: const Duration(seconds: 30),
        push: (_) async =>
            const Ok<VendureDrainPush, AppFailure>(VendureDrainPush.pushed),
      ),
      'late',
    ),
    1,
    'retried after the backoff',
  );
  expectEq(await retryQueue.pendingCount, 0);

  final badQueue = VendureOrderOutbox(
    outbox: buildVendureOrderOutbox(nowMillis: () => retryClock.nowMillis),
  );
  await badQueue.outbox.enqueue(
    'bad-1',
    QueuedOrderMutationPatch(operation: const PatchValue.set('bogusOperation')),
    requestId: 'bad-1',
    context: retryCtx,
  );
  final unknownOperation = unwrapErr(
    await badQueue.drain(
      context: retryCtx,
      push: (_) async =>
          const Ok<VendureDrainPush, AppFailure>(VendureDrainPush.pushed),
    ),
    'unknown operation',
  );
  expectEq(unknownOperation.code, 'vendure.outbox.unknown_operation');
  expectEq(await badQueue.pendingCount, 1, 'the bad entry is kept');

  // --- VendureStoreRepository ------------------------------------------------
  final store = ZfaStore(registry: ZfaTypeRegistry(defaultCommerceDescriptors));
  final repo = VendureStoreRepository<Product>(
    store: store,
    descriptor: Product.descriptor,
  );
  expectTrue(identical(repo.store, store));
  expectTrue(identical(repo.descriptor, Product.descriptor));
  final p1 = VendureFixtures.product(seed: 1);
  final p2 = VendureFixtures.product(seed: 2);
  unwrapOk(repo.put(p1, ctx), 'put');
  expectEq(unwrapOk(repo.cached(p1.id, ctx), 'cached')?.id, p1.id);
  expectEq(unwrapOk(repo.cachedAll(ctx), 'cachedAll').length, 1);
  unwrapOk(repo.putAll(<Product>[p2, p1], ctx), 'putAll');
  expectEq(unwrapOk(repo.cachedAll(ctx), 'cachedAll 2').length, 2);
  expectEq(unwrapOk(repo.evict(p1.id, ctx), 'evict'), true);
  expectEq(unwrapOk(repo.evict(p1.id, ctx), 'evict again'), false);
  expectEq(unwrapOk(repo.cachedAll(ctx), 'after evict').length, 1);
  final watchValues = <Product?>[];
  final watchSub = unwrapOk(
    repo.watch(p2.id, ctx),
    'watch',
  ).listen(watchValues.add);
  await Future<void>.delayed(Duration.zero);
  expectEq(watchValues.length, 1);
  expectEq(watchValues.single?.id, p2.id);
  unwrapOk(repo.put(p2.copyWith(name: 'Renamed'), ctx), 'put renamed');
  await Future<void>.delayed(Duration.zero);
  expectEq(watchValues.length, 2, 'a store change emits');
  expectEq(watchValues.last?.name, 'Renamed');
  await watchSub.cancel();
  final all = unwrapOk(repo.watchAll(ctx), 'watchAll');
  expectEq(all.value.length, 1);
  all.dispose();

  var fetches = 0;
  Future<Result<Product, AppFailure>> fetch(Product product) async {
    fetches++;
    return Ok<Product, AppFailure>(product);
  }

  final p3 = VendureFixtures.product(seed: 3);
  expectEq(
    unwrapOk(await repo.readThrough(p3.id, () => fetch(p3), ctx), 'miss').id,
    p3.id,
  );
  expectEq(fetches, 1);
  await repo.readThrough(p3.id, () => fetch(p3), ctx);
  expectEq(fetches, 1, 'a hit skips the fetch');
  await repo.refreshThrough(p3.id, () => fetch(p3), ctx);
  expectEq(fetches, 2, 'refresh forces the fetch');
  await repo.readThrough('not-the-principal-key', () => fetch(p3), ctx);
  await repo.readThrough('not-the-principal-key', () => fetch(p3), ctx);
  expectEq(
    fetches,
    4,
    'the store indexes by principal key, so another key misses',
  );

  final listRepo = VendureStoreRepository<Collection>(
    store: ZfaStore(registry: ZfaTypeRegistry(defaultCommerceDescriptors)),
    descriptor: Collection.descriptor,
  );
  var listFetches = 0;
  Future<Result<List<Collection>, AppFailure>> listFetch() async {
    listFetches++;
    return Ok<List<Collection>, AppFailure>(<Collection>[
      CollectionMockData.single(seed: 1),
    ]);
  }

  expectEq(
    unwrapOk(
      await listRepo.readAllThrough(listFetch, ctx),
      'readAll miss',
    ).length,
    1,
  );
  await listRepo.readAllThrough(listFetch, ctx);
  expectEq(listFetches, 1, 'a non-empty cache hits');
  await listRepo.refreshAllThrough(listFetch, ctx);
  expectEq(listFetches, 2);
  final failedList = await listRepo.refreshAllThrough(
    () async => Err<List<Collection>, AppFailure>(
      AppFailure.notFound(message: 'x', code: 'nf'),
    ),
    ctx,
  );
  expectEq(unwrapErr(failedList, 'failed list').code, 'nf');
  expectEq(
    unwrapOk(
      await listRepo.readAllThrough(listFetch, ctx),
      'cache intact',
    ).length,
    1,
    'a failed refresh leaves the cached page intact',
  );

  final singletonRepo = VendureStoreRepository<Channel>(
    store: ZfaStore(registry: ZfaTypeRegistry(defaultCommerceDescriptors)),
    descriptor: Channel.descriptor,
  );
  final channel = ChannelMockData.single();
  await singletonRepo.readThroughSingleton(
    'active-channel',
    () async => Ok<Channel, AppFailure>(channel),
    ctx,
  );
  unwrapOk(
    await singletonRepo.readThroughSingleton(
      'active-channel',
      () async => throw StateError('must not fetch on a hit'),
      ctx,
    ),
    'singleton hit',
  );
  unwrapOk(singletonRepo.put(ChannelMockData.single(seed: 1), ctx), 'put');
  expectEq(
    unwrapOk(singletonRepo.cached('active-channel', ctx), 'slot')?.id,
    ChannelMockData.single(seed: 1).id,
    'a put retargets the singleton slot',
  );
  unwrapOk(singletonRepo.evict('active-channel', ctx), 'evict slot');
  expectEq(
    unwrapOk(singletonRepo.cached('active-channel', ctx), 'slot evicted'),
    null,
  );
  return 'WORKAROUND arrrrny/zuraffa_vendure#95';
}

final class _EmptySubscriptionPort implements GraphqlPort {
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
  }) => Stream<Result<GraphqlResponseEnvelope<TData>, AppFailure>>.empty();
}
