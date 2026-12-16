import '../../fragments/order_fragment.dart';
import '../../fragments/shared_fragment.dart';
import '../../mutations/add_item_to_order_mutation.dart';
import '../../mutations/add_payment_to_order_mutation.dart';
import '../../mutations/adjust_order_line_mutation.dart';
import '../../mutations/apply_coupon_code_mutation.dart';
import '../../mutations/authenticate_mutation.dart';
import '../../mutations/create_customer_address_mutation.dart';
import '../../mutations/delete_customer_address_mutation.dart';
import '../../mutations/login_mutation.dart';
import '../../mutations/logout_mutation.dart';
import '../../mutations/refresh_customer_verification_mutation.dart';
import '../../mutations/register_customer_account_mutation.dart';
import '../../mutations/remove_all_order_lines_mutation.dart';
import '../../mutations/remove_coupon_code_mutation.dart';
import '../../mutations/remove_order_line_mutation.dart';
import '../../mutations/request_password_reset_mutation.dart';
import '../../mutations/request_update_customer_email_address.dart';
import '../../mutations/reset_password_mutation.dart';
import '../../mutations/set_customer_for_order_mutation.dart';
import '../../mutations/set_order_billing_address_mutation.dart';
import '../../mutations/set_order_shipping_address_mutation.dart';
import '../../mutations/set_order_shipping_method_mutation.dart';
import '../../mutations/transition_order_to_state_mutation.dart';
import '../../mutations/update_customer_address_mutation.dart';
import '../../mutations/update_customer_email_address_mutation.dart';
import '../../mutations/update_customer_mutation.dart';
import '../../mutations/update_customer_password_mutation.dart';
import '../../mutations/verify_customer_account_mutation.dart';
import '../../queries/get_active_channel_query.dart';
import '../../queries/get_active_customer_query.dart';
import '../../queries/get_active_order_query.dart';
import '../../queries/get_available_countries_query.dart';
import '../../queries/get_collections_query.dart';
import '../../queries/get_current_user_query.dart';
import '../../queries/get_facet_query.dart';
import '../../queries/get_facets_query.dart';
import '../../queries/get_next_order_states_query.dart';
import '../../queries/get_order_by_code_query.dart';
import '../../queries/get_payment_methods_query.dart';
import '../../queries/get_product_by_id_query.dart';
import '../../queries/get_product_by_slug_query.dart';
import '../../queries/get_products_query.dart';
import '../../queries/get_shipping_methods_query.dart';
import '../../queries/search_catalog_query.dart';

/// The currency codes a channel accepts.
///
/// Vendure exposes them on the active channel, so the document reads the one
/// object the caller is already scoped to instead of a separate root field.
const String getCurrenciesQuery = r'''
query GetCurrencies {
  activeChannel {
    id
    defaultCurrencyCode
    availableCurrencyCodes
  }
}
''';

/// The tax rates configured for the shop.
///
/// The `taxRates` root field is an admin-API list; the shop credential this SDK
/// usually runs with answers a policy error for it, which the gateway surfaces
/// as a typed failure rather than a crash.
const String getTaxRatesQuery = r'''
query GetTaxRates {
  taxRates {
    items {
      id
      name
      enabled
      rate
      category {
        id
        name
      }
      zone {
        id
        name
      }
    }
    totalItems
  }
}
''';

/// The signed-in customer's order history.
const String getCustomerOrderHistoryQuery =
    orderFragment +
    r'''
query GetCustomerOrderHistory {
  activeCustomer {
    id
    orders {
      items {
        ...Order
      }
      totalItems
    }
  }
}
''';

/// The signed-in customer's saved addresses.
const String getCustomerAddressesQuery =
    addressFragment +
    r'''
query GetCustomerAddresses {
  activeCustomer {
    id
    addresses {
      ...Address
    }
  }
}
''';

/// What an operation does on the wire.
enum VendureCommerceKind {
  /// A single-object query.
  query,

  /// A mutation.
  mutation,

  /// A query whose payload is a list or a paginated connection.
  list,

  /// A subscription (server-pushed events).
  subscription,
}

