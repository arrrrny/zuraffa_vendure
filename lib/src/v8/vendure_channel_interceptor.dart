import 'package:zuraffa_core/zuraffa_core.dart';

import 'vendure_config.dart';
import 'vendure_exchange.dart';

/// `$languageCode` as a GraphQL variable name: a `$`, the name, then a
/// character that cannot continue a name (so `$languageCodes` is NOT it).
final RegExp _declaresLanguageCode = RegExp(r'\$languageCode(?![A-Za-z0-9_])');

/// `$currencyCode` as a GraphQL variable name, same whole-name boundary.
final RegExp _declaresCurrencyCode = RegExp(r'\$currencyCode(?![A-Za-z0-9_])');

/// Injects the Vendure channel context into every request.
///
/// The source is the [ZfaContext]'s [ZfaMarketContext] (language, country,
/// currency, RTL), so one client serves 176 markets concurrently: nothing is
/// stored on the interceptor between calls and two requests under two markets
/// never see each other's headers. The channel token is resolved per request
/// ([VendureConfig.channelTokenResolver]), so those markets may also belong to
/// different Vendure channels.
///
/// It contributes:
///
/// * `vendure-token` — the channel token resolved for the request;
/// * `Accept-Language` — the market's language tag;
/// * `X-Country-Code`, `X-Currency-Code`, `X-Language-Code` — the market's
///   country, currency and Vendure `LanguageCode`;
/// * the API-key header, when a key is configured;
/// * the App Check header, when a token provider is configured;
/// * `languageCode` / `currencyCode` variables, only when the document
///   declares them, so a document that does not use them is not polluted.
final class VendureChannelInterceptor
    implements ZfaMiddleware<VendureRequest, VendureResponse> {
  const VendureChannelInterceptor({required this.config});

  /// The channel configuration this interceptor reads.
  final VendureConfig config;

  /// The channel token for [context]: the per-market resolver's answer, or the
  /// static [VendureConfig.channelToken] when it is absent/empty.
  String? channelTokenFor(ZfaContext context) {
    final resolved = config.channelTokenResolver?.call(context);
    if (resolved != null && resolved.isNotEmpty) {
      return resolved;
    }
    return config.channelToken;
  }

  /// The headers [context] contributes to a request.
  Future<Map<String, String>> headersFor(ZfaContext context) async {
    final market = context.market;
    final channelToken = channelTokenFor(context);
    final languageCode = market == null
        ? ''
        : vendureLanguageCodeFor(market.languageTag);
    final headers = <String, String>{
      if (channelToken != null && channelToken.isNotEmpty)
        'vendure-token': channelToken,
      if (market != null) ...<String, String>{
        if (market.languageTag.isNotEmpty)
          'Accept-Language': market.languageTag,
        if (market.countryCode.isNotEmpty) 'X-Country-Code': market.countryCode,
        if (market.currencyCode.isNotEmpty)
          'X-Currency-Code': market.currencyCode,
        if (languageCode.isNotEmpty) 'X-Language-Code': languageCode,
      },
      if (config.apiKey != null && config.apiKey!.isNotEmpty)
        config.apiKeyHeaderKey: config.apiKey!,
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
  /// Declaration is matched as a whole variable name (`$languageCode` followed
  /// by a non-name character), so `$languageCodes` does not count. The
  /// language is the Vendure `LanguageCode` for the market tag (see
  /// [vendureLanguageCodeFor]).
  Map<String, Object?> variablesFor(
    ZfaContext context,
    String document,
    Map<String, Object?> variables,
  ) {
    final market = context.market;
    if (market == null) {
      return variables;
    }
    final languageCode = vendureLanguageCodeFor(market.languageTag);
    return <String, Object?>{
      ...variables,
      if (_declaresLanguageCode.hasMatch(document) &&
          !variables.containsKey('languageCode') &&
          languageCode.isNotEmpty)
        'languageCode': languageCode,
      if (_declaresCurrencyCode.hasMatch(document) &&
          !variables.containsKey('currencyCode') &&
          market.currencyCode.isNotEmpty)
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
    } on Exception catch (error, stackTrace) {
      // An Exception from the App Check provider is normalized here; Error
      // subtypes propagate so provider bugs surface (issue #90).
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
