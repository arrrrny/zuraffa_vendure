import 'dart:async';

import 'package:zuraffa_core/zuraffa_core.dart';

/// Supplies a Firebase App Check token for the request [context].
///
/// The provider is async because a real App Check integration mints or
/// refreshes the token lazily; a test supplies a synchronous future.
typedef VendureAppCheckTokenProvider = Future<String?> Function(
  ZfaContext context,
);

/// Everything a Vendure client needs to reach one Vendure channel.
///
/// The config is a value: it holds no connection, no token and no mutable
/// state, so two configs (two channels, two markets) can be alive at once and
/// each client built from one is isolated from the other.
final class VendureConfig {
  const VendureConfig({
    required this.endpoint,
    this.channelToken,
    this.apiKey,
    this.apiKeyHeaderKey = 'vendure-api-key',
    this.appCheckHeaderName = 'X-Firebase-AppCheck',
    this.appCheckTokenProvider,
    this.defaultLanguageCode,
    this.sessionStorageKey = 'vendure.authToken',
    this.timeout = const Duration(seconds: 30),
    this.wsEndpoint,
  });

  /// The shop-api endpoint (`https://shop.example.com/shop-api`).
  ///
  /// Admin API operations (the `VendureAdminRegistry`) are served on
  /// `/admin-api` with an admin credential instead, so they need a client
  /// pointed at that endpoint; see `VendureCommerce.create`'s `adminPort`.
  final String endpoint;

  /// The Vendure channel token, sent as the `vendure-token` header.
  final String? channelToken;

  /// An optional API key, sent under [apiKeyHeaderKey].
  final String? apiKey;

  /// The header the API key rides (Vendure's default is `vendure-api-key`).
  final String apiKeyHeaderKey;

  /// The header the App Check token rides.
  final String appCheckHeaderName;

  /// Mints the App Check token per request, when the app uses App Check.
  final VendureAppCheckTokenProvider? appCheckTokenProvider;

  /// The language code used when the context carries no market.
  final String? defaultLanguageCode;

  /// The [SecureCredentialService] key the rotating session token is stored
  /// under.
  final String sessionStorageKey;

  /// The per-request timeout.
  final Duration timeout;

  /// The WebSocket endpoint for subscriptions, when the channel supports them.
  final String? wsEndpoint;

  /// The endpoint for [context], with the market's language riding as the
  /// `languageCode` query parameter (Vendure reads it there as well as from the
  /// operation variables).
  Uri endpointFor(ZfaContext context) {
    final base = Uri.parse(endpoint);
    final languageCode = context.market?.languageTag ?? defaultLanguageCode;
    if (languageCode == null || languageCode.isEmpty) {
      return base;
    }
    return base.replace(
      queryParameters: <String, String>{
        ...base.queryParameters,
        'languageCode': languageCode,
      },
    );
  }
}
