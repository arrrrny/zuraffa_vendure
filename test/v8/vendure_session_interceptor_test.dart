import 'package:test/test.dart';
import 'package:vendure/v8.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

/// A store that counts writes, to prove a no-op capture writes nothing.
final class _CountingStore implements SecureCredentialService {
  _CountingStore({this.failDeletes = false});

  /// When true, [delete] fails as a locked keychain does.
  final bool failDeletes;

  final Map<String, String> secrets = <String, String>{};
  int writes = 0;

  @override
  Future<Result<String?, AppFailure>> read(String key) async =>
      Ok<String?, AppFailure>(secrets[key]);

  @override
  Future<Result<void, AppFailure>> write(String key, String secret) async {
    writes += 1;
    secrets[key] = secret;
    return const Ok<void, AppFailure>(null);
  }

  @override
  Future<Result<void, AppFailure>> delete(String key) async {
    if (failDeletes) {
      return Err<void, AppFailure>(
        AppFailure.unexpected(message: 'keychain locked', code: 'locked'),
      );
    }
    secrets.remove(key);
    return const Ok<void, AppFailure>(null);
  }
}

void main() {
  group('VendureSessionInterceptor', () {
    late _CountingStore store;
    late VendureSessionInterceptor interceptor;

    setUp(() {
      store = _CountingStore();
      interceptor = VendureSessionInterceptor(
        credentialStore: store,
        owner: Object(),
      );
    });

    test('S1: starts as a guest and restores a persisted token', () async {
      expect(interceptor.state.value.isAuthenticated, isFalse);

      store.secrets['vendure.authToken'] = 'persisted';
      final restored = await interceptor.restore();

      expect(restored.isOk, isTrue);
      expect(interceptor.state.value.authToken, 'persisted');
      expect(interceptor.state.value.isAuthenticated, isTrue);
    });

    test(
      'S2: captures the rotating header into the store and the signal',
      () async {
        final captured = await interceptor.capture(<String, String>{
          'vendure-auth-token': 'rotated',
        });

        expect(captured.isOk, isTrue);
        expect(store.secrets['vendure.authToken'], 'rotated');
        expect(interceptor.state.value.authToken, 'rotated');
      },
    );

    test('S3: the header key is matched case-insensitively', () async {
      await interceptor.capture(<String, String>{
        'Vendure-Auth-Token': 'cased',
      });

      expect(interceptor.state.value.authToken, 'cased');
    });

    test('S4: an unchanged token writes nothing', () async {
      await interceptor.capture(<String, String>{'vendure-auth-token': 'same'});
      await interceptor.capture(<String, String>{'vendure-auth-token': 'same'});

      expect(store.writes, 1);
    });

    test('S5: clear deletes the token and publishes guest', () async {
      await interceptor.capture(<String, String>{
        'vendure-auth-token': 'rotated',
      });

      final cleared = await interceptor.clear();

      expect(cleared.isOk, isTrue);
      expect(store.secrets.containsKey('vendure.authToken'), isFalse);
      expect(interceptor.state.value.isAuthenticated, isFalse);
    });

    test('S6: a request with a token carries the Bearer header', () async {
      await interceptor.capture(<String, String>{
        'vendure-auth-token': 'rotated',
      });
      VendureRequest? sent;
      final result = await interceptor.intercept(
        const VendureRequest(kind: VendureOperationKind.query, document: 'q'),
        ZfaContext.root(),
        (request, context) async {
          sent = request;
          return const Ok<VendureResponse, AppFailure>(VendureResponse());
        },
      );

      expect(result.isOk, isTrue);
      expect(sent!.headers['Authorization'], 'Bearer rotated');
    });

    test('S7: a response rotates the token through the chain', () async {
      final result = await interceptor.intercept(
        const VendureRequest(kind: VendureOperationKind.query, document: 'q'),
        ZfaContext.root(),
        (request, context) async => const Ok<VendureResponse, AppFailure>(
          VendureResponse(
            headers: <String, String>{'vendure-auth-token': 'from-response'},
          ),
        ),
      );

      expect(result.isOk, isTrue);
      expect(interceptor.state.value.authToken, 'from-response');
    });

    test('S9: an HTTP 401 clears the persisted and reactive session', () async {
      await interceptor.capture(<String, String>{
        'vendure-auth-token': 'stale',
      });
      expect(interceptor.state.value.isAuthenticated, isTrue);

      final result = await interceptor.intercept(
        const VendureRequest(kind: VendureOperationKind.query, document: 'q'),
        ZfaContext.root(),
        (request, context) async => Err<VendureResponse, AppFailure>(
          AppFailure.unauthenticated(message: 'not logged in', code: '401'),
        ),
      );

      expect(result.errorOrNull, isA<UnauthenticatedFailure>());
      expect(interceptor.state.value.isAuthenticated, isFalse);
      expect(store.secrets.containsKey('vendure.authToken'), isFalse);
    });

    test('S10: an UNAUTHENTICATED response clears the session '
        'and captures nothing', () async {
      await interceptor.capture(<String, String>{
        'vendure-auth-token': 'stale',
      });

      final result = await interceptor.intercept(
        const VendureRequest(kind: VendureOperationKind.query, document: 'q'),
        ZfaContext.root(),
        (request, context) async => const Ok<VendureResponse, AppFailure>(
          VendureResponse(
            errors: <VendureGraphqlError>[
              VendureGraphqlError(
                'no session',
                extensions: <String, Object?>{'code': 'UNAUTHENTICATED'},
              ),
            ],
            headers: <String, String>{'vendure-auth-token': 'revoked-rotation'},
          ),
        ),
      );

      expect(result.isOk, isTrue);
      expect(interceptor.state.value.isAuthenticated, isFalse);
      expect(store.secrets.containsKey('vendure.authToken'), isFalse);
    });

    test(
      'S11: the optional onSessionExpired hook observes the expiry',
      () async {
        final expired = <VendureSessionState>[];
        final hooked = VendureSessionInterceptor(
          credentialStore: store,
          owner: Object(),
          onSessionExpired: (session) async => expired.add(session),
        );
        await hooked.capture(<String, String>{'vendure-auth-token': 'stale'});

        await hooked.intercept(
          const VendureRequest(kind: VendureOperationKind.query, document: 'q'),
          ZfaContext.root(),
          (request, context) async => Err<VendureResponse, AppFailure>(
            AppFailure.unauthenticated(message: 'expired', code: '401'),
          ),
        );

        expect(expired.single.authToken, 'stale');
        expect(hooked.state.value.isAuthenticated, isFalse);
      },
    );

    test('S12: a network failure leaves the session intact', () async {
      await interceptor.capture(<String, String>{'vendure-auth-token': 'kept'});

      await interceptor.intercept(
        const VendureRequest(kind: VendureOperationKind.query, document: 'q'),
        ZfaContext.root(),
        (request, context) async => Err<VendureResponse, AppFailure>(
          AppFailure.network(message: 'down'),
        ),
      );

      expect(interceptor.state.value.authToken, 'kept');
      expect(store.secrets['vendure.authToken'], 'kept');
    });

    test('S13: a guest 401 does not notify the expiry hook', () async {
      final expired = <VendureSessionState>[];
      final hooked = VendureSessionInterceptor(
        credentialStore: store,
        owner: Object(),
        onSessionExpired: (session) async => expired.add(session),
      );

      final result = await hooked.intercept(
        const VendureRequest(kind: VendureOperationKind.query, document: 'q'),
        ZfaContext.root(),
        (request, context) async => Err<VendureResponse, AppFailure>(
          AppFailure.unauthenticated(message: 'login failed', code: '401'),
        ),
      );

      expect(result.errorOrNull, isA<UnauthenticatedFailure>());
      expect(expired, isEmpty);
      expect(hooked.state.value.isAuthenticated, isFalse);
    });

    test(
      'S14: a throwing expiry hook propagates its Error (not swallowed)',
      () async {
        final hooked = VendureSessionInterceptor(
          credentialStore: store,
          owner: Object(),
          onSessionExpired: (session) async => throw StateError('observer bug'),
        );
        await hooked.capture(<String, String>{'vendure-auth-token': 'stale'});

        await expectLater(
          hooked.intercept(
            const VendureRequest(
              kind: VendureOperationKind.query,
              document: 'q',
            ),
            ZfaContext.root(),
            (request, context) async => Err<VendureResponse, AppFailure>(
              AppFailure.unauthenticated(message: 'expired', code: '401'),
            ),
          ),
          throwsStateError,
        );
        expect(hooked.state.value.isAuthenticated, isFalse);
      },
    );

    test('S15: a failed delete still publishes guest', () async {
      final locked = _CountingStore(failDeletes: true);
      final hooked = VendureSessionInterceptor(
        credentialStore: locked,
        owner: Object(),
      );
      await hooked.capture(<String, String>{'vendure-auth-token': 'stale'});

      final result = await hooked.intercept(
        const VendureRequest(kind: VendureOperationKind.query, document: 'q'),
        ZfaContext.root(),
        (request, context) async => Err<VendureResponse, AppFailure>(
          AppFailure.unauthenticated(message: 'expired', code: '401'),
        ),
      );

      expect(result.errorOrNull, isA<UnauthenticatedFailure>());
      expect(hooked.state.value.isAuthenticated, isFalse);
      expect(locked.secrets['vendure.authToken'], 'stale');
    });

    test('S16: concurrent 401s notify the expiry hook once', () async {
      var calls = 0;
      final hooked = VendureSessionInterceptor(
        credentialStore: store,
        owner: Object(),
        onSessionExpired: (session) async => calls += 1,
      );
      await hooked.capture(<String, String>{'vendure-auth-token': 'stale'});

      Future<Result<VendureResponse, AppFailure>> request() => hooked.intercept(
        const VendureRequest(kind: VendureOperationKind.query, document: 'q'),
        ZfaContext.root(),
        (request, context) async {
          await Future<void>.delayed(Duration.zero);
          return Err<VendureResponse, AppFailure>(
            AppFailure.unauthenticated(message: 'expired', code: '401'),
          );
        },
      );

      final results = await Future.wait(
        <Future<Result<VendureResponse, AppFailure>>>[request(), request()],
      );

      expect(
        results.map((result) => result.errorOrNull),
        everyElement(isA<UnauthenticatedFailure>()),
      );
      expect(calls, 1);
    });

    test('S17: a token held by the bridged auth session rides as Bearer; a '
        'rotated header token and clear() mirror into it', () async {
      final session = VendureAuthSession('app-token');
      final bridged = VendureSessionInterceptor(
        credentialStore: store,
        owner: Object(),
        authSession: session,
      );
      final pipeline = ZfaPipeline<VendureRequest, VendureResponse>(
        middlewares: [bridged],
      );
      VendureRequest? sent;
      final result = await pipeline.run(
        const VendureRequest(kind: VendureOperationKind.query, document: 'q'),
        ZfaContext.root(),
        handler: (request, context) async {
          sent = request;
          return const Ok<VendureResponse, AppFailure>(
            VendureResponse(
              headers: <String, String>{'vendure-auth-token': 'srv-2'},
            ),
          );
        },
      );

      expect(result.isOk, isTrue);
      expect(sent!.headers['Authorization'], 'Bearer app-token');
      expect(session.token, 'srv-2');

      await bridged.clear();
      expect(session.token, isNull);
    });
  });

  group('VendureMemoryCredentialProvider', () {
    test('S8: reads, writes and deletes a secret', () async {
      final store = VendureMemoryCredentialProvider(<String, String>{'k': 'v'});

      expect((await store.read('k')).valueOrNull, 'v');
      await store.write('k', 'v2');
      expect((await store.read('k')).valueOrNull, 'v2');
      await store.delete('k');
      expect((await store.read('k')).valueOrNull, isNull);
    });
  });
}
