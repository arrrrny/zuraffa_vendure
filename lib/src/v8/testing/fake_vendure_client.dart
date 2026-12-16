import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/testing.dart';

import '../commerce/vendure_commerce.dart';
import '../seller_key.dart';
import '../vendure_transport.dart';
import '../vendure_v8_datasource.dart' show VendureClock;
import 'fake_graphql_port.dart';
import 'in_memory_vendure_server.dart';

/// A fully wired, zero-network commerce client for tests.
///
/// One [FakeVendureClient] is one app: a scriptable [FakeGraphqlPort] in
/// front of an [InMemoryVendureServer], a [ZfaVirtualClock] driving both the
/// kernel and the v8 dispatch clock, a [ZfaStore] for the repositories, an
/// offline queue and an idempotency store. Nothing here opens a socket or
/// reads the wall clock, so a checkout or retry test is deterministic.
final class FakeVendureClient {
  FakeVendureClient._({
    required this.clock,
    required this.server,
    required this.port,
    required this.session,
    required this.outbox,
    required this.outboxStorage,
    required this.commerce,
  });

  /// Builds the client.
  factory FakeVendureClient({
    SellerKey sellerKey = const SellerKey(
      channelId: 'ch-test',
      sellerId: 'test-seller',
    ),
    String currency = 'USD',
    ZfaVirtualClock? clock,
    ZfaStore? store,
    InMemoryOutboxStorage? outboxStorage,
    bool withIdempotency = true,
    bool withFlightRecorder = true,
  }) {
    final resolvedClock = clock ?? ZfaVirtualClock(0);
    final server = InMemoryVendureServer();
    final port = FakeGraphqlPort(handler: server.handle);
    final session = VendureAuthSession();
    final resolvedStore =
        store ??
        ZfaStore(registry: ZfaTypeRegistry(defaultCommerceDescriptors));
    final resolvedOutboxStorage = outboxStorage ?? InMemoryOutboxStorage();
    final outbox = VendureOrderOutbox(
      outbox: buildVendureOrderOutbox(
        storage: resolvedOutboxStorage,
        nowMillis: () => resolvedClock.nowMillis,
      ),
    );
    final commerce = VendureCommerce.create(
      transport: port,
      sellerKey: sellerKey,
      currency: currency,
      clock: VendureClock.fixed(resolvedClock.now),
      kernelClock: resolvedClock,
      store: resolvedStore,
      session: session,
      outbox: outbox,
      idempotency: withIdempotency
          ? ZfaIdempotencyStore(
              storage: InMemoryIdempotencyStorage(),
              ownerId: 'fake-vendure-client',
            )
          : null,
      flightRecorder: withFlightRecorder
          ? ZfaFlightRecorder(
              clock: resolvedClock,
              maxEntries: 128,
              maxBytes: 64 * 1024,
            )
          : null,
    );
    return FakeVendureClient._(
      clock: resolvedClock,
      server: server,
      port: port,
      session: session,
      outbox: outbox,
      outboxStorage: resolvedOutboxStorage,
      commerce: commerce,
    );
  }

  /// The deterministic clock both layers read.
  final ZfaVirtualClock clock;

  /// The in-memory shop.
  final InMemoryVendureServer server;

  /// The scriptable transport.
  final FakeGraphqlPort port;

  /// The rotating credential.
  final VendureAuthSession session;

  /// The offline write-behind queue.
  final VendureOrderOutbox outbox;

  /// The durable storage behind [outbox], readable by a test.
  final InMemoryOutboxStorage outboxStorage;

  /// The six domains wired together.
  final VendureCommerce commerce;

  /// Makes every send fail with a retryable transport error.
  void goOffline() {
    port.offlineError = const VendureTransportException(
      'Network is unreachable',
      isRetryable: true,
    );
  }

  /// Restores the network.
  void goOnline() {
    port.offlineError = null;
  }

  /// Advances simulated time.
  void advance(Duration by) => clock.advance(by);

  /// Requires [token] from now on and rotates the session onto it.
  void requireToken(String token) {
    server.requiredToken = token;
    session.rotate(token);
  }

  /// Rotates the session to [next] and makes the server accept only it.
  void rotateToken(String next) {
    session.rotate(next);
    server.requiredToken = next;
  }

  /// Makes the server reject the current credential (an expired token).
  void expireToken() {
    server.requiredToken = 'expired-${server.requiredToken ?? 'token'}';
  }
}
