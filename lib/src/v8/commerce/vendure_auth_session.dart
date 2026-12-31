import 'dart:async';

/// The credential a commerce session carries.
///
/// Token-based Vendure auth (a native/external auth strategy minting a bearer
/// token) rotates: a token is replaced when it expires, when a refresh
/// strategy answers a new one, or when the server rejects it as
/// unauthenticated. Every reader sees the current value through [token];
/// `VendureSessionInterceptor(authSession: this)` reads [token] before every
/// request (it wins over a token captured from the `vendure-auth-token`
/// header), mirrors every captured header token into [rotate], and clears this
/// session on `VendureSessionInterceptor.clear`.
final class VendureAuthSession {
  /// Creates a session carrying [token] (or an anonymous session).
  VendureAuthSession([this._token]);

  String? _token;
  final StreamController<String?> _changes =
      StreamController<String?>.broadcast();

  /// The current bearer token, or `null` when anonymous.
  String? get token => _token;

  /// Whether a token is currently held.
  bool get isAuthenticated => _token != null;

  /// A broadcast stream of token changes (the rotated-in value included).
  Stream<String?> get changes => _changes.stream;

  /// Replaces the token and notifies [changes] listeners.
  ///
  /// Rotation is a value swap, never a mutation of the old credential: a
  /// request already in flight keeps the token it captured.
  void rotate(String? next) {
    if (identical(next, _token) || next == _token) return;
    _token = next;
    if (!_changes.isClosed) _changes.add(next);
  }

  /// Forgets the token (logout, or a rejected credential).
  void clear() => rotate(null);

  /// Closes [changes]; the session keeps its last token.
  Future<void> dispose() => _changes.close();
}
