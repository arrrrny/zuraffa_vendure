import 'package:http/http.dart' as http;
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

import '../domain/entities/exports.dart';
import 'commerce/vendure_auth_session.dart';
import 'vendure_channel_interceptor.dart';
import 'vendure_client.dart';
import 'vendure_config.dart';
import 'data/providers/vendure_memory_credential_provider.dart';
import 'vendure_session_interceptor.dart';

/// The Vendure composition unit of the durable substrate.
///
/// It is a DESCRIPTOR, not a service locator: it exposes no `get<T>()` and
/// keys nothing by [Type]. It owns one instance-scoped [VendureClient] and
/// runs it through the three-phase [ZfaModule] lifecycle:
///
/// 1. [registerDescriptors] registers every generated Vendure entity
///    descriptor, so a recovered record's type is known before hydration.
/// 2. [configure] is the pre-storage phase (nothing is contributed today).
/// 3. [start] builds the client and restores the persisted session;
///    [stop] tears both down, idempotently and safely after a partial start.
///
/// There is no static instance: a second `VendureModule` is a second isolated
/// channel/client.
final class VendureModule extends ZfaModule {
  factory VendureModule({
    required VendureConfig config,
    http.Client? httpClient,
    SecureCredentialService? credentialStore,
    VendureSessionExpiredCallback? onSessionExpired,
    VendureAuthSession? authSession,
    GraphqlPort Function(
      String connectionKey,
      Future<Map<String, Object?>> Function() connectionParamsProvider,
    )?
    subscriptionPortFactory,
  }) => VendureModule._(
    config,
    httpClient,
    credentialStore,
    onSessionExpired,
    authSession,
    subscriptionPortFactory,
  );

  VendureModule._(
    this.config,
    this._injectedHttpClient,
    this._credentialStore,
    this._onSessionExpired,
    VendureAuthSession? authSession,
    this._subscriptionPortFactory,
  ) : authSession = authSession ?? VendureAuthSession();

  /// The channel configuration the owned client is built from.
  final VendureConfig config;

  final http.Client? _injectedHttpClient;
  final SecureCredentialService? _credentialStore;

  /// The session-expiry observer handed to the owned interceptor.
  final VendureSessionExpiredCallback? _onSessionExpired;

  /// The app-level session the owned client's interceptor bridges to the wire.
  final VendureAuthSession authSession;

  http.Client? _activeHttpClient;
  bool _ownsHttpClient = false;
  VendureClient? _client;

  /// An injected per-connection subscription port factory; when null, [start]
  /// builds the default WS transport pool from [config.wsEndpoint].
  final GraphqlPort Function(
    String connectionKey,
    Future<Map<String, Object?>> Function() connectionParamsProvider,
  )?
  _subscriptionPortFactory;

  /// The client this module owns; only readable once [start] ran.
  VendureClient get client {
    final client = _client;
    if (client == null) {
      throw StateError('VendureModule has not started: call start() first.');
    }
    return client;
  }

  /// Stable module id.
  @override
  String get id => 'vendure';

  @override
  Set<String> get dependsOn => const <String>{};

  @override
  void registerDescriptors(ZfaTypeRegistry registry) {
    for (final descriptor in vendureEntityDescriptors) {
      registry.register(descriptor);
    }
  }

  @override
  Future<Result<void, AppFailure>> start(ZfaContext context) async {
    if (_client != null) {
      return const Ok<void, AppFailure>(null);
    }
    final httpClient = _injectedHttpClient ?? http.Client();
    _ownsHttpClient = _injectedHttpClient == null;
    _activeHttpClient = httpClient;

    final session = VendureSessionInterceptor(
      credentialStore: _credentialStore ?? VendureMemoryCredentialProvider(),
      owner: this,
      storageKey: config.sessionStorageKey,
      onSessionExpired: _onSessionExpired,
      authSession: authSession,
    );

    final wsEndpoint = config.wsEndpoint;
    _client = VendureClient(
      config: config,
      httpClient: httpClient,
      channelInterceptor: VendureChannelInterceptor(config: config),
      sessionInterceptor: session,
      subscriptionPortFactory:
          _subscriptionPortFactory ??
          (wsEndpoint == null
              ? null
              : (
                  String connectionKey,
                  Future<Map<String, Object?>> Function()
                  connectionParamsProvider,
                ) {
                  // Factory mode: one isolated WsGraphqlTransport per connection
                  // key, each with its own connectionParamsProvider (the client
                  // supplies one that re-reads the live bearer token per key) and
                  // its own immutable context. The client closes these on stop().
                  final transport = WsGraphqlTransport(
                    endpoint: Uri.parse(wsEndpoint),
                    connectionParamsProvider: connectionParamsProvider,
                  );
                  final graphqlModule = GraphqlModule(transport: transport);
                  return PooledSubscriptionPort(
                    graphqlModule.port,
                    graphqlModule.stop,
                  );
                }),
    );
    final restored = await session.restore();
    if (restored.errorOrNull != null) {
      // A failed start must leave nothing running: otherwise the next
      // start() short-circuits to Ok with no restored session and the
      // pooled transports stay open until stop().
      final client = _client;
      _client = null;
      try {
        await client?.dispose();
      } catch (e) {
        // Teardown is not a decision: a throwing pooled close must not escape
        // start() instead of returning the restore failure (issue #133).
      }
      // start() failed: release the active client unconditionally so the failed
      // start never leaks it (issue #133).
      await _releaseActiveTransport();
    }
    return restored;
  }

