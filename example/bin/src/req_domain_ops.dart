import 'dart:convert';

import 'package:vendure/testing.dart';
import 'package:vendure/vendure.dart' hide GraphqlOperation;
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

import 'req_helpers.dart';

/// Checks one generated descriptor the way every REQ-11..16 entry promises:
/// a non-empty document equal to the exported constant, a 64-char lowercase
/// hex APQ hash, variables that encode to a JSON map, and a `decodeData` that
/// returns `BoundaryOk` for a valid wire and `BoundaryErr` (never a throw) for
/// a type-violating one.
void checkOp<V, D>(
  GraphqlOperation<V, D> op, {
  required String name,
  required String document,
  required String apqHash,
  required V variables,
  required Map<String, Object?> validData,
  bool untypedRoot = false,
}) {
  expectTrue(document.trim().isNotEmpty, '$name document is non-empty');
  expectEq(op.document, document, '$name op.document equals its constant');
  // The transport sends `operationName` with the document, so it must name an
  // operation the document actually declares (a mismatch is a server error).
  final declaredName = op.operationName;
  expectTrue(declaredName != null, '$name declares an operationName');
  expectTrue(
    RegExp('\\b${RegExp.escape(declaredName!)}\\b').hasMatch(document),
    '$name operationName "$declaredName" is declared in its document',
  );
  expectTrue(
    sha256Hex.hasMatch(apqHash),
    '$name apqHash is 64-char lowercase hex (got $apqHash)',
  );
  // Variables must be JSON-serializable for the transport to send them.
  jsonEncode(op.encode(variables));
  unwrapBoundaryOk(op.decodeData(validData), '$name valid decode');
  final root = rootFieldOf(document);
  expectTrue(root != null, '$name document has a readable root field');
  if (untypedRoot) {
    // WORKAROUND(union-root-data-object-mock): https://github.com/arrrrny/zuraffa_codegen/issues/1983 — .workarounds/union-root-data-object-mock/workaround.md
    // An `Object` root accepts any non-null value, so only a null (or missing)
    // root can be a boundary error.
    unwrapBoundaryOk(
      op.decodeData(<String, Object?>{root!: 12345}),
      '$name untyped root accepts any non-null value',
    );
    switch (op.decodeData(<String, Object?>{root: null})) {
      case BoundaryOk<D>():
        // A nullable `Object?` root accepts null as well: no wire can fail it.
        return;
      case BoundaryErr<D>():
        break;
    }
    unwrapBoundaryErr(
      op.decodeData(const <String, Object?>{}),
      '$name missing root decode',
    );
    return;
  }
  unwrapBoundaryErr(
    op.decodeData(<String, Object?>{root!: 12345}),
    '$name invalid decode',
  );
}

/// Encodes [value] and decodes it back through [decode], asserting identity.
T roundTrip<T extends ZorphyBoundedWireEncodable>(
  T value,
  ZorphyBoundaryResult<T> Function(Map<String, Object?> wire) decode,
  String label,
) {
  final back = unwrapBoundaryOk(decode(value.toWire()), '$label fromWire');
  expectEq(back, value, '$label round-trips');
  expectEq(back.hashCode, value.hashCode, '$label hash is stable');
  return back;
}

/// An error-union branch wire: the typename discriminator plus the server's
/// own `errorCode` + `message` vocabulary and any extra fields.
Map<String, Object?> errWire(
  String typename,
  String code, {
  Map<String, Object?> extra = const <String, Object?>{},
}) => <String, Object?>{
  '__typename': typename,
  'errorCode': code,
  'message': 'msg-$typename',
  ...extra,
};

/// A success-union branch wire over an entity wire (which carries no
/// `__typename` of its own).
Map<String, Object?> okWire(String typename, Map<String, Object?> wire) =>
    <String, Object?>{'__typename': typename, ...wire};

const Map<String, Object?> successWire = <String, Object?>{
  '__typename': 'Success',
  'success': true,
};

// WORKAROUND(union-root-data-object-mock): https://github.com/arrrrny/zuraffa_codegen/issues/1983 — .workarounds/union-root-data-object-mock/workaround.md
// A mutation `*Data` DTO whose GraphQL root is a union types that root as
// `Object`, so `<X>DataMockData.single()` throws and no generated fixture
// exists. The wire is hand-composed exactly as a server answers it, and the
// typed decode (`decode<Root>FromGraphqlWire`) is applied by the consumer.
Map<String, Object?> unionRootData(
  String rootField,
  Map<String, Object?> memberWire,
) => <String, Object?>{rootField: memberWire};

/// Asserts that [wire] decodes to exactly [T] through [decode], and returns it.
T expectMember<T>(
  ZorphyBoundaryResult<Object?> Function(Map<String, Object?> wire) decode,
  Map<String, Object?> wire,
  String label,
) {
  final decoded = unwrapBoundaryOk(decode(wire), label);
  expectTrue(decoded is T, '$label -> ${decoded.runtimeType}');
  return decoded as T;
}

/// Asserts an unknown `__typename` is a boundary error for [decode].
void expectUnknownMember(
  ZorphyBoundaryResult<Object?> Function(Map<String, Object?> wire) decode,
  String label,
) {
  unwrapBoundaryErr(
    decode(const <String, Object?>{'__typename': 'NotAMember'}),
    '$label unknown member',
  );
}

ZfaContext ctxOf(FakeVendureClient client) =>
    ZfaContext.root(clock: client.clock);

/// REQ-11 — generated catalog, collection, facet and search descriptors.
Future<String?> req11CatalogCollectionsFacetsSearch() async {
  checkOp(
    getProductsOperation,
    name: 'getProducts',
    document: getProductsDocument,
    apqHash: getProductsApqHash,
    variables: GetProductsVariablesMockData.single(),
    validData: GetProductsDataMockData.single().toWire(),
  );
  checkOp(
    getProductByIdOperation,
    name: 'getProductById',
    document: getProductByIdDocument,
    apqHash: getProductByIdApqHash,
    variables: GetProductByIdVariablesMockData.single(),
    validData: GetProductByIdDataMockData.single().toWire(),
  );
  checkOp(
    getProductBySlugOperation,
    name: 'getProductBySlug',
    document: getProductBySlugDocument,
    apqHash: getProductBySlugApqHash,
    variables: GetProductBySlugVariablesMockData.single(),
    validData: GetProductBySlugDataMockData.single().toWire(),
  );
  checkOp(
    getCollectionsOperation,
    name: 'getCollections',
    document: getCollectionsDocument,
    apqHash: getCollectionsApqHash,
    variables: GetCollectionsVariablesMockData.single(),
    validData: GetCollectionsDataMockData.single().toWire(),
  );
  checkOp(
    getFacetOperation,
    name: 'getFacet',
    document: getFacetDocument,
    apqHash: getFacetApqHash,
    variables: GetFacetVariablesMockData.single(),
    validData: GetFacetDataMockData.single().toWire(),
  );
  checkOp(
    getFacetsOperation,
    name: 'getFacets',
    document: getFacetsDocument,
    apqHash: getFacetsApqHash,
    variables: GetFacetsVariablesMockData.single(),
    validData: GetFacetsDataMockData.single().toWire(),
  );
  checkOp(
    searchCatalogOperation,
    name: 'searchCatalog',
    document: searchCatalogDocument,
    apqHash: searchCatalogApqHash,
    variables: SearchCatalogVariablesMockData.single(),
    validData: SearchCatalogDataMockData.single().toWire(),
  );

  // SearchResultPrice union: both branches, unknown member. The GraphQL wire
  // flattens the member's own fields under `__typename`; the Dart wrapper's
  // `toWire()` is a different, `kind`-discriminated shape (also round-tripped).
  ZorphyBoundaryResult<SearchResultPrice> decodePrice(
    Map<String, Object?> wire,
  ) => decodeSearchResultPriceFromGraphqlWire(wire);
  final priceRangeMember = SearchResultPricePriceRangeMockData.single();
  final priceRange = expectMember<SearchResultPricePriceRange>(
    decodePrice,
    <String, Object?>{
      '__typename': 'PriceRange',
      ...priceRangeMember.priceRange.toWire(),
    },
    'PriceRange',
  );
  expectEq(
    priceRange.priceRange,
    priceRangeMember.priceRange,
    'inner PriceRange',
  );
  expectTrue(
    priceRange.priceRange.min <= priceRange.priceRange.max,
    'min <= max',
  );
  final singlePriceMember = SearchResultPriceSinglePriceMockData.single();
  final singlePrice = expectMember<SearchResultPriceSinglePrice>(
    decodePrice,
    <String, Object?>{
      '__typename': 'SinglePrice',
      ...singlePriceMember.singlePrice.toWire(),
    },
    'SinglePrice',
  );
  expectEq(
    singlePrice.singlePrice,
    singlePriceMember.singlePrice,
    'inner SinglePrice',
  );
  expectUnknownMember(decodePrice, 'SearchResultPrice');
  roundTrip(
    priceRangeMember,
    SearchResultPrice.fromWire,
    'SearchResultPricePriceRange wrapper',
  );
  roundTrip(
    singlePriceMember,
    SearchResultPrice.fromWire,
    'SearchResultPriceSinglePrice wrapper',
  );
  expectEq(
    SearchResultPriceMockData.single(seed: 0).runtimeType.toString(),
    'SearchResultPricePriceRange',
    'the rotating mock picks PriceRange on even seeds',
  );
  expectEq(
    SearchResultPriceMockData.single(seed: 1).runtimeType.toString(),
    'SearchResultPriceSinglePrice',
    'and SinglePrice on odd seeds',
  );
  roundTrip(priceRangeMember.priceRange, PriceRange.fromWire, 'PriceRange');

  // Catalog entity companions.
  roundTrip(
    ProductVariantMockData.single(),
    ProductVariant.fromWire,
    'ProductVariant',
  );
  roundTrip(
    ProductOptionMockData.single(),
    ProductOption.fromWire,
    'ProductOption',
  );
  roundTrip(
    ProductOptionGroupMockData.single(),
    ProductOptionGroup.fromWire,
    'ProductOptionGroup',
  );
  roundTrip(CollectionMockData.single(), Collection.fromWire, 'Collection');
  roundTrip(
    CollectionBreadcrumbMockData.single(),
    CollectionBreadcrumb.fromWire,
    'CollectionBreadcrumb',
  );
  roundTrip(FacetMockData.single(), Facet.fromWire, 'Facet');
  roundTrip(FacetValueMockData.single(), FacetValue.fromWire, 'FacetValue');
  roundTrip(
    SearchResultMockData.single(),
    SearchResult.fromWire,
    'SearchResult',
  );
  roundTrip(
    SearchResultAssetMockData.single(),
    SearchResultAsset.fromWire,
    'SearchResultAsset',
  );
  roundTrip(AssetMockData.single(), Asset.fromWire, 'Asset');
  roundTrip(TagMockData.single(), Tag.fromWire, 'Tag');
  roundTrip(PriceRangeMockData.single(), PriceRange.fromWire, 'PriceRange');
  roundTrip(SinglePriceMockData.single(), SinglePrice.fromWire, 'SinglePrice');
  roundTrip(SearchInputMockData.single(), SearchInput.fromWire, 'SearchInput');

  // Enums.
  expectEq(SortOrder.ASC.wire, 'ASC');
  expectEq(SortOrder.fromWire('DESC'), SortOrder.DESC);
  expectThrows<ArgumentError>(() => SortOrder.fromWire('SIDEWAYS'));
  expectEq(CurrencyCode.USD.wire, 'USD');
  expectEq(CurrencyCode.fromWire('TRY'), CurrencyCode.TRY);
  expectEq(LanguageCode.en.wire, 'en');
  expectEq(LanguageCode.fromWire('de_AT'), LanguageCode.de_AT);

  // Battle-test: a null featuredAsset and empty translations decode cleanly.
  final product = ProductMockData.single();
  final strippedProduct = unwrapBoundaryOk(
    Product.fromWire(
      product.toWire()
        ..['featuredAsset'] = null
        ..['translations'] = <Object?>[],
    ),
    'product without asset',
  );
  expectTrue(strippedProduct.featuredAsset == null, 'featuredAsset null');
  expectTrue(strippedProduct.translations.isEmpty, 'translations empty');
  final strippedResult = unwrapBoundaryOk(
    SearchResult.fromWire(
      SearchResultMockData.single().toWire()
        ..['productAsset'] = null
        ..['productVariantAsset'] = null,
    ),
    'search result without assets',
  );
  expectTrue(strippedResult.productAsset == null, 'productAsset null');
  expectTrue(strippedResult.productVariantAsset == null, 'variant asset null');

  // Live: the descriptors execute against the seeded server.
  final client = FakeVendureClient();
  final ctx = ctxOf(client);
  client.server.set(
    'products',
    VendureFixtures.connection(<Map<String, Object?>>[
      VendureFixtures.productWire(),
    ]),
  );
  final productsEnvelope = unwrapOk(
    await client.port.execute(
      getProductsOperation,
      variables: GetProductsVariables.fromTrusted(),
      context: ctx,
    ),
    'getProducts via port',
  );
  expectEq(productsEnvelope.data?.products.items.length, 1);
  expectEq(productsEnvelope.data?.products.totalItems, 1);
  client.server.set(
    'search',
    SearchCatalogDataMockData.single().toWire()['search'],
  );
  final searchEnvelope = unwrapOk(
    await client.port.execute(
      searchCatalogOperation,
      variables: SearchCatalogVariablesMockData.single(),
      context: ctx,
    ),
    'searchCatalog via port',
  );
  expectTrue(searchEnvelope.data?.search.items != null, 'search items decoded');
  expectEq(client.port.sent.last.kind, 'query');
  expectEq(client.port.sent.last.rootField, 'search');
  return null;
}

