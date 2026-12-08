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
      expect(ok.result.value['activeOrder'], isA<Map>());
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
