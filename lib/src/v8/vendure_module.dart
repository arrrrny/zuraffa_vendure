import 'package:http/http.dart' as http;
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

import '../domain/entities/exports.dart';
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
  }) => VendureModule._(config, httpClient, credentialStore, onSessionExpired);

  VendureModule._(
    this.config,
    this._injectedHttpClient,
    this._credentialStore,
    this._onSessionExpired,
  );

  /// The channel configuration the owned client is built from.
  final VendureConfig config;

  final http.Client? _injectedHttpClient;
  final SecureCredentialService? _credentialStore;

  /// The session-expiry observer handed to the owned interceptor.
  final VendureSessionExpiredCallback? _onSessionExpired;

  http.Client? _activeHttpClient;
  bool _ownsHttpClient = false;
  VendureClient? _client;
  GraphqlModule? _subscriptionModule;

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
    );

    GraphqlPort? subscriptionPort;
    final wsEndpoint = config.wsEndpoint;
    if (wsEndpoint != null) {
      final graphqlModule = GraphqlModule(
        transport: WsGraphqlTransport(
          endpoint: Uri.parse(wsEndpoint),
          connectionParamsProvider: _connectionParams,
        ),
      );
      final started = await graphqlModule.start(context);
      final failure = started.errorOrNull;
      if (failure != null) {
        await _releaseTransport();
        return Err<void, AppFailure>(failure);
      }
      _subscriptionModule = graphqlModule;
      subscriptionPort = graphqlModule.port;
    }

    _client = VendureClient(
      config: config,
      httpClient: httpClient,
      channelInterceptor: VendureChannelInterceptor(config: config),
      sessionInterceptor: session,
      subscriptionPort: subscriptionPort,
    );
    final restored = await session.restore();
    if (restored.errorOrNull != null) {
      // A failed start must leave nothing running: otherwise the next
      // start() short-circuits to Ok with no restored session and the
      // transport stays open until stop().
      _client = null;
      final subscriptionModule = _subscriptionModule;
      _subscriptionModule = null;
      await subscriptionModule?.stop();
      await _releaseTransport();
    }
    return restored;
  }

  @override
  Future<void> stop() async {
    final subscriptionModule = _subscriptionModule;
    _subscriptionModule = null;
    await subscriptionModule?.stop();
    _client = null;
    await _releaseTransport();
  }

  Future<void> _releaseTransport() async {
    if (_ownsHttpClient) {
      _activeHttpClient?.close();
    }
    _activeHttpClient = null;
    _ownsHttpClient = false;
  }

  /// Resolves the WebSocket `connection_init` payload per (re)connect from the
  /// owned client: the latest subscription's channel/market headers plus the
  /// current session token.
  Future<Map<String, Object?>> _connectionParams() async {
    final client = _client;
    if (client == null) {
      return const <String, Object?>{};
    }
    return client.subscriptionConnectionParams();
  }
}

/// Every generated Vendure entity descriptor, in name order.
///
/// `UpdateAddressInput` is deliberately absent: zuraffa_codegen emits it as a
/// `@ZorphyValue`, and zorphy emits `ZorphyEntityDescriptor`s for
/// `@ZorphyEntity` nodes only, so it has no `descriptor` to register
/// (arrrrny/zorphy#1167). `test/v8/vendure_module_test.dart` pins the exact
/// registered names, so another silent drop fails the suite.
const List<ZorphyEntityDescriptor<ZorphyEntityBase<Object?>>>
vendureEntityDescriptors = <ZorphyEntityDescriptor<ZorphyEntityBase<Object?>>>[
  Address.descriptor,
  Asset.descriptor,
  AuthenticationMethod.descriptor,
  Channel.descriptor,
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
  Order.descriptor,
  OrderLine.descriptor,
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
  ShippingLine.descriptor,
  ShippingMethod.descriptor,
  ShippingMethodQuote.descriptor,
  ShippingMethodTranslation.descriptor,
  Surcharge.descriptor,
  Tag.descriptor,
  TaxCategory.descriptor,
  TaxRate.descriptor,
  User.descriptor,
  Zone.descriptor,
];
