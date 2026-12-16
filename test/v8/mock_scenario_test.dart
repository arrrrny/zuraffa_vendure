import 'package:test/test.dart';
import 'package:vendure/vendure.dart';

/// Acceptance criterion 3 of issue #19: mock-first tests cover malformed
/// GraphQL, cancellation, retry, partial data, and unknown typename behavior.
///
/// Every scenario rides `MockGraphQLOperations` — a deterministic
/// [VendureTransport] — so the behavior is asserted without a server, a
/// socket or a real clock.
void main() {
  const seller = SellerKey(channelId: 'ch-eu', sellerId: 'sportzone');

  VendureQueryIntent intent([String operation = 'activeOrder']) =>
      VendureQueryIntent(
        operation: operation,
        document: 'query ActiveOrder { activeOrder { id currencyCode } }',
        variables: const {},
      );

  VendureV8DataSource dataSource(
    VendureTransport transport, {
    VendureRetryPolicy retry = const VendureRetryPolicy(),
    VendureClock clock = const VendureClock.fixed(),
  }) => VendureV8DataSource(transport: transport, retry: retry, clock: clock);

  Future<VendureOutcome<Map<String, Object?>>> run(
    VendureV8DataSource source, {
    VendureExecutionContext? context,
  }) => source.execute<Map<String, Object?>>(
    intent: intent(),
    context: context ?? VendureExecutionContext.root(),
    sellerKey: seller,
    currency: 'EUR',
    schemaVersion: canonicalSchemaVersion,
    decode: (wire) => wire,
  );

  group('v8 mock scenarios — malformed GraphQL', () {
    test('M1: an HTML error page surfaces as a named malformed-GraphQL failure with its body excerpt', () async {
      final transport = MockGraphQLOperations.scenario(
        VendureMockScenario.malformedGraphQL,
        document: intent().document,
        operation: 'activeOrder',
        statusCode: 502,
        bodyExcerpt: '<html>bad gateway</html>',
      );

      final outcome = await run(dataSource(transport));
      final failed = outcome as VendureFailed<Map<String, Object?>>;
      final failure = failed.failure as VendureMalformedGraphQLFailure;

      expect(failure.statusCode, 502);
      expect(failure.bodyExcerpt, contains('bad gateway'));
      expect(failure.isRetryable, isFalse);
    });

    test('M2: a GraphQL payload whose data is not a map is malformed, never a cast error', () async {
      final transport = MockGraphQLOperations.scenario(
        VendureMockScenario.malformedGraphQL,
        document: intent().document,
        operation: 'activeOrder',
        bodyExcerpt: '{"data":"not-a-map"}',
      );

      final outcome = await run(dataSource(transport));
      expect(outcome, isA<VendureFailed<Map<String, Object?>>>());
      expect(
        (outcome as VendureFailed<Map<String, Object?>>).failure,
        isA<VendureMalformedGraphQLFailure>(),
      );
    });

    test('M13: an errors-only envelope quotes the GraphQL errors instead of calling the body malformed', () async {
      final transport = _ErrorsOnlyTransport(const [
        VendureGraphQLError(message: 'Cannot query field "nope"'),
        VendureGraphQLError(message: 'Field "price" is required'),
      ]);

      final outcome = await run(dataSource(transport));
      final failed = outcome as VendureFailed<Map<String, Object?>>;
      final failure = failed.failure as VendureTransportFailure;

      expect(failure.message, contains('Cannot query field "nope"'));
      expect(failure.message, contains('Field "price" is required'));
      expect(failure.isRetryable, isFalse);
      expect(transport.requests, hasLength(1));
    });
  });

  group('v8 mock scenarios — partial data', () {
    test('M3: a response carrying data AND errors is a partial result, not a throw', () async {
      final transport = MockGraphQLOperations.scenario(
        VendureMockScenario.partialData,
        document: intent().document,
        operation: 'activeOrder',
        data: const {
          'activeOrder': {'id': 'o1', 'currencyCode': 'EUR'},
        },
      );

      final outcome = await run(dataSource(transport));
      final ok = outcome as VendureOk<Map<String, Object?>>;

      expect(ok.result.isPartial, isTrue);
      expect(ok.result.partialErrors.single.message, 'Field unavailable');
      expect(ok.result.partialErrors.single.path, ['activeOrder', 'state']);
      expect(ok.result.value['activeOrder'], isA<Map<Object?, Object?>>());
    });
  });

  group('v8 mock scenarios — unknown typename', () {
    test('M4: an unknown __typename is collected with its path, not thrown at the union dispatcher', () async {
      final transport = MockGraphQLOperations.scenario(
        VendureMockScenario.unknownTypename,
        document: intent().document,
        operation: 'activeOrder',
        data: const {
          'activeOrder': {'id': 'o1', '__typename': 'MysteryOrder'},
        },
        unknownTypename: 'MysteryOrder',
      );

      final outcome = await run(dataSource(transport));
      final ok = outcome as VendureOk<Map<String, Object?>>;

      expect(ok.result.unknownTypenames.single.typename, 'MysteryOrder');
      expect(ok.result.unknownTypenames.single.path, '/activeOrder/__typename');
      expect(ok.result.isPartial, isFalse);
    });

    test(
      'M5: strictTypenames turns an unknown typename into a named failure',
      () async {
        final transport = MockGraphQLOperations.scenario(
          VendureMockScenario.unknownTypename,
          document: intent().document,
          operation: 'activeOrder',
          data: const {
            'activeOrder': {'id': 'o1', '__typename': 'MysteryOrder'},
          },
          unknownTypename: 'MysteryOrder',
        );

        final outcome = await dataSource(transport)
            .execute<Map<String, Object?>>(
              intent: intent(),
              context: VendureExecutionContext.root(),
              sellerKey: seller,
              currency: 'EUR',
              schemaVersion: canonicalSchemaVersion,
              decode: (wire) => wire,
              knownTypenames: const {'Order'},
              strictTypenames: true,
            );

        final failed = outcome as VendureFailed<Map<String, Object?>>;
        final failure = failed.failure as VendureUnknownTypenameFailure;
        expect(failure.typename, 'MysteryOrder');
        expect(failure.path, '/activeOrder/__typename');
      },
    );
  });

  group('v8 mock scenarios — retry', () {
    test('M6: a retryable transport failure is retried and the second attempt wins', () async {
      final transport = MockGraphQLOperations()
        ..script('activeOrder', [
          VendureMockFrame.failure('connection reset', retryable: true),
          VendureMockFrame.data(const {
            'activeOrder': {'id': 'o1'},
          }),
        ]);

      final outcome = await run(dataSource(transport));
      final ok = outcome as VendureOk<Map<String, Object?>>;

      expect(ok.result.attempts, 2);
      expect(transport.requests, hasLength(2));
    });

    test('M7: a non-retryable failure stops at the first attempt', () async {
      final transport = MockGraphQLOperations()
        ..script('activeOrder', [
          VendureMockFrame.failure('400 bad request', retryable: false),
        ]);

      final outcome = await run(dataSource(transport));
      final failed = outcome as VendureFailed<Map<String, Object?>>;

      expect(failed.failure, isA<VendureTransportFailure>());
      expect(failed.failure.isRetryable, isFalse);
      expect(transport.requests, hasLength(1));
    });

    test('M8: the retry budget is finite — two attempts exhaust the default policy', () async {
      final transport = MockGraphQLOperations()
        ..script('activeOrder', [
          VendureMockFrame.failure('reset', retryable: true),
          VendureMockFrame.failure('reset', retryable: true),
          VendureMockFrame.data(const {
            'activeOrder': {'id': 'o1'},
          }),
        ]);

      final outcome = await run(dataSource(transport));
      expect(outcome, isA<VendureFailed<Map<String, Object?>>>());
      expect(transport.requests, hasLength(2));
    });
  });

  group('v8 data-source defaults', () {
    test('M12: a data source built without a clock reads real time and actually waits out the backoff', () async {
      final transport = MockGraphQLOperations()
        ..script('activeOrder', [
          VendureMockFrame.failure('connection reset', retryable: true),
          VendureMockFrame.data(const {
            'activeOrder': {'id': 'o1'},
          }),
        ]);
      final source = VendureV8DataSource(transport: transport);

      final before = DateTime.now().toUtc();
      final outcome = await run(source);
      final after = DateTime.now().toUtc();

      final ok = outcome as VendureOk<Map<String, Object?>>;
      expect(
        ok.result.fetchedAt.year,
        greaterThan(2000),
        reason: 'the default clock is the system clock, not the 1970 epoch',
      );
      expect(ok.result.fetchedAt.isBefore(before), isFalse);
      expect(ok.result.fetchedAt.isAfter(after), isFalse);
      expect(
        after.difference(before),
        greaterThanOrEqualTo(const Duration(milliseconds: 200)),
        reason: 'the default 250 ms backoff is waited, not collapsed to zero',
      );
      expect(ok.result.attempts, 2);
    });
  });

  group('v8 decode-less dispatch', () {
    test('M14: a decode-less execute with a mismatched T answers a boundary failure, never a raw _TypeError', () async {
      final transport = MockGraphQLOperations()
        ..script('activeOrder', [
          VendureMockFrame.data(const {
            'activeOrder': {'id': 'o1'},
          }),
        ]);

      final outcome = await dataSource(transport).execute<String>(
        intent: intent(),
        context: VendureExecutionContext.root(),
        sellerKey: seller,
        currency: 'EUR',
        schemaVersion: canonicalSchemaVersion,
      );

      final failed = outcome as VendureFailed<String>;
      final failure = failed.failure as VendureBoundaryFailure;
      expect(failure.violations.single.path, '');
      expect(failure.violations.single.expected, contains('String'));
    });
  });

  group('v8 execution context — deadline hierarchy', () {
    test(
      'M15: a child span can only tighten the parent deadline, never extend it',
      () {
        final parent = VendureExecutionContext.root(
          deadline: VendureDeadline.after(const Duration(seconds: 30)),
        );

        final wider = parent.childSpan(timeout: const Duration(days: 1));
        expect(wider.deadline!.expiresAt, parent.deadline!.expiresAt);

        final nearer = parent.childSpan(
          timeout: const Duration(milliseconds: 1),
        );
        expect(
          nearer.deadline!.expiresAt.isBefore(parent.deadline!.expiresAt),
          isTrue,
        );

        expect(
          parent.childSpan().deadline!.expiresAt,
          parent.deadline!.expiresAt,
        );

        final bounded = VendureExecutionContext.root().childSpan(
          timeout: const Duration(seconds: 5),
        );
        expect(bounded.deadline, isNotNull);
      },
    );
  });

  group('v8 mock scenarios — cancellation and deadline', () {
    test('M9: a cancelled context never reaches the transport', () async {
      final transport = MockGraphQLOperations.scenario(
        VendureMockScenario.success,
        document: intent().document,
        operation: 'activeOrder',
        data: const {
          'activeOrder': {'id': 'o1'},
        },
      );
      final cancellation = VendureCancellationToken()..cancel('operator');
      final context = VendureExecutionContext.root(cancellation: cancellation);

      final outcome = await run(dataSource(transport), context: context);

      expect(outcome, isA<VendureFailed<Map<String, Object?>>>());
      expect(
        (outcome as VendureFailed<Map<String, Object?>>).failure,
        isA<VendureCancelledFailure>(),
      );
      expect(transport.requests, isEmpty);
    });

    test('M10: cancellation while the transport is in flight resolves cancelled, not a late value', () async {
      final transport = MockGraphQLOperations()
        ..script('activeOrder', [VendureMockFrame.pending()]);
      final cancellation = VendureCancellationToken();
      final context = VendureExecutionContext.root(cancellation: cancellation);

      final pending = run(dataSource(transport), context: context);
      await Future<void>.delayed(Duration.zero);
      cancellation.cancel('user navigated away');

      final outcome = await pending;
      final failed = outcome as VendureFailed<Map<String, Object?>>;
      expect(failed.failure, isA<VendureCancelledFailure>());
      expect(failed.failure.message, contains('user navigated away'));
    });

    test(
      'M11: an expired deadline fails before the transport is called',
      () async {
        final transport = MockGraphQLOperations.scenario(
          VendureMockScenario.success,
          document: intent().document,
          operation: 'activeOrder',
          data: const {
            'activeOrder': {'id': 'o1'},
          },
        );
        final context = VendureExecutionContext.root(
          deadline: VendureDeadline.after(const Duration(milliseconds: -1)),
        );

        final outcome = await run(dataSource(transport), context: context);
        final failed = outcome as VendureFailed<Map<String, Object?>>;

        expect(failed.failure, isA<VendureDeadlineFailure>());
        expect(transport.requests, isEmpty);
      },
    );
  });
}

/// The ordinary Vendure rejection: an envelope carrying `errors` and no `data`
/// key at all. The mock harness scripts frames WITH data, so this one shape is
/// written out here rather than widening the public mock surface.
final class _ErrorsOnlyTransport implements VendureTransport {
  _ErrorsOnlyTransport(this.errors);

  final List<VendureGraphQLError> errors;
  final List<VendureIntentRecord> requests = [];

  @override
  Future<VendureRawResponse> send(VendureIntent intent) async {
    requests.add(
      VendureIntentRecord(
        operation: intent.operation,
        document: intent.document,
        kind: intent.kind,
        variables: intent.variables,
      ),
    );
    return VendureRawResponse(errors: errors);
  }
}
