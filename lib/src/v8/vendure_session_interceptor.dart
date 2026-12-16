import 'package:meta/meta.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

import 'vendure_exchange.dart';

/// The header Vendure rotates the session token on.
const String vendureAuthTokenHeader = 'vendure-auth-token';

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
    this.storageKey = 'vendure.authToken',
    VendureSessionState initialState = const VendureSessionState.guest(),
  }) : state = ZfaSignal<VendureSessionState>(owner, initialState);

  /// Where the token is persisted between launches.
  final SecureCredentialService credentialStore;

  /// The storage key the token is written under.
  final String storageKey;

  /// The reactive session state: every captured or restored token publishes
  /// here.
  final ZfaSignal<VendureSessionState> state;

  /// The token currently held, or `null`.
  String? get authToken => state.value.authToken;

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
    }
    return wrote;
  }

  /// Forgets the session: deletes the persisted token and publishes guest.
  Future<Result<void, AppFailure>> clear() async {
    final deleted = await credentialStore.delete(storageKey);
    if (deleted.isOk) {
      state.value = const VendureSessionState.guest();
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
      await capture(response.headers);
    }
    return result;
  }
}

/// A [SecureCredentialService] held in memory: the test/dev store, and the
/// default when a module is started without a platform one.
final class VendureMemoryCredentialStore implements SecureCredentialService {
  VendureMemoryCredentialStore([Map<String, String>? seed])
    : _secrets = <String, String>{...?seed};

  final Map<String, String> _secrets;

  @override
  Future<Result<String?, AppFailure>> read(String key) async =>
      Ok<String?, AppFailure>(_secrets[key]);

  @override
  Future<Result<void, AppFailure>> write(String key, String secret) async {
    _secrets[key] = secret;
    return const Ok<void, AppFailure>(null);
  }

  @override
  Future<Result<void, AppFailure>> delete(String key) async {
    _secrets.remove(key);
    return const Ok<void, AppFailure>(null);
  }
}
