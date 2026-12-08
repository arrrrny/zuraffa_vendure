import 'dart:async';

import 'vendure_intent.dart';
import 'vendure_transport.dart';

/// One scripted transport frame.
///
/// A frame is the smallest unit of a mock: the answer one call returns. A list
/// of frames per operation makes a sequence explicit — failure-then-success is
/// two frames, not a mode flag — so a retry assertion reads like the wire it
/// simulates.
sealed class VendureMockFrame {
  const VendureMockFrame();

  /// A successful answer carrying [data] (and, optionally, [errors] — the
  /// partial-data shape).
  factory VendureMockFrame.data(
    Map<String, Object?> data, {
    List<VendureGraphQLError> errors = const [],
  }) => _MockData(data: data, errors: errors);

  /// A transport failure with [message]; retryable unless stated otherwise.
  factory VendureMockFrame.failure(
    String message, {
    bool retryable = true,
    int? statusCode,
  }) => _MockFailure(
    message: message,
    retryable: retryable,
    statusCode: statusCode,
  );

  /// A body that is not a GraphQL envelope at all (an HTML gateway page).
  factory VendureMockFrame.malformed({
    int statusCode = 502,
    String contentType = 'text/html',
    required String bodyExcerpt,
  }) => _MockMalformed(
    statusCode: statusCode,
    contentType: contentType,
    bodyExcerpt: bodyExcerpt,
  );

  /// A frame that never completes — the in-flight request a cancellation test
  /// cancels while it is pending.
  factory VendureMockFrame.pending() => _MockPending();
}

final class _MockData extends VendureMockFrame {
  const _MockData({required this.data, this.errors = const []});

  final Map<String, Object?> data;
  final List<VendureGraphQLError> errors;
}

final class _MockFailure extends VendureMockFrame {
  const _MockFailure({
    required this.message,
    required this.retryable,
    this.statusCode,
  });

  final String message;
  final bool retryable;
  final int? statusCode;
}

final class _MockMalformed extends VendureMockFrame {
  const _MockMalformed({
    required this.statusCode,
    required this.contentType,
    required this.bodyExcerpt,
  });

  final int statusCode;
  final String contentType;
  final String bodyExcerpt;
}

final class _MockPending extends VendureMockFrame {
  const _MockPending();
}

/// The pre-built scenario a mock can be seeded with.
enum VendureMockScenario {
  /// A clean answer.
  success,

  /// `data` AND `errors` — the partial-data case.
  partialData,

  /// A body that is not a GraphQL envelope (an HTML gateway page).
  malformedGraphQL,

  /// A `__typename` outside the caller's vocabulary.
  unknownTypename,

  /// The transport fails (retryable).
  transportFailure,
}

/// A named scenario policy: which scripted behavior a mock starts with, and the
/// evidence that behavior carries.
///
/// The v8 mock-first mandate (issue #19): each adversarial wire condition is a
/// POLICY with a name, so a test says which failure it exercises instead of
/// hand-building a broken payload inline.
final class MockScenarioPolicy {
  const MockScenarioPolicy({
    required this.scenario,
    this.unknownTypename = 'MysteryType',
    this.errorMessage = 'Field unavailable',
    this.statusCode = 502,
    this.bodyExcerpt = '<html>bad gateway</html>',
  });

  /// The scenario this policy scripts.
  final VendureMockScenario scenario;

  /// The `__typename` to inject for [VendureMockScenario.unknownTypename].
  final String unknownTypename;

  /// The error message to inject for [VendureMockScenario.partialData].
  final String errorMessage;

  /// The HTTP status to report for [VendureMockScenario.malformedGraphQL].
  final int statusCode;

  /// The body excerpt to report for [VendureMockScenario.malformedGraphQL].
  final String bodyExcerpt;
}

/// A mock-first [VendureTransport]: scripted frames, recorded requests, no
/// network.
///
/// This is the transport the v8 suites drive — malformed GraphQL, cancellation,
/// retry, partial data and unknown typenames all run against it,
/// deterministically.
final class MockGraphQLOperations implements VendureTransport {
  MockGraphQLOperations({Map<String, List<VendureMockFrame>> script = const {}})
    : _script = {
        for (final entry in script.entries)
          entry.key: List<VendureMockFrame>.of(entry.value),
      };

