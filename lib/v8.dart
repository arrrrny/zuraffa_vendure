/// vendure v8 — the instance-scoped GraphQL runtime over `zuraffa_core` and
/// `zuraffa_graphql`: the Vendure client, its channel and session
/// interceptors, and the [ZfaModule] that owns them.
///
/// This barrel is the ONLY import a v8 consumer needs: nothing here lives
/// behind `package:vendure/src/…`.
///
/// ```dart
/// final module = VendureModule(
///   config: const VendureConfig(
///     endpoint: 'https://shop.example.com/shop-api',
///     channelToken: 'channel-eu',
///   ),
/// );
/// await module.start(ZfaContext.root(market: marketContext));
/// final order = await module.client.execute(
///   GraphqlOperation<Map<String, Object?>, Object?>(
///     document:
///         'query ActiveOrder($languageCode: LanguageCode) { activeOrder { id } }',
///     decodeData: (data) => BoundaryOk(data['activeOrder']),
///   ),
///   context: context,
/// );
/// ```
library;

export 'src/v8/vendure_channel_interceptor.dart';
export 'src/v8/vendure_client.dart';
export 'src/v8/vendure_config.dart';
export 'src/v8/vendure_exchange.dart';
export 'src/v8/vendure_module.dart';
export 'src/v8/vendure_money.dart';
export 'src/v8/data/providers/vendure_memory_credential_provider.dart';
export 'src/v8/vendure_session_interceptor.dart';
export 'src/v8/commerce/vendure_commerce.dart';
