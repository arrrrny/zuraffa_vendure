/// vendure — the Zuraffa reimplementation of the Vendure Flutter SDK.
///
/// The GraphQL commerce seam for the Zuraffa ecosystem: the instance-scoped
/// [VendureClient] (with its channel and session interceptors) runs over
/// `zuraffa_graphql`'s [GraphqlPort] with the `zuraffa_core` kernel, and the
/// Vendure schema's entities are Zorphy v3 types decoded at the wire boundary.
///
/// ```dart
/// final module = VendureModule(
///   config: const VendureConfig(
///     endpoint: 'https://shop.example.com/shop-api',
///     channelToken: 'channel-eu',
///   ),
/// );
/// await module.start(ZfaContext.root(market: market));
/// final order = await module.client.execute(
///   GraphqlOperation<Map<String, Object?>, Object?>(
///     document: 'query { activeOrder { id } }',
///     decodeData: (data) => BoundaryOk(data['activeOrder']),
///   ),
///   context: context,
/// );
/// ```
library;

export 'v8.dart';
export 'src/domain/entities/exports.dart';