/// REQ-12 — generated cart and order-line descriptors.
Future<String?> req12CartAndOrderLines() async {
  checkOp(
    getActiveOrderOperation,
    name: 'getActiveOrder',
    document: getActiveOrderDocument,
    apqHash: getActiveOrderApqHash,
    variables: const <String, Object?>{},
    validData: GetActiveOrderDataMockData.single().toWire(),
  );
  checkOp(
    getOrderByCodeOperation,
    name: 'getOrderByCode',
    document: getOrderByCodeDocument,
    apqHash: getOrderByCodeApqHash,
    variables: GetOrderByCodeVariablesMockData.single(),
    validData: GetOrderByCodeDataMockData.single().toWire(),
  );
  checkOp(
    getNextOrderStatesOperation,
    name: 'getNextOrderStates',
    document: getNextOrderStatesDocument,
    apqHash: getNextOrderStatesApqHash,
    variables: const <String, Object?>{},
    validData: const <String, Object?>{
      'nextOrderStates': <Object?>['ArrangingPayment', 'Cancelled'],
    },
  );
  checkOp(
    addItemToOrderOperation,
    name: 'addItemToOrder',
    document: addItemToOrderDocument,
    apqHash: addItemToOrderApqHash,
    variables: AddItemToOrderVariablesMockData.single(),
    validData: unionRootData(
      'addItemToOrder',
      okWire('Order', VendureFixtures.orderWire()),
    ),
    untypedRoot: true,
  );
  checkOp(
    adjustOrderLineOperation,
    name: 'adjustOrderLine',
    document: adjustOrderLineDocument,
    apqHash: adjustOrderLineApqHash,
    variables: AdjustOrderLineVariablesMockData.single(),
    validData: unionRootData(
      'adjustOrderLine',
      okWire('Order', VendureFixtures.orderWire()),
    ),
    untypedRoot: true,
  );
  checkOp(
    removeOrderLineOperation,
    name: 'removeOrderLine',
    document: removeOrderLineDocument,
    apqHash: removeOrderLineApqHash,
    variables: RemoveOrderLineVariablesMockData.single(),
    validData: unionRootData(
      'removeOrderLine',
      okWire('Order', VendureFixtures.orderWire()),
    ),
    untypedRoot: true,
  );
  checkOp(
    removeAllOrderLinesOperation,
    name: 'removeAllOrderLines',
    document: removeAllOrderLinesDocument,
    apqHash: removeAllOrderLinesApqHash,
    variables: const <String, Object?>{},
    validData: unionRootData(
      'removeAllOrderLines',
      okWire('Order', VendureFixtures.orderWire()),
    ),
    untypedRoot: true,
  );
  checkOp(
    applyCouponCodeOperation,
    name: 'applyCouponCode',
    document: applyCouponCodeDocument,
    apqHash: applyCouponCodeApqHash,
    variables: ApplyCouponCodeVariablesMockData.single(),
    validData: unionRootData(
      'applyCouponCode',
      okWire('Order', VendureFixtures.orderWire()),
    ),
    untypedRoot: true,
  );
  checkOp(
    removeCouponCodeOperation,
    name: 'removeCouponCode',
    document: removeCouponCodeDocument,
    apqHash: removeCouponCodeApqHash,
    variables: RemoveCouponCodeVariablesMockData.single(),
    validData: RemoveCouponCodeDataMockData.single().toWire(),
  );

  // WORKAROUND(union-root-data-object-mock): https://github.com/arrrrny/zuraffa_codegen/issues/1983 — .workarounds/union-root-data-object-mock/workaround.md
  // The generated mock cannot seed the `Object` root, and the typed union
  // decode is the consumer's to apply.
  expectThrows<UnsupportedError>(
    () => AddItemToOrderDataMockData.single(),
    'Drift probe (#1983): the generated mock cannot seed an Object root',
  );
  expectTrue(
    AddItemToOrderDataMockData.maybeSingle() == null,
    'maybeSingle degrades to null',
  );
  final addItemData = unwrapBoundaryOk(
    AddItemToOrderData.fromWire(
      unionRootData(
        'addItemToOrder',
        okWire('Order', VendureFixtures.orderWire(seed: 2)),
      ),
    ),
    'AddItemToOrderData',
  );
  expectTrue(
    addItemData.addItemToOrder is Map<String, Object?>,
    'the root is an untyped Object',
  );
  final typedRoot = unwrapBoundaryOk(
    decodeUpdateOrderItemsResultFromGraphqlWire(
      addItemData.addItemToOrder as Map<String, Object?>,
    ),
    'typed root',
  );
  expectTrue(
    typedRoot is UpdateOrderItemsResultOrder,
    'the consumer applies the typed decoder',
  );
  expectEq((typedRoot as UpdateOrderItemsResultOrder).order.code, 'order-2');

  // ActiveOrderResult: Order | NoActiveOrderError.
  ZorphyBoundaryResult<ActiveOrderResult> decodeActive(
    Map<String, Object?> w,
  ) => decodeActiveOrderResultFromGraphqlWire(w);
  expectMember<ActiveOrderResultOrder>(
    decodeActive,
    okWire('Order', VendureFixtures.orderWire()),
    'ActiveOrderResult.Order',
  );
  final noActive = expectMember<ActiveOrderResultNoActiveOrderError>(
    decodeActive,
    errWire('NoActiveOrderError', 'NO_ACTIVE_ORDER_ERROR'),
    'ActiveOrderResult.NoActiveOrderError',
  );
  expectEq(
    noActive.noActiveOrderError.errorCode,
    ErrorCode.NO_ACTIVE_ORDER_ERROR,
  );
  expectEq(noActive.noActiveOrderError.message, 'msg-NoActiveOrderError');
  expectUnknownMember(decodeActive, 'ActiveOrderResult');

  // UpdateOrderItemsResult: Order + 4 errors.
  ZorphyBoundaryResult<UpdateOrderItemsResult> decodeUpdate(
    Map<String, Object?> w,
  ) => decodeUpdateOrderItemsResultFromGraphqlWire(w);
  expectMember<UpdateOrderItemsResultOrder>(
    decodeUpdate,
    okWire('Order', VendureFixtures.orderWire()),
    'UpdateOrderItemsResult.Order',
  );
  final stock = expectMember<UpdateOrderItemsResultInsufficientStockError>(
    decodeUpdate,
    errWire(
      'InsufficientStockError',
      'INSUFFICIENT_STOCK_ERROR',
      extra: <String, Object?>{
        'order': VendureFixtures.orderWire(),
        'quantityAvailable': 0,
      },
    ),
    'UpdateOrderItemsResult.InsufficientStockError',
  );
  expectEq(stock.insufficientStockError.quantityAvailable, 0);
  expectEq(
    stock.insufficientStockError.order.code,
    VendureFixtures.order().code,
  );
  expectEq(
    stock.insufficientStockError.errorCode,
    ErrorCode.INSUFFICIENT_STOCK_ERROR,
  );
  expectMember<UpdateOrderItemsResultNegativeQuantityError>(
    decodeUpdate,
    errWire('NegativeQuantityError', 'NEGATIVE_QUANTITY_ERROR'),
    'NegativeQuantityError',
  );
  final limit = expectMember<UpdateOrderItemsResultOrderLimitError>(
    decodeUpdate,
    errWire(
      'OrderLimitError',
      'ORDER_LIMIT_ERROR',
      extra: <String, Object?>{'maxItems': 10},
    ),
    'OrderLimitError',
  );
  expectEq(limit.orderLimitError.maxItems, 10);
  expectMember<UpdateOrderItemsResultOrderModificationError>(
    decodeUpdate,
    errWire('OrderModificationError', 'ORDER_MODIFICATION_ERROR'),
    'OrderModificationError',
  );
  expectUnknownMember(decodeUpdate, 'UpdateOrderItemsResult');

  // RemoveOrderItemsResult: Order | OrderModificationError.
  ZorphyBoundaryResult<RemoveOrderItemsResult> decodeRemove(
    Map<String, Object?> w,
  ) => decodeRemoveOrderItemsResultFromGraphqlWire(w);
  expectMember<RemoveOrderItemsResultOrder>(
    decodeRemove,
    okWire('Order', VendureFixtures.orderWire()),
    'RemoveOrderItemsResult.Order',
  );
  expectMember<RemoveOrderItemsResultOrderModificationError>(
    decodeRemove,
    errWire('OrderModificationError', 'ORDER_MODIFICATION_ERROR'),
    'RemoveOrderItemsResult.OrderModificationError',
  );
  expectUnknownMember(decodeRemove, 'RemoveOrderItemsResult');

  // ApplyCouponCodeResult: Order + 3 coupon errors.
  ZorphyBoundaryResult<ApplyCouponCodeResult> decodeCoupon(
    Map<String, Object?> w,
  ) => decodeApplyCouponCodeResultFromGraphqlWire(w);
  expectMember<ApplyCouponCodeResultOrder>(
    decodeCoupon,
    okWire('Order', VendureFixtures.orderWire()),
    'ApplyCouponCodeResult.Order',
  );
  expectMember<ApplyCouponCodeResultCouponCodeExpiredError>(
    decodeCoupon,
    errWire(
      'CouponCodeExpiredError',
      'COUPON_CODE_EXPIRED_ERROR',
      extra: <String, Object?>{'couponCode': 'OLD'},
    ),
    'CouponCodeExpiredError',
  );
  expectMember<ApplyCouponCodeResultCouponCodeInvalidError>(
    decodeCoupon,
    errWire(
      'CouponCodeInvalidError',
      'COUPON_CODE_INVALID_ERROR',
      extra: <String, Object?>{'couponCode': 'NOPE'},
    ),
    'CouponCodeInvalidError',
  );
  final couponLimit = expectMember<ApplyCouponCodeResultCouponCodeLimitError>(
    decodeCoupon,
    errWire(
      'CouponCodeLimitError',
      'COUPON_CODE_LIMIT_ERROR',
      extra: <String, Object?>{'couponCode': 'MANY', 'limit': 1},
    ),
    'CouponCodeLimitError',
  );
  expectEq(couponLimit.couponCodeLimitError.limit, 1);
  expectEq(couponLimit.couponCodeLimitError.couponCode, 'MANY');
  expectUnknownMember(decodeCoupon, 'ApplyCouponCodeResult');

  // Order companions.
  roundTrip(VendureFixtures.order(), Order.fromWire, 'Order');
  roundTrip(OrderLineMockData.single(), OrderLine.fromWire, 'OrderLine');
  roundTrip(AdjustmentMockData.single(), Adjustment.fromWire, 'Adjustment');
  roundTrip(DiscountMockData.single(), Discount.fromWire, 'Discount');
  roundTrip(PromotionMockData.single(), Promotion.fromWire, 'Promotion');
  roundTrip(SurchargeMockData.single(), Surcharge.fromWire, 'Surcharge');
  roundTrip(
    UpdateOrderInputMockData.single(),
    UpdateOrderInput.fromWire,
    'UpdateOrderInput',
  );
  expectEq(OrderType.Regular.wire, 'Regular');
  expectEq(OrderType.fromWire('Aggregate'), OrderType.Aggregate);
  expectEq(ErrorCode.ORDER_MODIFICATION_ERROR.wire, 'ORDER_MODIFICATION_ERROR');
  expectThrows<ArgumentError>(() => ErrorCode.fromWire('NOT_A_CODE'));

  // Live: a cart flow through the generated descriptors.
  final client = FakeVendureClient();
  final ctx = ctxOf(client);
  client.server.set('activeOrder', VendureFixtures.orderWire());
  final active = unwrapOk(
    await client.port.execute(
      getActiveOrderOperation,
      variables: const <String, Object?>{},
      context: ctx,
    ),
    'getActiveOrder via port',
  );
  expectTrue(active.data?.activeOrder != null, 'activeOrder decoded');
  client.server.set('nextOrderStates', <Object?>[
    'ArrangingPayment',
    'Cancelled',
  ]);
  final states = unwrapOk(
    await client.port.execute(
      getNextOrderStatesOperation,
      variables: const <String, Object?>{},
      context: ctx,
    ),
    'getNextOrderStates via port',
  );
  expectEq(states.data?.nextOrderStates.map((s) => s).toList(), <String>[
    'ArrangingPayment',
    'Cancelled',
  ]);
  client.server.set(
    'addItemToOrder',
    okWire('Order', VendureFixtures.orderWire(seed: 2)),
  );
  final added = unwrapOk(
    await client.port.execute(
      addItemToOrderOperation,
      variables: AddItemToOrderVariables.fromTrusted(
        productVariantId: 'v-1',
        quantity: 2,
      ),
      context: ctx,
    ),
    'addItemToOrder via port',
  );
  // WORKAROUND(union-root-data-object-mock): https://github.com/arrrrny/zuraffa_codegen/issues/1983 — .workarounds/union-root-data-object-mock/workaround.md
  // The envelope carries the raw member map; the consumer applies the typed
  // decoder.
  final addedRoot = added.data?.addItemToOrder;
  expectTrue(
    addedRoot is Map<String, Object?>,
    'the root is the raw member map',
  );
  final addedMap = addedRoot as Map<String, Object?>;
  expectEq(addedMap['__typename'], 'Order', '__typename rides the wire');
  final addedTyped = unwrapBoundaryOk(
    decodeUpdateOrderItemsResultFromGraphqlWire(addedMap),
    'typed addItemToOrder',
  );
  switch (addedTyped) {
    case UpdateOrderItemsResultOrder(:final order):
      expectEq(order.code, 'order-2');
    default:
      throw StateError('expected the Order member after addItemToOrder');
  }
  expectEq(client.port.sent.last.kind, 'mutation');
  expectEq(client.port.sent.last.variables['quantity'], 2);
  return 'WORKAROUND arrrrrny/zuraffa_codegen#1983';
}