  @override
  Future<void> stop() async {
    final client = _client;
    _client = null;
    try {
      await client?.dispose();
      await _releaseTransport();
    } catch (e) {
      // Teardown is not a decision (issue #133): a throwing pooled close must
      // not escape stop() and must not leak the active transport. Release the
      // active client unconditionally and swallow the close error.
      await _releaseActiveTransport();
    }
  }

  Future<void> _releaseTransport() async {
    if (_ownsHttpClient) {
      _activeHttpClient?.close();
    }
    _activeHttpClient = null;
    _ownsHttpClient = false;
  }

  /// Releases whatever http client is active, owned or injected. Used on teardown
  /// after a dispose failure or a failed start, where the module is done with the
  /// client regardless of who created it (issue #133).
  Future<void> _releaseActiveTransport() async {
    _activeHttpClient?.close();
    _activeHttpClient = null;
    _ownsHttpClient = false;
  }
}

/// Every generated Vendure entity descriptor, in name order.
///
/// `UpdateAddressInput` is deliberately absent: zuraffa_codegen emits it as a
/// `@ZorphyValue`, and zorphy emits `ZorphyEntityDescriptor`s for
/// `@ZorphyEntity` nodes only, so it has no `descriptor` to register
/// (arrrrny/zorphy#1167). All 60 single-key descriptors the generator emits
/// are registered. `test/v8/vendure_module_test.dart` pins the exact
/// registered names, so another silent drop fails the suite.
const List<ZorphyEntityDescriptor<ZorphyEntityBase<Object?>>>
vendureEntityDescriptors = <ZorphyEntityDescriptor<ZorphyEntityBase<Object?>>>[
  Address.descriptor,
  Asset.descriptor,
  AuthenticationMethod.descriptor,
  Channel.descriptor,
  ChannelConfig.descriptor,
  ChannelSeller.descriptor,
  Collection.descriptor,
  CollectionBreadcrumb.descriptor,
  CollectionTranslation.descriptor,
  Country.descriptor,
  CurrentUser.descriptor,
  CurrentUserChannel.descriptor,
  Customer.descriptor,
  CustomerGroup.descriptor,
  Facet.descriptor,
  FacetTranslation.descriptor,
  FacetValue.descriptor,
  FacetValueTranslation.descriptor,
  Fulfillment.descriptor,
  HistoryEntry.descriptor,
  Node.descriptor,
  Order.descriptor,
  OrderLine.descriptor,
  Parser.descriptor,
  Payment.descriptor,
  PaymentMethod.descriptor,
  PaymentMethodQuote.descriptor,
  PaymentMethodTranslation.descriptor,
  Product.descriptor,
  ProductOption.descriptor,
  ProductOptionGroup.descriptor,
  ProductOptionGroupTranslation.descriptor,
  ProductOptionTranslation.descriptor,
  ProductTranslation.descriptor,
  ProductUrlTemplate.descriptor,
  ProductVariant.descriptor,
  ProductVariantTranslation.descriptor,
  Promotion.descriptor,
  PromotionTranslation.descriptor,
  Province.descriptor,
  Refund.descriptor,
  Region.descriptor,
  RegionTranslation.descriptor,
  Role.descriptor,
  SearchResultAsset.descriptor,
  Seller.descriptor,
  SellerTranslation.descriptor,
  ShippingLine.descriptor,
  ShippingMethod.descriptor,
  ShippingMethodQuote.descriptor,
  ShippingMethodTranslation.descriptor,
  Surcharge.descriptor,
  Tag.descriptor,
  TaxCategory.descriptor,
  TaxRate.descriptor,
  UrlEndpoint.descriptor,
  UrlEndpointVersion.descriptor,
  UrlTemplate.descriptor,
  User.descriptor,
  Zone.descriptor,
];
