import 'dart:async';

import 'package:zuraffa_core/zuraffa_core.dart';

import '../domain/entities/types/language_code.dart';

/// Supplies a Firebase App Check token for the request [context].
///
/// The provider is async because a real App Check integration mints or
/// refreshes the token lazily; a test supplies a synchronous future.
typedef VendureAppCheckTokenProvider = Future<String?> Function(
  ZfaContext context,
);

/// Resolves the Vendure channel token for the request [context].
///
/// It runs per request, so one client serves many channels/markets
/// concurrently: a country/tenant lookup answers each call without storing
/// state on the client. Returning `null` (or an empty string) falls back to
/// [VendureConfig.channelToken].
typedef VendureChannelTokenResolver = String? Function(ZfaContext context);

/// Every wire value Vendure's `LanguageCode` enum defines.
final Set<String> _vendureLanguageCodes = <String>{
  for (final code in LanguageCode.values) code.wire,
};

final RegExp _letters = RegExp(r'^[A-Za-z]+$');
final RegExp _digits = RegExp(r'^[0-9]+$');

/// The Vendure `LanguageCode` wire value for a BCP-47 [languageTag].
///
/// Vendure's enum is not a BCP-47 set: it spells locales with underscores
/// (`pt_BR`, `zh_Hant`) and knows a fixed list of variants. The mapping is
/// deterministic:
///
/// 1. The tag is normalized (`_` becomes `-`; language lowercase, script
///    Titlecase, region uppercase).
/// 2. A script-qualified code wins when Vendure defines it
///    (`zh-Hant-TW` → `zh_Hant`, `zh-Hans-CN` → `zh_Hans`); Chinese without a
///    script infers it from the region (`zh-TW` → `zh_Hant`,
///    `zh-CN` → `zh_Hans`).
/// 3. English collapses to `en`: Vendure's English catalog is the source
///    catalog, and its `en_*` entries are spelling variants of that one
///    catalog, not separate translations (`en-US` → `en`).
/// 4. A region-qualified code wins when Vendure defines it
///    (`pt-BR` → `pt_BR`, `de-AT` → `de_AT`).
/// 5. The primary language is the fallback (`tr-TR` → `tr`).
///
/// An unknown tag whose primary language Vendure does not define falls back
/// to `en` (`xx-YY` → `en`, `no-NO` → `en`), and an empty tag maps to the
/// empty string.
String vendureLanguageCodeFor(String languageTag) {
  final normalized = _normalizeBcp47(languageTag);
  if (normalized.isEmpty) {
    return '';
  }
  final subtags = normalized.split('-');
  final language = subtags.first;
  String? script;
  String? region;
  for (final subtag in subtags.skip(1)) {
    if (script == null && subtag.length == 4 && _letters.hasMatch(subtag)) {
      script = subtag;
    } else if (region == null &&
        ((subtag.length == 2 && _letters.hasMatch(subtag)) ||
            (subtag.length == 3 && _digits.hasMatch(subtag)))) {
      region = subtag;
    }
  }
  if (language == 'zh') {
    final chineseScript = script ?? _chineseScriptForRegion(region);
    if (chineseScript == 'Hant') {
      return 'zh_Hant';
    }
    if (chineseScript == 'Hans') {
      return 'zh_Hans';
    }
  }
  if (script != null) {
    final scripted = '${language}_$script';
    if (_vendureLanguageCodes.contains(scripted)) {
      return scripted;
    }
  }
  if (language == 'en' && _vendureLanguageCodes.contains('en')) {
    return 'en';
  }
  if (region != null) {
    final regional = '${language}_$region';
    if (_vendureLanguageCodes.contains(regional)) {
      return regional;
    }
  }
  if (_vendureLanguageCodes.contains(language)) {
    return language;
  }
  // Vendure's source catalog is English; an unmapped tag must still be a
  // member of its LanguageCode enum.
  return 'en';
}

/// The script a Chinese region conventionally writes.
String? _chineseScriptForRegion(String? region) => switch (region) {
  'TW' || 'HK' || 'MO' => 'Hant',
  'CN' || 'SG' || 'MY' => 'Hans',
  _ => null,
};

/// Canonical BCP-47 casing: language lowercase, script Titlecase, region
/// uppercase, everything else lowercase; `_` normalized to `-`.
String _normalizeBcp47(String tag) {
  final parts = tag.trim().replaceAll('_', '-').split('-');
  if (parts.isEmpty || parts.first.isEmpty) {
    return '';
  }
  final buffer = StringBuffer(parts.first.toLowerCase());
  for (final part in parts.skip(1)) {
    if (part.isEmpty) {
      continue;
    }
    final String normalized;
    if (part.length == 4 && _letters.hasMatch(part)) {
      normalized = '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}';
    } else if ((part.length == 2 && _letters.hasMatch(part)) ||
        (part.length == 3 && _digits.hasMatch(part))) {
      normalized = part.toUpperCase();
    } else {
      normalized = part.toLowerCase();
    }
    buffer.write('-$normalized');
  }
  return buffer.toString();
}

/// Everything a Vendure client needs to reach one Vendure channel.
///
/// The config is a value: it holds no connection, no token and no mutable
/// state, so two configs (two channels, two markets) can be alive at once and
/// each client built from one is isolated from the other.
final class VendureConfig {
  const VendureConfig({
    required this.endpoint,
    this.channelToken,
    this.channelTokenResolver,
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
  ///
  /// It is the fallback for [channelTokenResolver]; a config with neither
  /// sends no `vendure-token` header.
  final String? channelToken;

  /// Resolves the `vendure-token` per request, so one client serves many
  /// channels/markets concurrently.
  ///
  /// A `null` (or empty) answer falls back to [channelToken].
  final VendureChannelTokenResolver? channelTokenResolver;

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
  ///
  /// The language is the Vendure `LanguageCode` for the market tag (see
  /// [vendureLanguageCodeFor]), falling back to [defaultLanguageCode] when the
  /// context carries no market.
  Uri endpointFor(ZfaContext context) {
    final base = Uri.parse(endpoint);
    final languageTag = context.market?.languageTag ?? defaultLanguageCode;
    final languageCode = languageTag == null
        ? ''
        : vendureLanguageCodeFor(languageTag);
    if (languageCode.isEmpty) {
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
