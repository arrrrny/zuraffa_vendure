import 'package:zuraffa_core/zuraffa_core.dart';

import 'commerce/vendure_auth_session.dart';
import 'vendure_exchange.dart';

/// The header Vendure rotates the session token on.
const String vendureAuthTokenHeader = 'vendure-auth-token';

/// Invoked when Vendure rejects the session (`UNAUTHENTICATED` / HTTP `401`).
///
/// It runs after the persisted and reactive token are cleared, so a UI can
/// react (navigate to a login screen) without racing the state change.
typedef VendureSessionExpiredCallback = Future<void> Function(
  VendureSessionState expired,
);

/// An immutable snapshot of the Vendure session.
@immutable
final class VendureSessionState {
  const VendureSessionState({this.authToken});

  /// The guest state: no token yet.
  const VendureSessionState.guest() : authToken = null;

  /// The rotating token Vendure issued, or `null` for a guest.
  final String? authToken;

  /// Whether a token is held.
  bool get isAuthenticated => authToken != null && authToken!.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VendureSessionState && other.authToken == authToken);

  @override
  int get hashCode => authToken.hashCode;

  @override
  String toString() =>
      'VendureSessionState(${isAuthenticated ? 'authenticated' : 'guest'})';
}

/// Captures Vendure's rotating `vendure-auth-token` header and replays it.
///
/// On the way in it attaches `Authorization: Bearer <token>` when a token is
/// held; on the way out it captures the response's `vendure-auth-token` into
/// the [SecureCredentialService] (Keychain/Keystore on a device, an in-memory
/// store in a test) and publishes the new state on [state], a reactive
/// [ZfaSignal] a UI can listen to. That retires a hand-rolled token manager:
/// the signal IS the session, and the credential store IS its persistence.
final class VendureSessionInterceptor
    implements ZfaMiddleware<VendureRequest, VendureResponse> {
  VendureSessionInterceptor({
    required this.credentialStore,
    required Object owner,
    this.authSession,
    this.storageKey = 'vendure.authToken',
    this.onSessionExpired,
    VendureSessionState initialState = const VendureSessionState.guest(),
  }) : state = ZfaSignal<VendureSessionState>(owner, initialState);

  /// The app-level session bridged to the wire: its token wins over the
  /// captured header token, and every captured/cleared token is mirrored into
  /// it.
  final VendureAuthSession? authSession;

  /// Where the token is persisted between launches.
  final SecureCredentialService credentialStore;

  /// The storage key the token is written under.
  final String storageKey;

  /// Observes a server-side expiry, after the session was cleared.
  final VendureSessionExpiredCallback? onSessionExpired;

  /// The reactive session state: every captured or restored token publishes
  /// here.
  final ZfaSignal<VendureSessionState> state;

  /// The token currently held, or `null`.
  ///
  /// The bridged app session's token wins; the captured header token is the
  /// fallback.
  String? get authToken => authSession?.token ?? state.value.authToken;

  /// Loads the persisted token into [state].
  ///
  /// A read failure is returned, not swallowed: a session that could not be
  /// restored is a fact the caller must see.
  Future<Result<void, AppFailure>> restore() async {
    final read = await credentialStore.read(storageKey);
    return read.map((token) {
      if (token != null && token.isNotEmpty) {
        state.value = VendureSessionState(authToken: token);
      }
    });
  }

  /// Captures the rotated token from [headers], if one arrived.
  ///
  /// It writes to the credential store first and publishes only after the
  /// write succeeded, so [state] never claims a session the device cannot
  /// restore.
  Future<Result<void, AppFailure>> capture(Map<String, String> headers) async {
    String? token;
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() == vendureAuthTokenHeader) {
        token = entry.value;
        break;
      }
    }
    if (token == null || token.isEmpty || token == authToken) {
      return const Ok<void, AppFailure>(null);
    }
    final wrote = await credentialStore.write(storageKey, token);
    if (wrote.isOk) {
      state.value = VendureSessionState(authToken: token);
      authSession?.rotate(token);
    }
    return wrote;
  }

  /// Forgets the session: deletes the persisted token and publishes guest.
  Future<Result<void, AppFailure>> clear() async {
    final deleted = await credentialStore.delete(storageKey);
    if (deleted.isOk) {
      state.value = const VendureSessionState.guest();
      authSession?.clear();
    }
    return deleted;
  }

  @override
  Future<Result<VendureResponse, AppFailure>> intercept(
    VendureRequest input,
    ZfaContext context,
    ZfaNext<VendureRequest, VendureResponse> next,
  ) async {
    final token = authToken;
    final authorized = token == null
        ? input
        : input.copyWith(headers: {'Authorization': 'Bearer $token'});
    final result = await next(authorized, context);
    final response = result.valueOrNull;
    if (response != null) {
      if (_isUnauthenticated(response)) {
        await _expireSession();
      } else {
        await capture(response.headers);
      }
    } else if (result.errorOrNull is UnauthenticatedFailure) {
      await _expireSession();
    }
    return result;
  }

  /// Whether [response] says the session is no longer valid.
  ///
  /// HTTP `401` is checked as well as the GraphQL code because a transport may
  /// hand the status through instead of turning it into a failure first.
  static bool _isUnauthenticated(VendureResponse response) =>
      response.statusCode == 401 ||
      response.errors.any((error) => error.code == 'UNAUTHENTICATED');

  /// Drops a rejected session: the persisted token, the reactive state, then
  /// the [onSessionExpired] hook.
  ///
  /// A guest `401` (a protected query without a session, or a failed login) is
  /// not an expiry: nothing is dropped and the hook stays quiet. The reactive
  /// state is published as guest BEFORE the store is awaited, so a concurrent
  /// in-flight `401` observes an already-expired session instead of notifying
  /// twice. A token the server rejected is unusable even when the store cannot
  /// delete it, so the token is never replayed from memory either way. The
  /// hook is user code and is fenced: a throwing observer must not turn the
  /// request's typed failure into a raw exception escaping [intercept].
  Future<void> _expireSession() async {
    final expired = state.value;
    if (!expired.isAuthenticated) {
      return;
    }
    state.value = const VendureSessionState.guest();
    await clear();
    try {
      await onSessionExpired?.call(expired);
    } on Exception {
      // An observer throwing an Exception must not break the request that
      // observed the expiry; Error subtypes propagate so observer bugs surface.
    }
  }
}
