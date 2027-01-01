import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart' show GraphqlPort;

import '../../domain/entities/types/channel.dart';
import '../../domain/entities/types/collection.dart';
import '../../domain/entities/types/current_user.dart';
import '../../domain/entities/types/customer.dart';
import '../../domain/entities/types/facet.dart';
import '../../domain/entities/types/order.dart';
import '../../domain/entities/types/product.dart';
import 'vendure_auth.dart';
import 'vendure_auth_session.dart';
import 'vendure_admin_registry.dart';
import 'vendure_catalog.dart';
import 'vendure_commerce_gateway.dart';
import 'vendure_commerce_intent.dart';
import 'vendure_customer.dart';
import 'vendure_custom_operations.dart';
import 'vendure_order.dart';
import 'vendure_order_outbox.dart';
import 'vendure_store_repository.dart';
import 'vendure_system.dart';

export 'queued_order_mutation.dart';
export 'vendure_admin_registry.dart';
export 'vendure_auth.dart';
export 'vendure_auth_session.dart';
export 'vendure_catalog.dart';
export 'vendure_commerce_decode.dart';
export 'vendure_commerce_gateway.dart';
export 'vendure_commerce_intent.dart';
export 'vendure_commerce_operation.dart';
export 'vendure_commerce_usecase.dart';
export 'vendure_customer.dart';
export 'vendure_custom_operations.dart';
export 'vendure_order.dart';
export 'vendure_order_outbox.dart';
export 'vendure_store_repository.dart';
export 'vendure_system.dart';

/// The commerce domains wired over one gateway, one [ZfaStore] and one
/// rotating credential.
///
/// [create] is the composition root: it registers the entity descriptors the
/// store-backed repositories need, builds the gateway (circuit breaker on by
/// default, optional flight recorder and idempotency store) and hands every
/// domain the same collaborators.
final class VendureCommerce {
  VendureCommerce._({
    required this.gateway,
    required this.store,
    required this.session,
    required this.auth,
    required this.catalog,
    required this.order,
    required this.customer,
    required this.system,
    required this.registry,
    required this.custom,
  });

  /// Builds the commerce layer over [port].
  ///
  /// [adminPort] is the port the Admin API registry dispatches over. Vendure
  /// serves admin operations (`channels`, `getAllUrlEndpoints`, …) only on
  /// `/admin-api` with an admin credential, while [port] is normally the
  /// shop-api client; pass a second port for the admin endpoint when the app
  /// needs both. Omitted, the registry shares [port] and its calls only work
  /// when that endpoint is admin-capable.
  ///
  /// Pass [store] only when it was built over a registry carrying the
  /// descriptors of [defaultCommerceDescriptors]; otherwise the composition
  /// root mints the store itself.
  factory VendureCommerce.create({
    required GraphqlPort port,
    GraphqlPort? adminPort,
    ZfaClock kernelClock = const ZfaSystemClock(),
    ZfaStore? store,
    VendureAuthSession? session,
    VendureOrderOutbox? outbox,
    ZfaFlightRecorder? flightRecorder,
    ZfaIdempotencyStore? idempotency,
    List<ZfaMiddleware<VendureCommerceIntent, VendureCommercePayload>>
        middlewares =
        const [],
  }) {
    final resolvedStore =
        store ??
        ZfaStore(registry: ZfaTypeRegistry(defaultCommerceDescriptors));
    for (final descriptor in defaultCommerceDescriptors) {
      if (!resolvedStore.registry.contains(descriptor.typeName)) {
        throw ArgumentError.value(
          store,
          'store',
          'The store registry has no descriptor for "${descriptor.typeName}"; '
              'build it over defaultCommerceDescriptors.',
        );
      }
    }
    final resolvedSession = session ?? VendureAuthSession();
    final gateway = VendureCommerceGateway(
      port: port,
      kernelClock: kernelClock,
      middlewares: middlewares,
      flightRecorder: flightRecorder,
      idempotency: idempotency,
    );
    final adminGateway = adminPort == null
        ? gateway
        : VendureCommerceGateway(
            port: adminPort,
            kernelClock: kernelClock,
            middlewares: middlewares,
            flightRecorder: flightRecorder,
            idempotency: idempotency,
          );
    final products = VendureStoreRepository<Product>(
      store: resolvedStore,
      descriptor: Product.descriptor,
    );
    final collections = VendureStoreRepository<Collection>(
      store: resolvedStore,
      descriptor: Collection.descriptor,
    );
    final facets = VendureStoreRepository<Facet>(
      store: resolvedStore,
      descriptor: Facet.descriptor,
    );
    final orders = VendureStoreRepository<Order>(
      store: resolvedStore,
      descriptor: Order.descriptor,
    );
    final customers = VendureStoreRepository<Customer>(
      store: resolvedStore,
      descriptor: Customer.descriptor,
    );
    final currentUsers = VendureStoreRepository<CurrentUser>(
      store: resolvedStore,
      descriptor: CurrentUser.descriptor,
    );
    final channels = VendureStoreRepository<Channel>(
      store: resolvedStore,
      descriptor: Channel.descriptor,
    );
    return VendureCommerce._(
      gateway: gateway,
      store: resolvedStore,
      session: resolvedSession,
      auth: VendureAuth(
        gateway: gateway,
        currentUsers: currentUsers,
        customerStore: customers,
        orderStore: orders,
        session: resolvedSession,
      ),
      catalog: VendureCatalog(
        gateway: gateway,
        productStore: products,
        collectionStore: collections,
        facetStore: facets,
      ),
      order: VendureOrder(gateway: gateway, orderStore: orders, outbox: outbox),
      customer: VendureCustomer(
        gateway: gateway,
        customerStore: customers,
        currentUserStore: currentUsers,
      ),
      system: VendureSystem(gateway: gateway, channelStore: channels),
      registry: VendureAdminRegistry(gateway: adminGateway),
      custom: VendureCustomOperations(gateway: gateway),
    );
  }

  /// The one network path every domain shares.
  final VendureCommerceGateway gateway;

  /// The normalized entity store every repository shares.
  final ZfaStore store;

  /// The rotating credential every request carries.
  final VendureAuthSession session;

  /// Authentication, registration and account flows.
  final VendureAuth auth;

  /// Products, collections, facets and search.
  final VendureCatalog catalog;

  /// Cart, checkout, payment and the offline queue.
  final VendureOrder order;

  /// The signed-in customer, addresses and history.
  final VendureCustomer customer;

  /// Channel, countries, currencies and tax regions.
  final VendureSystem system;

  /// Channels and URL endpoints through the Admin API.
  final VendureAdminRegistry registry;

  /// The typed escape hatch for consumer-authored documents.
  final VendureCustomOperations custom;
}

/// Every entity descriptor the built-in commerce repositories cache.
const List<ZorphyEntityDescriptor> defaultCommerceDescriptors =
    <ZorphyEntityDescriptor>[
      Product.descriptor,
      Collection.descriptor,
      Facet.descriptor,
      Order.descriptor,
      Customer.descriptor,
      CurrentUser.descriptor,
      Channel.descriptor,
    ];
