import 'package:zuraffa_core/runtime.dart';

import '../../domain/entities/types/address.dart';
import '../../domain/entities/types/current_user.dart';
import '../../domain/entities/types/customer.dart';
import '../../domain/entities/types/order.dart';
import 'vendure_commerce_decode.dart';
import 'vendure_commerce_gateway.dart';
import 'vendure_commerce_intent.dart';
import 'vendure_commerce_operation.dart';
import 'vendure_commerce_usecase.dart';
import 'vendure_customer_mapping.dart';
import 'vendure_order_detail_mapping.dart';
import 'vendure_store_repository.dart';

/// The customer domain: the signed-in customer, addresses and order history.
///
/// `activeCustomer` and `me` are store-backed (a cached entity answers
/// without a request) and [watchActiveCustomer] is the reactive view over the
/// same [ZfaStore]: it emits the cached customer, then one value per store
/// change. A `WsGraphqlTransport`-driven push is the transport's job; this
/// stream is transport-agnostic and works over the HTTP port too.
final class VendureCustomer {
  /// Wires the customer use cases over [gateway].
  VendureCustomer({
    required VendureCommerceGateway gateway,
    required this.customerStore,
    required this.currentUserStore,
  }) : getActiveCustomer = VendureCachedUseCase<Customer>(
         gateway: gateway,
         operation: VendureCommerceOperation.activeCustomer,
         repository: customerStore,
         keyOf: (_) => activeCustomerKey,
         singleton: true,
         decode: (payload) => _decodeNullable<Customer>(
           payload,
           'activeCustomer',
           (wire) => customerFromWire(wire, path: '/activeCustomer'),
         ),
       ),
       getCurrentUser = VendureCachedUseCase<CurrentUser>(
         gateway: gateway,
         operation: VendureCommerceOperation.currentUser,
         repository: currentUserStore,
         keyOf: (_) => currentUserKey,
         singleton: true,
         decode: (payload) => _decodeNullable<CurrentUser>(
           payload,
           'me',
           (wire) => commerceEntity(CurrentUser.fromWire(wire), path: '/me'),
         ),
       ),
       updateCustomer = VendureCommerceUseCase<Customer>(
         gateway: gateway,
         operation: VendureCommerceOperation.updateCustomer,
         onValue: (customer, ctx) => customerStore.put(customer, ctx),
         decode: (payload) => customerFromWire(
           commerceField(payload, 'updateCustomer'),
           path: '/updateCustomer',
         ),
       ),
       createAddress = VendureCommerceUseCase<Address>(
         gateway: gateway,
         operation: VendureCommerceOperation.createAddress,
         decode: (payload) => addressFromWire(
           commerceField(payload, 'createCustomerAddress'),
           path: '/createCustomerAddress',
         ),
       ),
       updateAddress = VendureCommerceUseCase<Address>(
         gateway: gateway,
         operation: VendureCommerceOperation.updateAddress,
         decode: (payload) => addressFromWire(
           commerceField(payload, 'updateCustomerAddress'),
           path: '/updateCustomerAddress',
         ),
       ),
       deleteAddress = VendureCommerceUseCase<bool>(
         gateway: gateway,
         operation: VendureCommerceOperation.deleteAddress,
         decode: (payload) => commerceUnion(
           commerceField(payload, 'deleteCustomerAddress'),
           operation: 'deleteAddress',
           decode: (success) => success['success'] == true,
         ),
       ),
       getOrderHistory = VendureCommerceUseCase<List<Order>>(
         gateway: gateway,
         operation: VendureCommerceOperation.customerOrderHistory,
         decode: (payload) {
           final customer = commerceField(payload, 'activeCustomer');
           final orders = commerceObject(
             customer['orders'],
             path: '/activeCustomer/orders',
           );
           final items = commerceList(
             orders['items'],
             path: '/activeCustomer/orders/items',
           );
           return <Order>[
             for (var index = 0; index < items.length; index++)
               orderDetailFromWire(
                 commerceObject(
                   items[index],
                   path: '/activeCustomer/orders/items[$index]',
                 ),
                 path: '/activeCustomer/orders/items[$index]',
               ),
           ];
         },
       ),
       getAddresses = VendureCommerceUseCase<List<Address>>(
         gateway: gateway,
         operation: VendureCommerceOperation.customerAddresses,
         decode: (payload) {
           final customer = commerceField(payload, 'activeCustomer');
           final addresses = commerceList(
             customer['addresses'],
             path: '/activeCustomer/addresses',
           );
           return <Address>[
             for (var index = 0; index < addresses.length; index++)
               addressFromWire(
                 commerceObject(
                   addresses[index],
                   path: '/activeCustomer/addresses[$index]',
                 ),
                 path: '/activeCustomer/addresses[$index]',
               ),
           ];
         },
       ),
       watchActiveCustomer = VendureCommerceStreamUseCase<Customer?>(
         operation: VendureCommerceOperation.activeCustomer,
         source: (_, ctx) => watchAsStream(
           unwrapCommerceResult(customerStore.watchAll(ctx)),
           customerStore.store,
         ).map((customers) => customers.isEmpty ? null : customers.first),
       );