/// REQ-13 — generated checkout, shipping, payment and transition descriptors.
Future<String?> req13CheckoutShippingPayment() async {
  checkOp(
    setCustomerForOrderOperation,
    name: 'setCustomerForOrder',
    document: setCustomerForOrderDocument,
    apqHash: setCustomerForOrderApqHash,
    variables: SetCustomerForOrderVariablesMockData.single(),
    validData: unionRootData(
      'setCustomerForOrder',
      okWire('Order', VendureFixtures.orderWire()),
    ),
    untypedRoot: true,
  );
  checkOp(
    setOrderShippingAddressOperation,
    name: 'setOrderShippingAddress',
    document: setOrderShippingAddressDocument,
    apqHash: setOrderShippingAddressApqHash,
    variables: SetOrderShippingAddressVariablesMockData.single(),
    validData: unionRootData(
      'setOrderShippingAddress',
      okWire('Order', VendureFixtures.orderWire()),
    ),
    untypedRoot: true,
  );
  checkOp(
    setOrderBillingAddressOperation,
    name: 'setOrderBillingAddress',
    document: setOrderBillingAddressDocument,
    apqHash: setOrderBillingAddressApqHash,
    variables: SetOrderBillingAddressVariablesMockData.single(),
    validData: unionRootData(
      'setOrderBillingAddress',
      okWire('Order', VendureFixtures.orderWire()),
    ),
    untypedRoot: true,
  );
  checkOp(
    getShippingMethodsOperation,
    name: 'getShippingMethods',
    document: getShippingMethodsDocument,
    apqHash: getShippingMethodsApqHash,
    variables: const <String, Object?>{},
    validData: GetShippingMethodsDataMockData.single().toWire(),
  );
  checkOp(
    setOrderShippingMethodOperation,
    name: 'setOrderShippingMethod',
    document: setOrderShippingMethodDocument,
    apqHash: setOrderShippingMethodApqHash,
    variables: SetOrderShippingMethodVariablesMockData.single(),
    validData: unionRootData(
      'setOrderShippingMethod',
      okWire('Order', VendureFixtures.orderWire()),
    ),
    untypedRoot: true,
  );
  checkOp(
    getPaymentMethodsOperation,
    name: 'getPaymentMethods',
    document: getPaymentMethodsDocument,
    apqHash: getPaymentMethodsApqHash,
    variables: const <String, Object?>{},
    validData: GetPaymentMethodsDataMockData.single().toWire(),
  );
  // WORKAROUND(json-scalar-object-mock): https://github.com/arrrrny/zuraffa_codegen/issues/1983 — .workarounds/json-scalar-object-mock/workaround.md
  // `PaymentInput.metadata` is a non-nullable JSON scalar (Dart `Object`), which
  // the generated mock cannot seed; the input is built from its trusted ctor.
  final paymentInput = PaymentInput.fromTrusted(
    method: 'standard-payment',
    metadata: <String, Object?>{'card': '4242', 'gateway': 'test'},
  );
  checkOp(
    addPaymentToOrderOperation,
    name: 'addPaymentToOrder',
    document: addPaymentToOrderDocument,
    apqHash: addPaymentToOrderApqHash,
    variables: AddPaymentToOrderVariables.fromTrusted(input: paymentInput),
    validData: unionRootData(
      'addPaymentToOrder',
      okWire('Order', VendureFixtures.orderWire()),
    ),
    untypedRoot: true,
  );
  expectThrows<UnsupportedError>(
    () => PaymentInputMockData.single(),
    'Drift probe (#1983): the generated mock cannot seed a JSON scalar',
  );
  roundTrip(paymentInput, PaymentInput.fromWire, 'PaymentInput');
  final paymentInputWire = paymentInput.toWire();
  expectEq(paymentInputWire['method'], 'standard-payment');
  expectEq(paymentInputWire['metadata'], <String, Object?>{
    'card': '4242',
    'gateway': 'test',
  });
  checkOp(
    transitionOrderToStateOperation,
    name: 'transitionOrderToState',
    document: transitionOrderToStateDocument,
    apqHash: transitionOrderToStateApqHash,
    variables: TransitionOrderToStateVariablesMockData.single(),
    validData: unionRootData(
      'transitionOrderToState',
      okWire('Order', VendureFixtures.orderWire()),
    ),
    untypedRoot: true,
  );

  // SetCustomerForOrderResult.
  ZorphyBoundaryResult<SetCustomerForOrderResult> decodeSetCustomer(
    Map<String, Object?> w,
  ) => decodeSetCustomerForOrderResultFromGraphqlWire(w);
  expectMember<SetCustomerForOrderResultOrder>(
    decodeSetCustomer,
    okWire('Order', VendureFixtures.orderWire()),
    'SetCustomerForOrderResult.Order',
  );
  expectMember<SetCustomerForOrderResultAlreadyLoggedInError>(
    decodeSetCustomer,
    errWire('AlreadyLoggedInError', 'ALREADY_LOGGED_IN_ERROR'),
    'AlreadyLoggedInError',
  );
  final guest = expectMember<SetCustomerForOrderResultGuestCheckoutError>(
    decodeSetCustomer,
    errWire(
      'GuestCheckoutError',
      'GUEST_CHECKOUT_ERROR',
      extra: <String, Object?>{'errorDetail': 'guest'},
    ),
    'GuestCheckoutError',
  );
  expectEq(guest.guestCheckoutError.errorDetail, 'guest');
  expectMember<SetCustomerForOrderResultNoActiveOrderError>(
    decodeSetCustomer,
    errWire('NoActiveOrderError', 'NO_ACTIVE_ORDER_ERROR'),
    'NoActiveOrderError',
  );
  expectMember<SetCustomerForOrderResultEmailAddressConflictError>(
    decodeSetCustomer,
    errWire('EmailAddressConflictError', 'EMAIL_ADDRESS_CONFLICT_ERROR'),
    'EmailAddressConflictError',
  );
  expectUnknownMember(decodeSetCustomer, 'SetCustomerForOrderResult');

  // SetOrderShippingMethodResult.
  ZorphyBoundaryResult<SetOrderShippingMethodResult> decodeShipping(
    Map<String, Object?> w,
  ) => decodeSetOrderShippingMethodResultFromGraphqlWire(w);
  expectMember<SetOrderShippingMethodResultOrder>(
    decodeShipping,
    okWire('Order', VendureFixtures.orderWire()),
    'SetOrderShippingMethodResult.Order',
  );
  final ineligibleShip =
      expectMember<SetOrderShippingMethodResultIneligibleShippingMethodError>(
        decodeShipping,
        errWire(
          'IneligibleShippingMethodError',
          'INELIGIBLE_SHIPPING_METHOD_ERROR',
        ),
        'IneligibleShippingMethodError',
      );
  expectEq(
    ineligibleShip.ineligibleShippingMethodError.errorCode,
    ErrorCode.INELIGIBLE_SHIPPING_METHOD_ERROR,
  );
  expectMember<SetOrderShippingMethodResultNoActiveOrderError>(
    decodeShipping,
    errWire('NoActiveOrderError', 'NO_ACTIVE_ORDER_ERROR'),
    'NoActiveOrderError',
  );
  expectMember<SetOrderShippingMethodResultOrderModificationError>(
    decodeShipping,
    errWire('OrderModificationError', 'ORDER_MODIFICATION_ERROR'),
    'OrderModificationError',
  );
  expectUnknownMember(decodeShipping, 'SetOrderShippingMethodResult');

  // AddPaymentToOrderResult.
  ZorphyBoundaryResult<AddPaymentToOrderResult> decodePayment(
    Map<String, Object?> w,
  ) => decodeAddPaymentToOrderResultFromGraphqlWire(w);
  expectMember<AddPaymentToOrderResultOrder>(
    decodePayment,
    okWire('Order', VendureFixtures.orderWire()),
    'AddPaymentToOrderResult.Order',
  );
  final ineligiblePay =
      expectMember<AddPaymentToOrderResultIneligiblePaymentMethodError>(
        decodePayment,
        errWire(
          'IneligiblePaymentMethodError',
          'INELIGIBLE_PAYMENT_METHOD_ERROR',
          extra: <String, Object?>{'eligibilityCheckerMessage': 'nope'},
        ),
        'IneligiblePaymentMethodError',
      );
  expectEq(
    ineligiblePay.ineligiblePaymentMethodError.eligibilityCheckerMessage,
    'nope',
  );
  expectMember<AddPaymentToOrderResultNoActiveOrderError>(
    decodePayment,
    errWire('NoActiveOrderError', 'NO_ACTIVE_ORDER_ERROR'),
    'NoActiveOrderError',
  );
  expectMember<AddPaymentToOrderResultOrderPaymentStateError>(
    decodePayment,
    errWire('OrderPaymentStateError', 'ORDER_PAYMENT_STATE_ERROR'),
    'OrderPaymentStateError',
  );
  expectMember<AddPaymentToOrderResultOrderStateTransitionError>(
    decodePayment,
    errWire(
      'OrderStateTransitionError',
      'ORDER_STATE_TRANSITION_ERROR',
      extra: <String, Object?>{
        'fromState': 'ArrangingPayment',
        'toState': 'PaymentSettled',
        'transitionError': 'No',
      },
    ),
    'OrderStateTransitionError',
  );
  final declined = expectMember<AddPaymentToOrderResultPaymentDeclinedError>(
    decodePayment,
    errWire(
      'PaymentDeclinedError',
      'PAYMENT_DECLINED_ERROR',
      extra: <String, Object?>{'paymentErrorMessage': 'declined by issuer'},
    ),
    'PaymentDeclinedError',
  );
  expectEq(
    declined.paymentDeclinedError.paymentErrorMessage,
    'declined by issuer',
  );
  expectMember<AddPaymentToOrderResultPaymentFailedError>(
    decodePayment,
    errWire(
      'PaymentFailedError',
      'PAYMENT_FAILED_ERROR',
      extra: <String, Object?>{'paymentErrorMessage': 'gateway down'},
    ),
    'PaymentFailedError',
  );
  expectUnknownMember(decodePayment, 'AddPaymentToOrderResult');

  // TransitionOrderToStateResult with the full transition error shape.
  ZorphyBoundaryResult<TransitionOrderToStateResult> decodeTransition(
    Map<String, Object?> w,
  ) => decodeTransitionOrderToStateResultFromGraphqlWire(w);
  expectMember<TransitionOrderToStateResultOrder>(
    decodeTransition,
    okWire('Order', VendureFixtures.orderWire()),
    'TransitionOrderToStateResult.Order',
  );
  final transition =
      expectMember<TransitionOrderToStateResultOrderStateTransitionError>(
        decodeTransition,
        errWire(
          'OrderStateTransitionError',
          'ORDER_STATE_TRANSITION_ERROR',
          extra: <String, Object?>{
            'fromState': 'AddingItems',
            'toState': 'Cancelled',
            'transitionError':
                'Cannot transition from AddingItems to Cancelled',
          },
        ),
        'OrderStateTransitionError',
      );
  final transitionError = transition.orderStateTransitionError;
  expectEq(transitionError.fromState, 'AddingItems');
  expectEq(transitionError.toState, 'Cancelled');
  expectEq(
    transitionError.transitionError,
    'Cannot transition from AddingItems to Cancelled',
  );
  expectEq(transitionError.errorCode, ErrorCode.ORDER_STATE_TRANSITION_ERROR);
  expectUnknownMember(decodeTransition, 'TransitionOrderToStateResult');

  // Checkout companions.
  roundTrip(
    ShippingMethodMockData.single(),
    ShippingMethod.fromWire,
    'ShippingMethod',
  );
  roundTrip(
    ShippingMethodQuoteMockData.single(),
    ShippingMethodQuote.fromWire,
    'ShippingMethodQuote',
  );
  roundTrip(
    ShippingLineMockData.single(),
    ShippingLine.fromWire,
    'ShippingLine',
  );
  roundTrip(
    PaymentMethodMockData.single(),
    PaymentMethod.fromWire,
    'PaymentMethod',
  );
  roundTrip(
    PaymentMethodQuoteMockData.single(),
    PaymentMethodQuote.fromWire,
    'PaymentMethodQuote',
  );
  roundTrip(PaymentMockData.single(), Payment.fromWire, 'Payment');
  roundTrip(FulfillmentMockData.single(), Fulfillment.fromWire, 'Fulfillment');
  roundTrip(
    FulfillmentLineMockData.single(),
    FulfillmentLine.fromWire,
    'FulfillmentLine',
  );
  roundTrip(RefundMockData.single(), Refund.fromWire, 'Refund');
  roundTrip(RefundLineMockData.single(), RefundLine.fromWire, 'RefundLine');

  // Live: shipping methods and a transition through the descriptors.
  final client = FakeVendureClient();
  final ctx = ctxOf(client);
  // The document selects quote fields (`price`, `priceWithTax`) the
  // ShippingMethod entity does not carry, so the entity wire is a boundary
  // violation here; seed the DTO's own shape.
  final shippingMethodsWire = GetShippingMethodsDataMockData.single().toWire();
  client.server.set(
    'eligibleShippingMethods',
    shippingMethodsWire['eligibleShippingMethods'],
  );
  final shipping = unwrapOk(
    await client.port.execute(
      getShippingMethodsOperation,
      variables: const <String, Object?>{},
      context: ctx,
    ),
    'getShippingMethods via port',
  );
  expectEq(
    shipping.data?.eligibleShippingMethods.single.id,
    ((shippingMethodsWire['eligibleShippingMethods'] as List<Object?>).single
        as Map<String, Object?>)['id'],
  );
  final entityWire = <Map<String, Object?>>[
    ShippingMethodMockData.single().toWire(),
  ];
  client.server.set('eligibleShippingMethods', entityWire);
  final wrongShape = unwrapErr(
    await client.port.execute(
      getShippingMethodsOperation,
      variables: const <String, Object?>{},
      context: ctx,
    ),
    'entity wire refused',
  );
  expectTrue(
    wrongShape is BoundaryViolationFailure,
    'the fake refuses a wire missing price/priceWithTax',
  );
  client.server.set(
    'transitionOrderToState',
    okWire('Order', VendureFixtures.orderWire(seed: 3)),
  );
  final transitioned = unwrapOk(
    await client.port.execute(
      transitionOrderToStateOperation,
      variables: TransitionOrderToStateVariables.fromTrusted(
        state: 'ArrangingPayment',
      ),
      context: ctx,
    ),
    'transitionOrderToState via port',
  );
  // WORKAROUND(union-root-data-object-mock): https://github.com/arrrrny/zuraffa_codegen/issues/1983 — .workarounds/union-root-data-object-mock/workaround.md
  // The envelope carries the raw member map; the consumer applies the typed
  // decoder.
  final transitionRoot = transitioned.data?.transitionOrderToState;
  expectTrue(
    transitionRoot is Map<String, Object?>,
    'the transition root is the raw member map',
  );
  final transitionTyped = unwrapBoundaryOk(
    decodeTransitionOrderToStateResultFromGraphqlWire(
      transitionRoot as Map<String, Object?>,
    ),
    'typed transitionOrderToState',
  );
  switch (transitionTyped) {
    case TransitionOrderToStateResultOrder(:final order):
      expectEq(order.code, 'order-3');
    default:
      throw StateError(
        'expected the Order member after transitionOrderToState',
      );
  }
  expectEq(client.port.sent.last.variables['state'], 'ArrangingPayment');
  return 'WORKAROUND arrrrrny/zuraffa_codegen#1983';
}