/// One named Vendure operation: the document, its root field and its kind.
///
/// The registry is the single place an operation's GraphQL document is named,
/// so a use case, a fake server and a test all refer to the same operation by
/// the same enum value instead of repeating a document string.
enum VendureCommerceOperation {
  // ---- auth ---------------------------------------------------------------
  authenticate(
    document: authenticateMutation,
    rootField: 'authenticate',
    kind: VendureCommerceKind.mutation,
  ),
  login(
    document: loginMutation,
    rootField: 'login',
    kind: VendureCommerceKind.mutation,
  ),
  logout(
    document: logoutMutation,
    rootField: 'logout',
    kind: VendureCommerceKind.mutation,
  ),
  registerCustomerAccount(
    document: registerCustomerAccountMutation,
    rootField: 'registerCustomerAccount',
    kind: VendureCommerceKind.mutation,
  ),
  requestPasswordReset(
    document: requestPasswordResetMutation,
    rootField: 'requestPasswordReset',
    kind: VendureCommerceKind.mutation,
  ),
  resetPassword(
    document: resetPasswordMutation,
    rootField: 'resetPassword',
    kind: VendureCommerceKind.mutation,
  ),
  updateCustomerPassword(
    document: updateCustomerPasswordMutation,
    rootField: 'updateCustomerPassword',
    kind: VendureCommerceKind.mutation,
  ),
  requestUpdateCustomerEmailAddress(
    document: requestUpdateCustomerEmailAddressMutation,
    rootField: 'requestUpdateCustomerEmailAddress',
    kind: VendureCommerceKind.mutation,
  ),
  updateCustomerEmailAddress(
    document: updateCustomerEmailAddressMutation,
    rootField: 'updateCustomerEmailAddress',
    kind: VendureCommerceKind.mutation,
  ),
  verifyCustomerAccount(
    document: verifyCustomerAccountMutation,
    rootField: 'verifyCustomerAccount',
    kind: VendureCommerceKind.mutation,
  ),
  refreshCustomerVerification(
    document: refreshCustomerVerificationMutation,
    rootField: 'refreshCustomerVerification',
    kind: VendureCommerceKind.mutation,
  ),
  setCustomerForOrder(
    document: setCustomerForOrderMutation,
    rootField: 'setCustomerForOrder',
    kind: VendureCommerceKind.mutation,
  ),

  // ---- catalog ------------------------------------------------------------
  products(
    document: getProductsQuery,
    rootField: 'products',
    kind: VendureCommerceKind.list,
  ),
  productById(
    document: getProductByIdQuery,
    rootField: 'product',
    kind: VendureCommerceKind.query,
  ),
  productBySlug(
    document: getProductBySlugQuery,
    rootField: 'product',
    kind: VendureCommerceKind.query,
  ),
  collections(
    document: getCollectionsQuery,
    rootField: 'collections',
    kind: VendureCommerceKind.list,
  ),
  facets(
    document: getFacetsQuery,
    rootField: 'facets',
    kind: VendureCommerceKind.list,
  ),
  facet(
    document: getFacetQuery,
    rootField: 'facet',
    kind: VendureCommerceKind.query,
  ),
  search(
    document: searchCatalogQuery,
    rootField: 'search',
    kind: VendureCommerceKind.query,
  ),

  // ---- order --------------------------------------------------------------
  activeOrder(
    document: getActiveOrderQuery,
    rootField: 'activeOrder',
    kind: VendureCommerceKind.query,
  ),
  orderByCode(
    document: getOrderByCodeQuery,
    rootField: 'orderByCode',
    kind: VendureCommerceKind.query,
  ),
  eligibleShippingMethods(
    document: getShippingMethodsQuery,
    rootField: 'eligibleShippingMethods',
    kind: VendureCommerceKind.list,
  ),
  eligiblePaymentMethods(
    document: getPaymentMethodsQuery,
    rootField: 'eligiblePaymentMethods',
    kind: VendureCommerceKind.list,
  ),
  nextOrderStates(
    document: getNextOrderStatesQuery,
    rootField: 'nextOrderStates',
    kind: VendureCommerceKind.list,
  ),
  addItem(
    document: addItemToOrderMutation,
    rootField: 'addItemToOrder',
    kind: VendureCommerceKind.mutation,
    offlineQueueable: true,
  ),
  adjustOrderLine(
    document: adjustOrderLineMutation,
    rootField: 'adjustOrderLine',
    kind: VendureCommerceKind.mutation,
    offlineQueueable: true,
  ),
  removeOrderLine(
    document: removeOrderLineMutation,
    rootField: 'removeOrderLine',
    kind: VendureCommerceKind.mutation,
    offlineQueueable: true,
  ),
  removeAllOrderLines(
    document: removeAllOrderLinesMutation,
    rootField: 'removeAllOrderLines',
    kind: VendureCommerceKind.mutation,
    offlineQueueable: true,
  ),
  applyCoupon(
    document: applyCouponCodeMutation,
    rootField: 'applyCouponCode',
    kind: VendureCommerceKind.mutation,
    offlineQueueable: true,
  ),
  removeCoupon(
    document: removeCouponCodeMutation,
    rootField: 'removeCouponCode',
    kind: VendureCommerceKind.mutation,
    offlineQueueable: true,
  ),
  setShippingMethod(
    document: setOrderShippingMethodMutation,
    rootField: 'setOrderShippingMethod',
    kind: VendureCommerceKind.mutation,
    offlineQueueable: true,
  ),
  setShippingAddress(
    document: setOrderShippingAddressMutation,
    rootField: 'setOrderShippingAddress',
    kind: VendureCommerceKind.mutation,
    offlineQueueable: true,
  ),
  setBillingAddress(
    document: setOrderBillingAddressMutation,
    rootField: 'setOrderBillingAddress',
    kind: VendureCommerceKind.mutation,
    offlineQueueable: true,
  ),
  addPayment(
    document: addPaymentToOrderMutation,
    rootField: 'addPaymentToOrder',
    kind: VendureCommerceKind.mutation,
  ),
  transitionOrderState(
    document: transitionOrderToStateMutation,
    rootField: 'transitionOrderToState',
    kind: VendureCommerceKind.mutation,
  ),

