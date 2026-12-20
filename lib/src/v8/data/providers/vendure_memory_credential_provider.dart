import 'package:zuraffa_core/zuraffa_core.dart';

/// A [SecureCredentialService] held in memory: the test/dev store, and the
/// default when a module is started without a platform one.
///
/// It is the concrete provider of the credential port, so it lives under
/// `data/providers/` and is named for the port it provides.
final class VendureMemoryCredentialProvider
    implements SecureCredentialService {
  VendureMemoryCredentialProvider([Map<String, String>? seed])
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