/// REQ-14 — generated customer auth, registration and verification descriptors.
Future<String?> req14CustomerAuthAndVerification() async {
  checkOp(
    authenticateOperation,
    name: 'authenticate',
    document: authenticateDocument,
    apqHash: authenticateApqHash,
    variables: AuthenticateVariablesMockData.single(),
    validData: unionRootData(
      'authenticate',
      okWire('CurrentUser', VendureFixtures.currentUser()),
    ),
    untypedRoot: true,
  );
  checkOp(
    loginOperation,
    name: 'login',
    document: loginDocument,
    apqHash: loginApqHash,
    variables: LoginVariablesMockData.single(),
    validData: unionRootData(
      'login',
      okWire('CurrentUser', VendureFixtures.currentUser()),
    ),
    untypedRoot: true,
  );
  checkOp(
    logoutOperation,
    name: 'logout',
    document: logoutDocument,
    apqHash: logoutApqHash,
    variables: const <String, Object?>{},
    // The document selects `logout { success }`; the generated DTO is right
    // (the facade decoder is tracked in arrrrrny/zuraffa_vendure#96).
    validData: const <String, Object?>{
      'logout': <String, Object?>{'success': true},
    },
  );
  checkOp(
    getCurrentUserOperation,
    name: 'getCurrentUser',
    document: getCurrentUserDocument,
    apqHash: getCurrentUserApqHash,
    variables: const <String, Object?>{},
    validData: GetCurrentUserDataMockData.single().toWire(),
  );
  checkOp(
    registerCustomerAccountOperation,
    name: 'registerCustomerAccount',
    document: registerCustomerAccountDocument,
    apqHash: registerCustomerAccountApqHash,
    variables: RegisterCustomerAccountVariablesMockData.single(),
    validData: unionRootData('registerCustomerAccount', successWire),
    untypedRoot: true,
  );
  checkOp(
    verifyCustomerAccountOperation,
    name: 'verifyCustomerAccount',
    document: verifyCustomerAccountDocument,
    apqHash: verifyCustomerAccountApqHash,
    variables: VerifyCustomerAccountVariablesMockData.single(),
    validData: unionRootData(
      'verifyCustomerAccount',
      okWire('CurrentUser', VendureFixtures.currentUser()),
    ),
    untypedRoot: true,
  );
  checkOp(
    refreshCustomerVerificationOperation,
    name: 'refreshCustomerVerification',
    document: refreshCustomerVerificationDocument,
    apqHash: refreshCustomerVerificationApqHash,
    variables: RefreshCustomerVerificationVariablesMockData.single(),
    validData: unionRootData('refreshCustomerVerification', successWire),
    untypedRoot: true,
  );
  checkOp(
    requestPasswordResetOperation,
    name: 'requestPasswordReset',
    document: requestPasswordResetDocument,
    apqHash: requestPasswordResetApqHash,
    variables: RequestPasswordResetVariablesMockData.single(),
    validData: unionRootData('requestPasswordReset', successWire),
    untypedRoot: true,
  );
  checkOp(
    resetPasswordOperation,
    name: 'resetPassword',
    document: resetPasswordDocument,
    apqHash: resetPasswordApqHash,
    variables: ResetPasswordVariablesMockData.single(),
    validData: unionRootData(
      'resetPassword',
      okWire('CurrentUser', VendureFixtures.currentUser()),
    ),
    untypedRoot: true,
  );

  // AuthenticationResult: CurrentUser | InvalidCredentialsError | NotVerifiedError.
  ZorphyBoundaryResult<AuthenticationResult> decodeAuth(
    Map<String, Object?> w,
  ) => decodeAuthenticationResultFromGraphqlWire(w);
  expectMember<AuthenticationResultCurrentUser>(
    decodeAuth,
    okWire('CurrentUser', VendureFixtures.currentUser()),
    'AuthenticationResult.CurrentUser',
  );
  final invalid = expectMember<AuthenticationResultInvalidCredentialsError>(
    decodeAuth,
    errWire(
      'InvalidCredentialsError',
      'INVALID_CREDENTIALS_ERROR',
      extra: <String, Object?>{'authenticationError': 'bad'},
    ),
    'InvalidCredentialsError',
  );
  expectEq(invalid.invalidCredentialsError.authenticationError, 'bad');
  expectEq(
    invalid.invalidCredentialsError.errorCode,
    ErrorCode.INVALID_CREDENTIALS_ERROR,
  );
  expectEq(
    invalid.invalidCredentialsError.message,
    'msg-InvalidCredentialsError',
  );
  final notVerified = expectMember<AuthenticationResultNotVerifiedError>(
    decodeAuth,
    errWire('NotVerifiedError', 'NOT_VERIFIED_ERROR'),
    'NotVerifiedError',
  );
  expectEq(
    notVerified.notVerifiedError.errorCode,
    ErrorCode.NOT_VERIFIED_ERROR,
  );
  expectUnknownMember(decodeAuth, 'AuthenticationResult');

  // NativeAuthenticationResult adds NativeAuthStrategyError.
  ZorphyBoundaryResult<NativeAuthenticationResult> decodeNative(
    Map<String, Object?> w,
  ) => decodeNativeAuthenticationResultFromGraphqlWire(w);
  expectMember<NativeAuthenticationResultCurrentUser>(
    decodeNative,
    okWire('CurrentUser', VendureFixtures.currentUser()),
    'NativeAuthenticationResult.CurrentUser',
  );
  expectMember<NativeAuthenticationResultInvalidCredentialsError>(
    decodeNative,
    errWire(
      'InvalidCredentialsError',
      'INVALID_CREDENTIALS_ERROR',
      extra: <String, Object?>{'authenticationError': 'x'},
    ),
    'Native InvalidCredentialsError',
  );
  expectMember<NativeAuthenticationResultNotVerifiedError>(
    decodeNative,
    errWire('NotVerifiedError', 'NOT_VERIFIED_ERROR'),
    'Native NotVerifiedError',
  );
  final nativeErr =
      expectMember<NativeAuthenticationResultNativeAuthStrategyError>(
        decodeNative,
        errWire('NativeAuthStrategyError', 'NATIVE_AUTH_STRATEGY_ERROR'),
        'NativeAuthStrategyError',
      );
  expectEq(
    nativeErr.nativeAuthStrategyError.errorCode,
    ErrorCode.NATIVE_AUTH_STRATEGY_ERROR,
  );
  expectUnknownMember(decodeNative, 'NativeAuthenticationResult');

  // RegisterCustomerAccountResult.
  ZorphyBoundaryResult<RegisterCustomerAccountResult> decodeRegister(
    Map<String, Object?> w,
  ) => decodeRegisterCustomerAccountResultFromGraphqlWire(w);
  expectMember<RegisterCustomerAccountResultSuccess>(
    decodeRegister,
    successWire,
    'RegisterCustomerAccountResult.Success',
  );
  final pwValidation =
      expectMember<RegisterCustomerAccountResultPasswordValidationError>(
        decodeRegister,
        errWire(
          'PasswordValidationError',
          'PASSWORD_VALIDATION_ERROR',
          extra: <String, Object?>{'validationErrorMessage': 'min 8 chars'},
        ),
        'PasswordValidationError',
      );
  expectEq(
    pwValidation.passwordValidationError.validationErrorMessage,
    'min 8 chars',
  );
  expectMember<RegisterCustomerAccountResultMissingPasswordError>(
    decodeRegister,
    errWire('MissingPasswordError', 'MISSING_PASSWORD_ERROR'),
    'MissingPasswordError',
  );
  expectMember<RegisterCustomerAccountResultNativeAuthStrategyError>(
    decodeRegister,
    errWire('NativeAuthStrategyError', 'NATIVE_AUTH_STRATEGY_ERROR'),
    'Register NativeAuthStrategyError',
  );
  expectUnknownMember(decodeRegister, 'RegisterCustomerAccountResult');

  // VerifyCustomerAccountResult.
  ZorphyBoundaryResult<VerifyCustomerAccountResult> decodeVerify(
    Map<String, Object?> w,
  ) => decodeVerifyCustomerAccountResultFromGraphqlWire(w);
  expectMember<VerifyCustomerAccountResultCurrentUser>(
    decodeVerify,
    okWire('CurrentUser', VendureFixtures.currentUser()),
    'VerifyCustomerAccountResult.CurrentUser',
  );
  expectMember<VerifyCustomerAccountResultMissingPasswordError>(
    decodeVerify,
    errWire('MissingPasswordError', 'MISSING_PASSWORD_ERROR'),
    'Verify MissingPasswordError',
  );
  expectMember<VerifyCustomerAccountResultNativeAuthStrategyError>(
    decodeVerify,
    errWire('NativeAuthStrategyError', 'NATIVE_AUTH_STRATEGY_ERROR'),
    'Verify NativeAuthStrategyError',
  );
  expectMember<VerifyCustomerAccountResultPasswordAlreadySetError>(
    decodeVerify,
    errWire('PasswordAlreadySetError', 'PASSWORD_ALREADY_SET_ERROR'),
    'PasswordAlreadySetError',
  );
  expectMember<VerifyCustomerAccountResultPasswordValidationError>(
    decodeVerify,
    errWire(
      'PasswordValidationError',
      'PASSWORD_VALIDATION_ERROR',
      extra: <String, Object?>{'validationErrorMessage': 'weak'},
    ),
    'Verify PasswordValidationError',
  );
  expectMember<VerifyCustomerAccountResultVerificationTokenExpiredError>(
    decodeVerify,
    errWire(
      'VerificationTokenExpiredError',
      'VERIFICATION_TOKEN_EXPIRED_ERROR',
    ),
    'VerificationTokenExpiredError',
  );
  expectMember<VerifyCustomerAccountResultVerificationTokenInvalidError>(
    decodeVerify,
    errWire(
      'VerificationTokenInvalidError',
      'VERIFICATION_TOKEN_INVALID_ERROR',
    ),
    'VerificationTokenInvalidError',
  );
  expectUnknownMember(decodeVerify, 'VerifyCustomerAccountResult');

  // RefreshCustomerVerificationResult.
  ZorphyBoundaryResult<RefreshCustomerVerificationResult> decodeRefresh(
    Map<String, Object?> w,
  ) => decodeRefreshCustomerVerificationResultFromGraphqlWire(w);
  expectMember<RefreshCustomerVerificationResultSuccess>(
    decodeRefresh,
    successWire,
    'RefreshCustomerVerificationResult.Success',
  );
  expectMember<RefreshCustomerVerificationResultNativeAuthStrategyError>(
    decodeRefresh,
    errWire('NativeAuthStrategyError', 'NATIVE_AUTH_STRATEGY_ERROR'),
    'Refresh NativeAuthStrategyError',
  );
  expectUnknownMember(decodeRefresh, 'RefreshCustomerVerificationResult');

  // RequestPasswordResetResult.
  ZorphyBoundaryResult<RequestPasswordResetResult> decodeRequestReset(
    Map<String, Object?> w,
  ) => decodeRequestPasswordResetResultFromGraphqlWire(w);
  expectMember<RequestPasswordResetResultSuccess>(
    decodeRequestReset,
    successWire,
    'RequestPasswordResetResult.Success',
  );
  expectMember<RequestPasswordResetResultNativeAuthStrategyError>(
    decodeRequestReset,
    errWire('NativeAuthStrategyError', 'NATIVE_AUTH_STRATEGY_ERROR'),
    'RequestReset NativeAuthStrategyError',
  );
  expectUnknownMember(decodeRequestReset, 'RequestPasswordResetResult');

  // ResetPasswordResult.
  ZorphyBoundaryResult<ResetPasswordResult> decodeReset(
    Map<String, Object?> w,
  ) => decodeResetPasswordResultFromGraphqlWire(w);
  expectMember<ResetPasswordResultCurrentUser>(
    decodeReset,
    okWire('CurrentUser', VendureFixtures.currentUser()),
    'ResetPasswordResult.CurrentUser',
  );
  expectMember<ResetPasswordResultNativeAuthStrategyError>(
    decodeReset,
    errWire('NativeAuthStrategyError', 'NATIVE_AUTH_STRATEGY_ERROR'),
    'Reset NativeAuthStrategyError',
  );
  expectMember<ResetPasswordResultNotVerifiedError>(
    decodeReset,
    errWire('NotVerifiedError', 'NOT_VERIFIED_ERROR'),
    'Reset NotVerifiedError',
  );
  expectMember<ResetPasswordResultPasswordResetTokenExpiredError>(
    decodeReset,
    errWire(
      'PasswordResetTokenExpiredError',
      'PASSWORD_RESET_TOKEN_EXPIRED_ERROR',
    ),
    'PasswordResetTokenExpiredError',
  );
  final tokenInvalid =
      expectMember<ResetPasswordResultPasswordResetTokenInvalidError>(
        decodeReset,
        errWire(
          'PasswordResetTokenInvalidError',
          'PASSWORD_RESET_TOKEN_INVALID_ERROR',
        ),
        'PasswordResetTokenInvalidError',
      );
  expectEq(
    tokenInvalid.passwordResetTokenInvalidError.errorCode,
    ErrorCode.PASSWORD_RESET_TOKEN_INVALID_ERROR,
  );
  expectMember<ResetPasswordResultPasswordValidationError>(
    decodeReset,
    errWire(
      'PasswordValidationError',
      'PASSWORD_VALIDATION_ERROR',
      extra: <String, Object?>{'validationErrorMessage': 'weak'},
    ),
    'Reset PasswordValidationError',
  );
  expectUnknownMember(decodeReset, 'ResetPasswordResult');

  // Auth companions.
  roundTrip(CurrentUserMockData.single(), CurrentUser.fromWire, 'CurrentUser');
  roundTrip(
    CurrentUserChannelMockData.single(),
    CurrentUserChannel.fromWire,
    'CurrentUserChannel',
  );
  roundTrip(UserMockData.single(), User.fromWire, 'User');
  roundTrip(RoleMockData.single(), Role.fromWire, 'Role');
  roundTrip(
    RegisterCustomerInputMockData.single(),
    RegisterCustomerInput.fromWire,
    'RegisterCustomerInput',
  );
  roundTrip(
    NativeAuthInputMockData.single(),
    NativeAuthInput.fromWire,
    'NativeAuthInput',
  );
  expectEq(
    SuccessMockData.single(seed: 0).success,
    false,
    'the Success mock rotates its boolean by seed',
  );
  expectEq(SuccessMockData.single(seed: 1).success, true);

  // Battle-test: a dynamic strategy rides AuthenticationInput.
  final dynamicInput = AuthenticationInput.fromTrusted(
    native: NativeAuthInputMockData.single(seed: 3),
  );
  roundTrip(dynamicInput, AuthenticationInput.fromWire, 'AuthenticationInput');
  final encodedInput = AuthenticateVariables.fromTrusted(
    username: 'shopper',
    password: 'secret',
  ).toWire();
  expectEq(encodedInput['username'], 'shopper');
  expectEq(encodedInput['password'], 'secret');

  // Live: login and current user through the descriptors.
  final client = FakeVendureClient();
  final ctx = ctxOf(client);
  client.server.set(
    'login',
    okWire('CurrentUser', VendureFixtures.currentUser(seed: 4)),
  );
  final loginEnvelope = unwrapOk(
    await client.port.execute(
      loginOperation,
      variables: LoginVariables.fromTrusted(
        username: 'a@b.c',
        password: 'pw',
        rememberMe: true,
      ),
      context: ctx,
    ),
    'login via port',
  );
  // WORKAROUND(union-root-data-object-mock): https://github.com/arrrrny/zuraffa_codegen/issues/1983 — .workarounds/union-root-data-object-mock/workaround.md
  // The envelope carries the raw member map; the consumer applies the typed
  // decoder.
  final loginRoot = loginEnvelope.data?.login;
  expectTrue(
    loginRoot is Map<String, Object?>,
    'the login root is the raw member map',
  );
  final loginTyped = unwrapBoundaryOk(
    decodeAuthenticationResultFromGraphqlWire(
      loginRoot as Map<String, Object?>,
    ),
    'typed login',
  );
  switch (loginTyped) {
    case AuthenticationResultCurrentUser(:final currentUser):
      expectEq(currentUser.id, 'id-4');
    default:
      throw StateError('expected CurrentUser after login');
  }
  expectEq(client.port.sent.last.kind, 'mutation');
  expectEq(client.port.sent.last.variables['rememberMe'], true);
  client.server.set('me', VendureFixtures.currentUser(seed: 4));
  final meEnvelope = unwrapOk(
    await client.port.execute(
      getCurrentUserOperation,
      variables: const <String, Object?>{},
      context: ctx,
    ),
    'getCurrentUser via port',
  );
  expectEq(meEnvelope.data?.me?.id, 'id-4');
  expectEq(client.port.sent.last.rootField, 'me');
  return 'WORKAROUND arrrrrny/zuraffa_codegen#1983';
}