  // ---- customer -----------------------------------------------------------
  activeCustomer(
    document: getActiveCustomerQuery,
    rootField: 'activeCustomer',
    kind: VendureCommerceKind.query,
  ),
  currentUser(
    document: getCurrentUserQuery,
    rootField: 'me',
    kind: VendureCommerceKind.query,
  ),
  customerOrderHistory(
    document: getCustomerOrderHistoryQuery,
    rootField: 'activeCustomer',
    kind: VendureCommerceKind.list,
  ),
  customerAddresses(
    document: getCustomerAddressesQuery,
    rootField: 'activeCustomer',
    kind: VendureCommerceKind.list,
  ),
  updateCustomer(
    document: updateCustomerMutation,
    rootField: 'updateCustomer',
    kind: VendureCommerceKind.mutation,
    offlineQueueable: true,
  ),
  createAddress(
    document: createCustomerAddressMutation,
    rootField: 'createCustomerAddress',
    kind: VendureCommerceKind.mutation,
    offlineQueueable: true,
  ),
  updateAddress(
    document: updateCustomerAddressMutation,
    rootField: 'updateCustomerAddress',
    kind: VendureCommerceKind.mutation,
    offlineQueueable: true,
  ),
  deleteAddress(
    document: deleteCustomerAddressMutation,
    rootField: 'deleteCustomerAddress',
    kind: VendureCommerceKind.mutation,
    offlineQueueable: true,
  ),

  // ---- system -------------------------------------------------------------
  activeChannel(
    document: getActiveChannelQuery,
    rootField: 'activeChannel',
    kind: VendureCommerceKind.query,
  ),
  availableCountries(
    document: getAvailableCountriesQuery,
    rootField: 'availableCountries',
    kind: VendureCommerceKind.list,
  ),
  currencies(
    document: getCurrenciesQuery,
    rootField: 'activeChannel',
    kind: VendureCommerceKind.query,
  ),
  taxRates(
    document: getTaxRatesQuery,
    rootField: 'taxRates',
    kind: VendureCommerceKind.list,
  ),

  // ---- custom -------------------------------------------------------------
  /// The escape hatch: a consumer-generated document rides this entry, and the
  /// operation's real root field comes from the caller's [GraphqlOperation].
  custom(document: '', rootField: '', kind: VendureCommerceKind.query);

  const VendureCommerceOperation({
    required this.document,
    required this.rootField,
    required this.kind,
    this.offlineQueueable = false,
  });

  /// The GraphQL document executed for this operation.
  final String document;

  /// The envelope key the payload rides.
  final String rootField;

  /// What kind of operation this is.
  final VendureCommerceKind kind;

  /// Whether an offline replica may queue this operation instead of failing
  /// it when the network is down.
  final bool offlineQueueable;

  /// Whether this operation mutates server state.
  bool get isMutation => kind == VendureCommerceKind.mutation;

  /// Whether this operation streams server-pushed events.
  bool get isSubscription => kind == VendureCommerceKind.subscription;
}
