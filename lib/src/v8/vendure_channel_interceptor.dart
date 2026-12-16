import 'package:zuraffa_core/zuraffa_core.dart';

import 'vendure_config.dart';
import 'vendure_exchange.dart';

/// Injects the Vendure channel context into every request.
///
/// The source is the [ZfaContext]'s [ZfaMarketContext] (language, country,
/// currency, RTL), so one client serves 176 markets concurrently: nothing is
/// stored on the interceptor between calls and two requests under two markets
/// never see each other's headers.
///
/// It contributes:
///
/// * `vendure-token` — the channel token;
/// * `Accept-Language` — the market's language tag;
/// * the API-key header, when a key is configured;
/// * the App Check header, when a token provider is configured;
/// * `languageCode` / `currencyCode` variables, only when the document
///   declares them, so a document that does not use them is not polluted.
final class VendureChannelInterceptor
    implements ZfaMiddleware<VendureRequest, VendureResponse> {
  const VendureChannelInterceptor({required this.config});

  /// The channel configuration this interceptor reads.
  final VendureConfig config;

  /// The headers [context] contributes to a request.
  Future<Map<String, String>> headersFor(ZfaContext context) async {
    final market = context.market;
    final headers = <String, String>{
      if (config.channelToken != null) 'vendure-token': config.channelToken!,
      if (market != null) 'Accept-Language': market.languageTag,
      if (config.apiKey != null) config.apiKeyHeaderKey: config.apiKey!,
    };
    final appCheck = await config.appCheckTokenProvider?.call(context);
    if (appCheck != null && appCheck.isNotEmpty) {
      headers[config.appCheckHeaderName] = appCheck;
    }
    return headers;
  }

  /// The variables [context] adds to [variables] for [document].
  ///
  /// A variable is added only when the document declares it (`$languageCode`)
  /// and the caller did not already pass one: an undeclared variable is an
  /// error on a strict server, and an explicit caller value always wins.
  Map<String, Object?> variablesFor(
    ZfaContext context,
    String document,
    Map<String, Object?> variables,
  ) {
    final market = context.market;
    if (market == null) {
      return variables;
    }
    return <String, Object?>{
      ...variables,
      if (document.contains(r'$languageCode') &&
          !variables.containsKey('languageCode'))
        'languageCode': market.languageTag,
      if (document.contains(r'$currencyCode') &&
          !variables.containsKey('currencyCode'))
        'currencyCode': market.currencyCode,
    };
  }

  @override
  Future<Result<VendureResponse, AppFailure>> intercept(
    VendureRequest input,
    ZfaContext context,
    ZfaNext<VendureRequest, VendureResponse> next,
  ) async {
    final Map<String, String> headers;
    try {
      headers = await headersFor(context);
    } catch (error, stackTrace) {
      // A throwing App Check provider must not escape the port raw: the
      // pipeline only converts aborts and AppFailures, so normalize it here.
      return Err<VendureResponse, AppFailure>(
        AppFailure.from(error, stackTrace),
      );
    }
    final enriched = input.copyWith(
      headers: headers,
      variables: variablesFor(context, input.document, input.variables),
    );
    return next(enriched, context);
  }
}