/// REQ-15 — generated customer profile and address descriptors.
Future<String?> req15CustomerProfileAndAddresses() async {
  checkOp(
    getActiveCustomerOperation,
    name: 'getActiveCustomer',
    document: getActiveCustomerDocument,
    apqHash: getActiveCustomerApqHash,
    variables: const <String, Object?>{},
    validData: GetActiveCustomerDataMockData.single().toWire(),
  );
  checkOp(
    updateCustomerOperation,
    name: 'updateCustomer',
    document: updateCustomerDocument,
    apqHash: updateCustomerApqHash,
    variables: UpdateCustomerVariablesMockData.single(),
    validData: UpdateCustomerDataMockData.single().toWire(),
  );
  checkOp(
    updateCustomerPasswordOperation,
    name: 'updateCustomerPassword',
    document: updateCustomerPasswordDocument,
    apqHash: updateCustomerPasswordApqHash,
    variables: UpdateCustomerPasswordVariablesMockData.single(),
    validData: unionRootData('updateCustomerPassword', successWire),
    untypedRoot: true,
  );
  checkOp(
    requestUpdateCustomerEmailAddressOperation,
    name: 'requestUpdateCustomerEmailAddress',
    document: requestUpdateCustomerEmailAddressDocument,
    apqHash: requestUpdateCustomerEmailAddressApqHash,
    variables: RequestUpdateCustomerEmailAddressVariablesMockData.single(),
    validData: unionRootData('requestUpdateCustomerEmailAddress', successWire),
    untypedRoot: true,
  );
  checkOp(
    updateCustomerEmailAddressOperation,
    name: 'updateCustomerEmailAddress',
    document: updateCustomerEmailAddressDocument,
    apqHash: updateCustomerEmailAddressApqHash,
    variables: UpdateCustomerEmailAddressVariablesMockData.single(),
    validData: unionRootData('updateCustomerEmailAddress', successWire),
    untypedRoot: true,
  );
  checkOp(
    createCustomerAddressOperation,
    name: 'createCustomerAddress',
    document: createCustomerAddressDocument,
    apqHash: createCustomerAddressApqHash,
    variables: CreateCustomerAddressVariablesMockData.single(),
    validData: CreateCustomerAddressDataMockData.single().toWire(),
  );
  checkOp(
    updateCustomerAddressOperation,
    name: 'updateCustomerAddress',
    document: updateCustomerAddressDocument,
    apqHash: updateCustomerAddressApqHash,
    variables: UpdateCustomerAddressVariablesMockData.single(),
    validData: UpdateCustomerAddressDataMockData.single().toWire(),
  );
  checkOp(
    deleteCustomerAddressOperation,
    name: 'deleteCustomerAddress',
    document: deleteCustomerAddressDocument,
    apqHash: deleteCustomerAddressApqHash,
    variables: DeleteCustomerAddressVariablesMockData.single(),
    // The document selects `... on Success { success }`; the generated DTO is
    // right (the facade decoder is tracked in arrrrrny/zuraffa_vendure#96).
    validData: const <String, Object?>{
      'deleteCustomerAddress': <String, Object?>{'success': true},
    },
  );

  // UpdateCustomerPasswordResult.
  ZorphyBoundaryResult<UpdateCustomerPasswordResult> decodePassword(
    Map<String, Object?> w,
  ) => decodeUpdateCustomerPasswordResultFromGraphqlWire(w);
  expectMember<UpdateCustomerPasswordResultSuccess>(
    decodePassword,
    successWire,
    'UpdateCustomerPasswordResult.Success',
  );
  final pwError =
      expectMember<UpdateCustomerPasswordResultPasswordValidationError>(
        decodePassword,
        errWire(
          'PasswordValidationError',
          'PASSWORD_VALIDATION_ERROR',
          extra: <String, Object?>{'validationErrorMessage': 'too short'},
        ),
        'UpdateCustomerPasswordResult.PasswordValidationError',
      );
  expectEq(pwError.passwordValidationError.validationErrorMessage, 'too short');
  final currentPw =
      expectMember<UpdateCustomerPasswordResultInvalidCredentialsError>(
        decodePassword,
        errWire(
          'InvalidCredentialsError',
          'INVALID_CREDENTIALS_ERROR',
          extra: <String, Object?>{
            'authenticationError': 'wrong current password',
          },
        ),
        'UpdateCustomerPasswordResult.InvalidCredentialsError',
      );
  expectEq(
    currentPw.invalidCredentialsError.authenticationError,
    'wrong current password',
  );
  expectMember<UpdateCustomerPasswordResultNativeAuthStrategyError>(
    decodePassword,
    errWire('NativeAuthStrategyError', 'NATIVE_AUTH_STRATEGY_ERROR'),
    'UpdateCustomerPassword NativeAuthStrategyError',
  );
  expectUnknownMember(decodePassword, 'UpdateCustomerPasswordResult');

  // RequestUpdateCustomerEmailAddressResult.
  ZorphyBoundaryResult<RequestUpdateCustomerEmailAddressResult>
  decodeRequestEmail(Map<String, Object?> w) =>
      decodeRequestUpdateCustomerEmailAddressResultFromGraphqlWire(w);
  expectMember<RequestUpdateCustomerEmailAddressResultSuccess>(
    decodeRequestEmail,
    successWire,
    'RequestUpdateCustomerEmailAddressResult.Success',
  );
  expectMember<
    RequestUpdateCustomerEmailAddressResultEmailAddressConflictError
  >(
    decodeRequestEmail,
    errWire('EmailAddressConflictError', 'EMAIL_ADDRESS_CONFLICT_ERROR'),
    'RequestUpdateCustomerEmailAddressResult.EmailAddressConflictError',
  );
  expectMember<RequestUpdateCustomerEmailAddressResultInvalidCredentialsError>(
    decodeRequestEmail,
    errWire(
      'InvalidCredentialsError',
      'INVALID_CREDENTIALS_ERROR',
      extra: <String, Object?>{'authenticationError': 'x'},
    ),
    'RequestUpdateCustomerEmailAddressResult.InvalidCredentialsError',
  );
  expectMember<RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError>(
    decodeRequestEmail,
    errWire('NativeAuthStrategyError', 'NATIVE_AUTH_STRATEGY_ERROR'),
    'RequestUpdateCustomerEmailAddress NativeAuthStrategyError',
  );
  expectUnknownMember(
    decodeRequestEmail,
    'RequestUpdateCustomerEmailAddressResult',
  );

  // UpdateCustomerEmailAddressResult.
  ZorphyBoundaryResult<UpdateCustomerEmailAddressResult> decodeUpdateEmail(
    Map<String, Object?> w,
  ) => decodeUpdateCustomerEmailAddressResultFromGraphqlWire(w);
  expectMember<UpdateCustomerEmailAddressResultSuccess>(
    decodeUpdateEmail,
    successWire,
    'UpdateCustomerEmailAddressResult.Success',
  );
  expectMember<
    UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
  >(
    decodeUpdateEmail,
    errWire(
      'IdentifierChangeTokenExpiredError',
      'IDENTIFIER_CHANGE_TOKEN_EXPIRED_ERROR',
    ),
    'IdentifierChangeTokenExpiredError',
  );
  expectMember<
    UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
  >(
    decodeUpdateEmail,
    errWire(
      'IdentifierChangeTokenInvalidError',
      'IDENTIFIER_CHANGE_TOKEN_INVALID_ERROR',
    ),
    'IdentifierChangeTokenInvalidError',
  );
  expectMember<UpdateCustomerEmailAddressResultNativeAuthStrategyError>(
    decodeUpdateEmail,
    errWire('NativeAuthStrategyError', 'NATIVE_AUTH_STRATEGY_ERROR'),
    'UpdateCustomerEmailAddress NativeAuthStrategyError',
  );
  expectUnknownMember(decodeUpdateEmail, 'UpdateCustomerEmailAddressResult');

  // Address inputs encode nullable fields cleanly.
  final createInput = CreateAddressInput.fromTrusted(
    countryCode: 'US',
    streetLine1: '1 Main St',
    city: 'Springfield',
  );
  final createWire = createInput.toWire();
  expectEq(createWire['countryCode'], 'US');
  expectEq(createWire['streetLine1'], '1 Main St');
  expectEq(createWire['city'], 'Springfield');
  expectTrue(
    createWire['company'] == null,
    'unset optional is null on the wire',
  );
  roundTrip(createInput, CreateAddressInput.fromWire, 'CreateAddressInput');
  roundTrip(
    UpdateAddressInput.fromTrusted(id: 'a-1', streetLine1: '2 Main St'),
    UpdateAddressInput.fromWire,
    'UpdateAddressInput',
  );
  roundTrip(
    UpdateCustomerInputMockData.single(),
    UpdateCustomerInput.fromWire,
    'UpdateCustomerInput',
  );

  // Customer companions.
  roundTrip(CustomerMockData.single(), Customer.fromWire, 'Customer');
  roundTrip(
    CustomerGroupMockData.single(),
    CustomerGroup.fromWire,
    'CustomerGroup',
  );
  roundTrip(VendureFixtures.address(seed: 1), Address.fromWire, 'Address');
  // WORKAROUND(json-scalar-object-mock): https://github.com/arrrrny/zuraffa_codegen/issues/1983 — .workarounds/json-scalar-object-mock/workaround.md
  // `HistoryEntry.data` is a non-nullable JSON scalar the mock cannot seed.
  roundTrip(
    HistoryEntry.fromTrusted(
      createdAt: DateTime.utc(2026, 1, 1),
      data: <String, Object?>{'note': 'account created'},
      id: 'history-1',
      type: HistoryEntryType.values.first,
      updatedAt: DateTime.utc(2026, 1, 2),
    ),
    HistoryEntry.fromWire,
    'HistoryEntry',
  );
  expectThrows<UnsupportedError>(
    () => HistoryEntryMockData.single(),
    'history mock refuses the JSON scalar',
  );
  expectEq(DeletionResult.NOT_DELETED.wire, 'NOT_DELETED');
  expectEq(DeletionResult.fromWire('DELETED'), DeletionResult.DELETED);
  expectThrows<ArgumentError>(() => DeletionResult.fromWire('MAYBE'));

  // Live: a NOT_DELETED deletion with its message, through the descriptor.
  final client = FakeVendureClient();
  final ctx = ctxOf(client);
  client.server.set('activeCustomer', VendureFixtures.customerWire(seed: 1));
  final activeCustomer = unwrapOk(
    await client.port.execute(
      getActiveCustomerOperation,
      variables: const <String, Object?>{},
      context: ctx,
    ),
    'getActiveCustomer via port',
  );
  expectEq(activeCustomer.data?.activeCustomer?.id, 'id-1');
  client.server.set('deleteCustomerAddress', <String, Object?>{
    'success': true,
  });
  final deleted = unwrapOk(
    await client.port.execute(
      deleteCustomerAddressOperation,
      variables: DeleteCustomerAddressVariables.fromTrusted(id: 'address-1'),
      context: ctx,
    ),
    'deleteCustomerAddress via port',
  );
  expectTrue(
    deleted.data?.deleteCustomerAddress.success ?? false,
    'the DTO reads the nested success',
  );
  expectEq(client.port.sent.last.kind, 'mutation');
  expectEq(client.port.sent.last.variables['id'], 'address-1');
  client.server.set('deleteCustomerAddress', true);
  final bareDelete = unwrapErr(
    await client.port.execute(
      deleteCustomerAddressOperation,
      variables: DeleteCustomerAddressVariables.fromTrusted(id: 'address-1'),
      context: ctx,
    ),
    'bare delete via port',
  );
  expectTrue(
    bareDelete is BoundaryViolationFailure,
    'the fake refuses a bare Boolean the document never produces',
  );
  return 'WORKAROUND arrrrrny/zuraffa_codegen#1983';
}