  /// The stable store key the active customer is cached under.
  static const String activeCustomerKey = 'active-customer';

  /// The stable store key the current user is cached under.
  static const String currentUserKey = 'current-user';

  /// The store-backed customer cache.
  final VendureStoreRepository<Customer> customerStore;

  /// The store-backed current-user cache.
  final VendureStoreRepository<CurrentUser> currentUserStore;

  /// The signed-in customer, read through the store.
  final VendureCachedUseCase<Customer> getActiveCustomer;

  /// The signed-in user, read through the store.
  final VendureCachedUseCase<CurrentUser> getCurrentUser;

  /// Updates the customer's profile.
  final VendureCommerceUseCase<Customer> updateCustomer;

  /// Creates an address.
  final VendureCommerceUseCase<Address> createAddress;

  /// Updates an address.
  final VendureCommerceUseCase<Address> updateAddress;

  /// Deletes an address.
  final VendureCommerceUseCase<bool> deleteAddress;

  /// The customer's past orders.
  final VendureCommerceUseCase<List<Order>> getOrderHistory;

  /// The customer's saved addresses.
  final VendureCommerceUseCase<List<Address>> getAddresses;

  /// A reactive stream of the active customer, emitted on every store change.
  final VendureCommerceStreamUseCase<Customer?> watchActiveCustomer;

  /// Fetches the active customer (cache-first).
  Future<Result<Customer?, AppFailure>> activeCustomer({
    bool refresh = false,
    ZfaContext? context,
  }) async => emptyAsNull(
    await getActiveCustomer(
      vendureIntent(VendureCommerceOperation.activeCustomer, refresh: refresh),
      context ?? ZfaContext.root(),
    ),
  );

  /// Fetches the current user (cache-first).
  Future<Result<CurrentUser?, AppFailure>> currentUser({
    bool refresh = false,
    ZfaContext? context,
  }) async => emptyAsNull(
    await getCurrentUser(
      vendureIntent(VendureCommerceOperation.currentUser, refresh: refresh),
      context ?? ZfaContext.root(),
    ),
  );

  /// Updates the profile fields in [input].
  Future<Result<Customer, AppFailure>> updateProfile(
    Map<String, Object?> input, {
    ZfaContext? context,
  }) => updateCustomer(
    vendureIntent(
      VendureCommerceOperation.updateCustomer,
      variables: <String, Object?>{'input': input},
    ),
    context ?? ZfaContext.root(),
  );
}

/// Decodes the object under [field], or raises an `empty` failure when the
/// server answered an explicit `null` (an anonymous session has no active
/// customer, an empty cart has no active order).
///
/// An absent envelope key is a boundary violation, not an empty answer: the
/// two are different server facts and callers act on them differently.
///
/// [decode] receives the field's JSON object and returns the plain entity; a
/// document-shape mapper raises its own typed boundary [AppFailure] naming the
/// JSON pointer, and the union cases wrap their entity through [commerceEntity].
T _decodeNullable<T>(
  VendureCommercePayload payload,
  String field,
  T Function(Map<String, Object?> wire) decode,
) {
  if (!payload.containsKey(field)) {
    throw AppFailure.unexpected(
      message: 'The response carries no $field envelope key',
      code: 'vendure.boundary',
    );
  }
  final raw = payload[field];
  if (raw == null) {
    throw AppFailure.notFound(
      message: 'The server answered no $field',
      code: 'vendure.empty',
    );
  }
  return decode(commerceObject(raw, path: '/$field'));
}