  /// A mock seeded with one named [scenario] for [operation].
  ///
  /// [document] is recorded so a test can assert the document the data source
  /// dispatched; [data] is the payload the scenario wraps.
  factory MockGraphQLOperations.scenario(
    VendureMockScenario scenario, {
    required String operation,
    String? document,
    Map<String, Object?> data = const {},
    String unknownTypename = 'MysteryType',
    String errorMessage = 'Field unavailable',
    int statusCode = 502,
    String? bodyExcerpt,
  }) {
    final mock = MockGraphQLOperations();
    mock._documents[operation] = document ?? '';
    final policy = MockScenarioPolicy(
      scenario: scenario,
      unknownTypename: unknownTypename,
      errorMessage: errorMessage,
      statusCode: statusCode,
      bodyExcerpt: bodyExcerpt ?? '<html>bad gateway</html>',
    );
    mock._script[operation] = [
      switch (policy.scenario) {
        VendureMockScenario.success => VendureMockFrame.data(data),
        VendureMockScenario.partialData => VendureMockFrame.data(
          data,
          errors: [
            VendureGraphQLError(
              message: policy.errorMessage,
              path: const ['activeOrder', 'state'],
            ),
          ],
        ),
        VendureMockScenario.malformedGraphQL => VendureMockFrame.malformed(
          statusCode: policy.statusCode,
          bodyExcerpt: policy.bodyExcerpt,
        ),
        VendureMockScenario.unknownTypename => VendureMockFrame.data(
          _withUnknownTypename(data, policy.unknownTypename),
        ),
        VendureMockScenario.transportFailure => VendureMockFrame.failure(
          'connection reset',
          statusCode: policy.statusCode,
        ),
      },
    ];
    return mock;
  }

  final Map<String, List<VendureMockFrame>> _script;
  final Map<String, String> _documents = {};

  /// Every dispatch this mock received, in call order.
  final List<VendureIntentRecord> requests = [];

  /// Scripts [frames] for [operation], replacing any existing frames.
  MockGraphQLOperations script(
    String operation,
    List<VendureMockFrame> frames,
  ) {
    _script[operation] = List<VendureMockFrame>.of(frames);
    return this;
  }

  /// The document recorded for [operation] by the scenario factory.
  String documentFor(String operation) => _documents[operation] ?? '';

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
    final frames = _script[intent.operation];
    if (frames == null || frames.isEmpty) {
      // An unscripted operation answers an empty envelope — the shape a real
      // endpoint returns for a root field with no data, NOT a failure (the
      // 7.x in-memory double's contract).
      return const VendureRawResponse(data: {});
    }
    final frame = frames.length == 1 ? frames.first : frames.removeAt(0);
    return switch (frame) {
      _MockData(:final data, :final errors) => VendureRawResponse(
        data: data,
        errors: errors,
      ),
      _MockFailure(:final message, :final retryable, :final statusCode) =>
        throw VendureTransportException(
          message,
          isRetryable: retryable,
          statusCode: statusCode,
        ),
      _MockMalformed(
        :final statusCode,
        :final contentType,
        :final bodyExcerpt,
      ) =>
        VendureRawResponse.malformed(
          statusCode: statusCode,
          contentType: contentType,
          bodyExcerpt: bodyExcerpt,
        ),
      _MockPending() => await Completer<VendureRawResponse>().future,
    };
  }

  static Map<String, Object?> _withUnknownTypename(
    Map<String, Object?> data,
    String typename,
  ) {
    // Inject the unknown type into the first nested object, keeping the payload
    // shape a real response would have.
    final copy = Map<String, Object?>.from(data);
    for (final entry in copy.entries) {
      final value = entry.value;
      if (value is Map) {
        copy[entry.key] = {
          ...Map<String, Object?>.from(value),
          '__typename': typename,
        };
        return copy;
      }
    }
    copy['__typename'] = typename;
    return copy;
  }
}