/// REQ-16 — generated channel, country, tax and URL endpoint descriptors.
Future<String?> req16ChannelsCountriesAndUrlEndpoints() async {
  checkOp(
    getActiveChannelOperation,
    name: 'getActiveChannel',
    document: getActiveChannelDocument,
    apqHash: getActiveChannelApqHash,
    variables: const <String, Object?>{},
    validData: GetActiveChannelDataMockData.single().toWire(),
  );
  checkOp(
    getChannelListOperation,
    name: 'getChannelList',
    document: getChannelListDocument,
    apqHash: getChannelListApqHash,
    variables: const <String, Object?>{},
    validData: GetChannelListDataMockData.single().toWire(),
  );
  checkOp(
    getAvailableCountriesOperation,
    name: 'getAvailableCountries',
    document: getAvailableCountriesDocument,
    apqHash: getAvailableCountriesApqHash,
    variables: const <String, Object?>{},
    validData: GetAvailableCountriesDataMockData.single().toWire(),
  );
  checkOp(
    getAllUrlEndpointsOperation,
    name: 'getAllUrlEndpoints',
    document: getAllUrlEndpointsDocument,
    apqHash: getAllUrlEndpointsApqHash,
    variables: const <String, Object?>{},
    validData: GetAllUrlEndpointsDataMockData.single().toWire(),
  );
  checkOp(
    getUrlEndpointOperation,
    name: 'getUrlEndpoint',
    document: getUrlEndpointDocument,
    apqHash: getUrlEndpointApqHash,
    variables: GetUrlEndpointVariablesMockData.single(),
    validData: GetUrlEndpointDataMockData.single().toWire(),
  );
  checkOp(
    updateUrlEndpointOperation,
    name: 'updateUrlEndpoint',
    document: updateUrlEndpointDocument,
    apqHash: updateUrlEndpointApqHash,
    variables: UpdateUrlEndpointVariablesMockData.single(),
    validData: UpdateUrlEndpointDataMockData.single().toWire(),
  );

  // CustomFieldConfig union: every config variant decodes distinctly.
  ZorphyBoundaryResult<CustomFieldConfig> decodeCustom(
    Map<String, Object?> w,
  ) => decodeCustomFieldConfigFromGraphqlWire(w);
  final variants = <String, Map<String, Object?>>{
    'StringCustomFieldConfig': StringCustomFieldConfigMockData.single()
        .toWire(),
    'IntCustomFieldConfig': IntCustomFieldConfigMockData.single().toWire(),
    'FloatCustomFieldConfig': FloatCustomFieldConfigMockData.single().toWire(),
    'BooleanCustomFieldConfig': BooleanCustomFieldConfigMockData.single()
        .toWire(),
    'DateTimeCustomFieldConfig': DateTimeCustomFieldConfigMockData.single()
        .toWire(),
    'LocaleStringCustomFieldConfig':
        LocaleStringCustomFieldConfigMockData.single().toWire(),
    'LocaleTextCustomFieldConfig': LocaleTextCustomFieldConfigMockData.single()
        .toWire(),
    'RelationCustomFieldConfig': RelationCustomFieldConfigMockData.single()
        .toWire(),
    'TextCustomFieldConfig': TextCustomFieldConfigMockData.single().toWire(),
  };
  final seen = <String>{};
  for (final entry in variants.entries) {
    final wire = <String, Object?>{...entry.value, '__typename': entry.key};
    final decoded = unwrapBoundaryOk(decodeCustom(wire), entry.key);
    expectTrue(
      decoded.runtimeType.toString() == 'CustomFieldConfig${entry.key}',
      '${entry.key} -> ${decoded.runtimeType}',
    );
    seen.add(decoded.runtimeType.toString());
  }
  expectEq(seen.length, 9, 'nine distinct custom field configs');
  expectUnknownMember(decodeCustom, 'CustomFieldConfig');

  // Schema/config companions.
  roundTrip(ChannelMockData.single(), Channel.fromWire, 'Channel');
  roundTrip(
    ChannelConfigMockData.single(),
    ChannelConfig.fromWire,
    'ChannelConfig',
  );
  roundTrip(
    ChannelSellerMockData.single(),
    ChannelSeller.fromWire,
    'ChannelSeller',
  );
  roundTrip(SellerMockData.single(), Seller.fromWire, 'Seller');
  roundTrip(CountryMockData.single(), Country.fromWire, 'Country');
  roundTrip(ZoneMockData.single(), Zone.fromWire, 'Zone');
  roundTrip(RegionMockData.single(), Region.fromWire, 'Region');
  roundTrip(ProvinceMockData.single(), Province.fromWire, 'Province');
  roundTrip(TaxCategoryMockData.single(), TaxCategory.fromWire, 'TaxCategory');
  roundTrip(TaxRateMockData.single(), TaxRate.fromWire, 'TaxRate');
  roundTrip(
    ConfigurableOperationMockData.single(),
    ConfigurableOperation.fromWire,
    'ConfigurableOperation',
  );
  roundTrip(ConfigArgMockData.single(), ConfigArg.fromWire, 'ConfigArg');
  roundTrip(CustomFieldMockData.single(), CustomField.fromWire, 'CustomField');
  roundTrip(UrlEndpointMockData.single(), UrlEndpoint.fromWire, 'UrlEndpoint');
  roundTrip(UrlCleanerMockData.single(), UrlCleaner.fromWire, 'UrlCleaner');
  roundTrip(UrlTemplateMockData.single(), UrlTemplate.fromWire, 'UrlTemplate');
  roundTrip(
    UpdateUrlEndpointInput.fromTrusted(urlPattern: '/p/{slug}', priority: 2),
    UpdateUrlEndpointInput.fromWire,
    'UpdateUrlEndpointInput',
  );
  roundTrip(ParserMockData.single(), Parser.fromWire, 'Parser');
  roundTrip(ErrorResultMockData.single(), ErrorResult.fromWire, 'ErrorResult');
  roundTrip(SuccessMockData.single(), Success.fromWire, 'Success');
  expectTrue(HttpPayload.values.isNotEmpty, 'HttpPayload enum values');
  expectTrue(UrlChannel.values.isNotEmpty, 'UrlChannel enum values');
  expectEq(HttpPayload.values.first.wire, HttpPayload.values.first.name);

  // Filter / sort / operator inputs.
  roundTrip(
    StringOperatorsMockData.single(),
    StringOperators.fromWire,
    'StringOperators',
  );
  roundTrip(
    NumberOperatorsMockData.single(),
    NumberOperators.fromWire,
    'NumberOperators',
  );
  roundTrip(IDOperatorsMockData.single(), IDOperators.fromWire, 'IDOperators');
  roundTrip(
    BooleanOperatorsMockData.single(),
    BooleanOperators.fromWire,
    'BooleanOperators',
  );
  roundTrip(
    DateOperatorsMockData.single(),
    DateOperators.fromWire,
    'DateOperators',
  );
  roundTrip(
    StringListOperatorsMockData.single(),
    StringListOperators.fromWire,
    'StringListOperators',
  );
  roundTrip(
    NumberListOperatorsMockData.single(),
    NumberListOperators.fromWire,
    'NumberListOperators',
  );
  roundTrip(
    IDListOperatorsMockData.single(),
    IDListOperators.fromWire,
    'IDListOperators',
  );
  roundTrip(
    BooleanListOperatorsMockData.single(),
    BooleanListOperators.fromWire,
    'BooleanListOperators',
  );
  roundTrip(
    DateListOperatorsMockData.single(),
    DateListOperators.fromWire,
    'DateListOperators',
  );
  roundTrip(
    ProductFilterParameterMockData.single(),
    ProductFilterParameter.fromWire,
    'ProductFilterParameter',
  );
  roundTrip(
    ProductSortParameterMockData.single(),
    ProductSortParameter.fromWire,
    'ProductSortParameter',
  );
  roundTrip(
    ProductListOptionsMockData.single(),
    ProductListOptions.fromWire,
    'ProductListOptions',
  );
  roundTrip(CountryListMockData.single(), CountryList.fromWire, 'CountryList');
  roundTrip(TaxRateListMockData.single(), TaxRateList.fromWire, 'TaxRateList');
  roundTrip(ChannelListMockData.single(), ChannelList.fromWire, 'ChannelList');
  expectEq(LogicalOperator.values.map((e) => e.wire).toList(), <String>[
    'AND',
    'OR',
  ], 'LogicalOperator values');

  // Battle-test: the nested zone/member translation shape on the active channel.
  final channelData = unwrapBoundaryOk(
    GetActiveChannelData.fromWire(
      GetActiveChannelDataMockData.single(seed: 1).toWire(),
    ),
    'GetActiveChannelData',
  );
  final zone = channelData.activeChannel.defaultTaxZone;
  final members = zone?.members ?? const [];
  for (final member in members) {
    for (final translation in member.translations) {
      expectTrue(translation.id.isNotEmpty, 'member translation id decoded');
    }
  }
  final shippingZone = channelData.activeChannel.defaultShippingZone;
  expectTrue(
    shippingZone == null || shippingZone.id.isNotEmpty,
    'shipping zone decoded',
  );

  // Live: channels, countries and a URL endpoint save through the descriptors.
  // The seeds are the DTO mocks' wires: exactly what each document selects.
  final client = FakeVendureClient();
  final ctx = ctxOf(client);
  final activeChannelWire = GetActiveChannelDataMockData.single().toWire();
  final activeChannelItem =
      activeChannelWire['activeChannel'] as Map<String, Object?>;
  client.server.set('activeChannel', activeChannelItem);
  final channel = unwrapOk(
    await client.port.execute(
      getActiveChannelOperation,
      variables: const <String, Object?>{},
      context: ctx,
    ),
    'getActiveChannel via port',
  );
  expectEq(channel.data?.activeChannel.id, activeChannelItem['id']);
  // The Admin API `Channel` entity has no shop-API `currencyCode`, so its wire
  // is not an answer this document can produce; the fake refuses it.
  client.server.set('activeChannel', ChannelMockData.single().toWire());
  expectTrue(
    unwrapErr(
      await client.port.execute(
        getActiveChannelOperation,
        variables: const <String, Object?>{},
        context: ctx,
      ),
      'entity channel wire refused',
    ) is BoundaryViolationFailure,
    'the fake refuses a wire missing currencyCode',
  );
  final countriesWire = GetAvailableCountriesDataMockData.single().toWire();
  final countryItems = countriesWire['availableCountries'] as List<Object?>;
  client.server.set('availableCountries', countryItems);
  final countries = unwrapOk(
    await client.port.execute(
      getAvailableCountriesOperation,
      variables: const <String, Object?>{},
      context: ctx,
    ),
    'getAvailableCountries via port',
  );
  expectEq(
    countries.data?.availableCountries.single.id,
    (countryItems.single as Map<String, Object?>)['id'],
  );
  final channelListWire = GetChannelListDataMockData.single().toWire();
  final channelsItem = channelListWire['channels'] as Map<String, Object?>;
  client.server.set('channels', channelsItem);
  final channelList = unwrapOk(
    await client.port.execute(
      getChannelListOperation,
      variables: const <String, Object?>{},
      context: ctx,
    ),
    'getChannelList via port',
  );
  expectEq(channelList.data?.channels.totalItems, channelsItem['totalItems']);
  client.server.set(
    'getAllUrlEndpoints',
    GetAllUrlEndpointsDataMockData.single().toWire()['getAllUrlEndpoints'],
  );
  final allEndpoints = unwrapOk(
    await client.port.execute(
      getAllUrlEndpointsOperation,
      variables: const <String, Object?>{},
      context: ctx,
    ),
    'getAllUrlEndpoints via port',
  );
  expectTrue(allEndpoints.data?.getAllUrlEndpoints.isNotEmpty ?? false);
  client.server.set(
    'getUrlEndpoint',
    GetUrlEndpointDataMockData.single().toWire()['getUrlEndpoint'],
  );
  final oneEndpoint = unwrapOk(
    await client.port.execute(
      getUrlEndpointOperation,
      variables: GetUrlEndpointVariables.fromTrusted(id: 'ue-1'),
      context: ctx,
    ),
    'getUrlEndpoint via port',
  );
  expectTrue(oneEndpoint.data?.getUrlEndpoint != null);
  expectEq(client.port.sent.last.variables['id'], 'ue-1');
  final savedWire = UpdateUrlEndpointDataMockData.single(seed: 2).toWire();
  final savedItem = savedWire['updateUrlEndpoint'] as Map<String, Object?>;
  client.server.set('updateUrlEndpoint', savedItem);
  final saved = unwrapOk(
    await client.port.execute(
      updateUrlEndpointOperation,
      variables: UpdateUrlEndpointVariables.fromTrusted(
        id: 'ue-2',
        input: UpdateUrlEndpointInput.fromTrusted(urlPattern: '/new'),
      ),
      context: ctx,
    ),
    'updateUrlEndpoint via port',
  );
  expectEq(saved.data?.updateUrlEndpoint.id, savedItem['id']);
  expectEq(client.port.sent.last.kind, 'mutation');
  expectEq(client.port.sent.last.rootField, 'updateUrlEndpoint');
  return null;
}
