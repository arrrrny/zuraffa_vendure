// Regression tests for arrrrny/zuraffa_vendure#149:
// `VendureCommerceGateway._firstEvent` must honour the caller's context
// cancellation instead of awaiting a silent subscription forever, and must not
// subscribe at all when the context is already cancelled. The
// `vendure.subscription_empty` branch (a source that closes with no event) is
// unchanged: same code, same message.
import 'dart:async';

import 'package:test/test.dart';
import 'package:vendure/vendure.dart' hide GraphqlOperation;
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart'
    show GraphqlOperation, GraphqlPort, GraphqlResponseEnvelope;

typedef _Envelope =
    Result<GraphqlResponseEnvelope<Map<String, Object?>>, AppFailure>;

/// A subscription-only port: `subscribe` hands back a controller the test
/// drives (emit / error / close) and counts subscriptions. `execute` is never
/// reached on the subscription path.
final class _ScriptedPort implements GraphqlPort {
  _ScriptedPort({this.source});

  /// Fixed source (e.g. `Stream.empty()`); when null, [controller] is the
  /// stream the test drives.
  final Stream<_Envelope>? source;

  final _controller = StreamController<_Envelope>();

  int subscribeCount = 0;

  /// Whether the gateway subscribed to [controller] (i.e. no fixed source was
  /// supplied). Closed on teardown only then: closing an idle controller that
  /// nothing subscribed leaks a pending close and hangs the test.
  bool _controllerInUse = false;

  StreamController<_Envelope> get controller => _controller;

  @override
  Stream<Result<GraphqlResponseEnvelope<TData>, AppFailure>>
  subscribe<TVariables, TData>(
    GraphqlOperation<TVariables, TData> operation, {
    TVariables? variables,
    required ZfaContext context,
  }) {
    subscribeCount++;
    if (source == null) _controllerInUse = true;
    // The commerce gateway always subscribes with the commerce payload type,
    // so the concrete controller stream is the generic one it asks for.
    return (source ?? _controller.stream)
        as Stream<Result<GraphqlResponseEnvelope<TData>, AppFailure>>;
  }

  @override
  Future<Result<GraphqlResponseEnvelope<TData>, AppFailure>>
  execute<TVariables, TData>(
    GraphqlOperation<TVariables, TData> operation, {
    TVariables? variables,
    required ZfaContext context,
  }) async => throw UnimplementedError('subscribe-only port under test');

  Future<void> close() =>
      _controllerInUse ? _controller.close() : Future<void>.value();
}

GraphqlResponseEnvelope<Map<String, Object?>> _envelope(
  Map<String, Object?> data,
) => GraphqlResponseEnvelope<Map<String, Object?>>(data: data);

_Envelope _ok(Map<String, Object?> data) =>
    Ok<GraphqlResponseEnvelope<Map<String, Object?>>, AppFailure>(
      _envelope(data),
    );

/// A subscription-kind custom intent — the path the hang lives on
/// (`VendureCommerceKind.subscription` through the custom-operations escape).
VendureCommerceIntent _subscriptionIntent() => vendureCustomIntent(
  document: 'subscription OnEvent { id }',
  rootField: 'onEvent',
  kind: VendureCommerceKind.subscription,
);

Future<Result<Map<String, Object?>, AppFailure>> _dispatch(
  VendureCommerceGateway gateway,
  _ScriptedPort port,
  ZfaContext context,
) => gateway.dispatch<Map<String, Object?>>(
  _subscriptionIntent(),
  context,
  decode: (payload) => payload,
);

void main() {
  test(
    'a subscription that closes empty is vendure.subscription_empty',
    () async {
      final port = _ScriptedPort(source: Stream<_Envelope>.empty());
      final gateway = VendureCommerceGateway(port: port);
      addTearDown(port.close);

      final result = await _dispatch(gateway, port, ZfaContext.root());

      expect(result, isA<Err<Map<String, Object?>, AppFailure>>());
      final failure = result.errorOrNull!;
      expect(failure.code, 'vendure.subscription_empty');
    },
  );

  test('the first event wins and the subscription is cancelled', () async {
    final port = _ScriptedPort();
    final gateway = VendureCommerceGateway(port: port);
    addTearDown(port.close);

    final future = _dispatch(gateway, port, ZfaContext.root());
    port.controller.add(_ok({'first': 1}));
    await pumpEventQueue(); // first event delivered; the port cancels
    port.controller.add(_ok({'second': 2})); // must not override the first

    final result = await future;

    expect(result, isA<Ok<Map<String, Object?>, AppFailure>>());
    expect(result.valueOrNull, {'first': 1});
    expect(
      port.controller.hasListener,
      isFalse,
      reason: 'the subscription is cancelled as soon as the first event lands',
    );
  });

  test('a silent subscription source does not hang dispatch past the context '
      'deadline', () async {
    final port = _ScriptedPort();
    final gateway = VendureCommerceGateway(port: port);
    addTearDown(port.close);
    final clock = ZfaVirtualClock(0);
    final cancellation = CancellationToken();
    final context = ZfaContext.root(
      clock: clock,
      cancellation: cancellation,
      deadline: clock.now.add(const Duration(milliseconds: 50)),
    );

    final future = _dispatch(gateway, port, context);
    // The caller's deadline fires 50 virtual ms in: abort the cancellation.
    clock.createTimer(const Duration(milliseconds: 50), cancellation.cancel);
    clock.advance(const Duration(milliseconds: 50));

    final result = await future;

    expect(result, isA<Err<Map<String, Object?>, AppFailure>>());
    final failure = result.errorOrNull!;
    expect(failure, isA<CancelledFailure>());
  }, timeout: Timeout(const Duration(seconds: 5)));

  test('a pre-cancelled context never subscribes', () async {
    final port = _ScriptedPort();
    final gateway = VendureCommerceGateway(port: port);
    addTearDown(port.close);
    final cancellation = CancellationToken()..cancel();

    final result = await _dispatch(
      gateway,
      port,
      ZfaContext.root(cancellation: cancellation),
    );

    expect(port.subscribeCount, 0);
    expect(result, isA<Err<Map<String, Object?>, AppFailure>>());
    expect(result.errorOrNull, isA<CancelledFailure>());
  });

  test('a raw stream error is normalized to a typed Err', () async {
    final port = _ScriptedPort();
    final gateway = VendureCommerceGateway(port: port);
    addTearDown(port.close);

    final future = _dispatch(gateway, port, ZfaContext.root());
    port.controller.addError(StateError('x'));

    final result = await future;

    expect(result, isA<Err<Map<String, Object?>, AppFailure>>());
    final failure = result.errorOrNull!;
    expect(failure, isA<UnexpectedFailure>());
    expect(failure.message, contains('x'));
  });
}
