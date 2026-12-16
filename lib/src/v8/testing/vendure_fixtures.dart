import '../../domain/entities/address/address.dart';
import '../../domain/entities/collection/collection.dart';
import '../../domain/entities/country/country.dart';
import '../../domain/entities/customer/customer.dart';
import '../../domain/entities/enums/currency_code.dart';
import '../../domain/entities/enums/order_type.dart';
import '../../domain/entities/history_entry_list/history_entry_list.dart';
import '../../domain/entities/order/order.dart';
import '../../domain/entities/product/product.dart';

/// Deterministic wire fixtures for commerce tests.
///
/// Every entity fixture is the generated `<Entity>MockData.single` encoded to
/// its wire form, so the map a fake server serves is exactly what the entity's
/// own `fromWire` accepts — a test never hand-writes a schema shape it could
/// get wrong.
final class VendureFixtures {
  const VendureFixtures._();

  /// A deterministic product.
  static Product product({int seed = 0}) => ProductMockData.single(seed: seed);

  /// A deterministic product wire map.
  static Map<String, Object?> productWire({int seed = 0}) =>
      product(seed: seed).toWire();

  /// A deterministic collection wire map.
  static Map<String, Object?> collectionWire({int seed = 0}) =>
      CollectionMockData.single(seed: seed).toWire();

  /// A deterministic order.
  ///
  /// `OrderMockData.single` cannot seed this entity (its `history` field is a
  /// `HistoryEntryList`, which the zorphy mock emitter does not support), so
  /// the fixture is built from the entity's trusted constructor with empty
  /// collections and an empty history list.
  static Order order({int seed = 0}) => Order.fromTrusted(
    active: true,
    code: 'order-$seed',
    couponCodes: const <String>[],
    createdAt: DateTime.utc(2026, 1, 1),
    currencyCode: CurrencyCode.usd,
    discounts: const [],
    history: HistoryEntryList.fromTrusted(items: const [], totalItems: 0),
    id: 'order-$seed',
    lines: const [],
    promotions: const [],
    shipping: 0,
    shippingLines: const [],
    shippingWithTax: 0,
    state: 'AddingItems',
    subTotal: 0,
    subTotalWithTax: 0,
    surcharges: const [],
    taxSummary: const [],
    total: 0,
    totalQuantity: 0,
    totalWithTax: 0,
    type: OrderType.regular,
    updatedAt: DateTime.utc(2026, 1, 1),
  );

  /// A deterministic order wire map.
  static Map<String, Object?> orderWire({int seed = 0}) =>
      order(seed: seed).toWire();

  /// A deterministic address.
  ///
  /// `AddressMockData.single` cannot seed (its `country` is an entity the
  /// emitter does not support), so the fixture is built from the trusted
  /// constructor over a seedable country.
  static Address address({int seed = 0}) => Address.fromTrusted(
    country: CountryMockData.single(seed: seed),
    createdAt: DateTime.utc(2026, 1, 1),
    id: 'address-$seed',
    streetLine1: '1 Test Street',
    updatedAt: DateTime.utc(2026, 1, 1),
  );

  /// A deterministic address wire map.
  static Map<String, Object?> addressWire({int seed = 0}) =>
      address(seed: seed).toWire();

  /// A deterministic customer wire map.
  static Map<String, Object?> customerWire({int seed = 0}) =>
      CustomerMockData.single(seed: seed).toWire();

  /// A `{items, totalItems}` connection.
  static Map<String, Object?> connection(
    List<Map<String, Object?>> items, {
    int? totalItems,
  }) => <String, Object?>{
    'items': items,
    'totalItems': totalItems ?? items.length,
  };

  /// An error-union branch, e.g.
  /// `errorUnion('InsufficientStockError', errorCode: 'INSUFFICIENT_STOCK_ERROR')`.
  static Map<String, Object?> errorUnion(
    String typename, {
    required String errorCode,
    String message = 'The operation failed',
    Map<String, Object?> extra = const <String, Object?>{},
  }) => <String, Object?>{
    '__typename': typename,
    'errorCode': errorCode,
    'message': message,
    ...extra,
  };

  /// The `InvalidCredentialsError` branch of an auth union.
  static Map<String, Object?> invalidCredentials() => errorUnion(
    'InvalidCredentialsError',
    errorCode: 'INVALID_CREDENTIALS_ERROR',
  );

  /// A `CurrentUser` auth success branch.
  static Map<String, Object?> currentUser({String id = 'user-1'}) =>
      <String, Object?>{
        '__typename': 'CurrentUser',
        'id': id,
        'identifier': 'shopper@example.com',
        'channels': <Map<String, Object?>>[
          <String, Object?>{
            'id': 'channel-1',
            'token': 'channel-token',
            'code': 'default',
          },
        ],
      };
}
