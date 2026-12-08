import 'dart:async';
import 'dart:math' as math;

import 'seller_key.dart';
import 'vendure_context.dart';
import 'vendure_failure.dart';
import 'vendure_intent.dart';
import 'vendure_result.dart';
import 'vendure_transport.dart';
import 'vendure_wire.dart';

/// How many transport attempts one intent may cost, and how long to wait
/// between them.
///
/// [maxAttempts] counts the FIRST attempt, so the default of 2 means "try, and
/// retry once". Only a failure the transport itself calls retryable is
/// repeated — a 4xx, a malformed body and a cancellation end the dispatch
/// immediately, because repeating them cannot change the answer.
final class VendureRetryPolicy {
  const VendureRetryPolicy({
    this.maxAttempts = 2,
    this.initialBackoff = const Duration(milliseconds: 250),
    this.backoffMultiplier = 2,
  });

  /// Total attempts, including the first.
  final int maxAttempts;

  /// The wait after the first failed attempt.
  final Duration initialBackoff;

  /// The factor applied to the wait after each further failure.
  final num backoffMultiplier;

  /// The wait after attempt number [attempt] (1-based) failed.
  Duration backoffFor(int attempt) {
    final exponent = math.max(0, attempt - 1);
    final micros =
        (initialBackoff.inMicroseconds * math.pow(backoffMultiplier, exponent))
            .round();
    return Duration(microseconds: micros);
  }

  /// The effective attempt budget — never zero, so `execute` always tries once.
  int get attempts => math.max(1, maxAttempts);
}

/// The data source's time source.
///
/// A deterministic port: tests construct `VendureClock.fixed()` and every
/// `fetchedAt` and retry sleep becomes a constant instead of wall-clock noise
/// — the "deterministic ports" half of the v8 mock-first mandate.
final class VendureClock {
  const VendureClock.fixed([this._fixedAt]) : _isSystem = false;

  const VendureClock.system() : _fixedAt = null, _isSystem = true;

  final DateTime? _fixedAt;
  final bool _isSystem;

  /// Now, as a UTC instant.
  DateTime now() => _isSystem
      ? DateTime.now().toUtc()
      : (_fixedAt?.toUtc() ??
            DateTime.fromMillisecondsSinceEpoch(0, isUtc: true));

  /// Sleeps [duration] — a no-op delay for the fixed clock, so a retry test
  /// asserts the behavior without spending the wall-clock time.
  Future<void> sleep(Duration duration) => _isSystem
      ? Future<void>.delayed(duration)
      : Future<void>.delayed(Duration.zero);
}

/// The v8 data source: one dispatch path for every transport.
///
/// `execute` is the whole point of the v8 surface (issue #19) — it takes a
/// typed [VendureIntent], runs it under a [VendureExecutionContext] (pre-flight
/// cancellation and deadline checks, a cancellation race against the in-flight
/// request, a deadline race on the remaining budget), applies the
/// [VendureRetryPolicy] to retryable transport failures only, and answers a
/// typed [VendureOutcome] whose result carries the seller, currency, schema
/// version and timestamps the SDK is not allowed to lose.
final class VendureV8DataSource {
  const VendureV8DataSource({
    required this.transport,
    this.retry = const VendureRetryPolicy(),
    this.clock = const VendureClock.system(),
  });

  /// The transport this data source drives.
  final VendureTransport transport;

  /// The retry budget applied to retryable transport failures.
  final VendureRetryPolicy retry;

  /// The time source — the system clock by default; tests pass
  /// `VendureClock.fixed()` to make `fetchedAt` and the retry backoff
  /// deterministic.
  final VendureClock clock;

  /// Executes [intent] under [context].
  ///
  /// [decode] receives the response envelope's `data` map and answers the
  /// typed value; omit it to receive the raw envelope. [knownTypenames] is the
  /// caller's `__typename` vocabulary — every typename outside it is reported
  /// on the result (`unknownTypenames`), and when [strictTypenames] is set the
  /// first one fails the dispatch instead. An EMPTY vocabulary reports every
  /// typename it sees, which is the diagnostic default.
  Future<VendureOutcome<T>> execute<T>({
    required VendureIntent intent,
    required VendureExecutionContext context,
    required SellerKey sellerKey,
    required String currency,
    required int schemaVersion,
    T Function(Map<String, Object?> wire)? decode,
    Set<String> knownTypenames = const {},
    bool strictTypenames = false,
  }) async {
    final preflight = _preflight(context);
    if (preflight != null) {
      return VendureFailed<T>(preflight);
    }

    final budget = retry.attempts;
    var attempts = 0;
    while (attempts < budget) {
      attempts++;
      final betweenAttempts = _preflight(context);
      if (betweenAttempts != null) {
        return VendureFailed<T>(betweenAttempts);
      }
      try {
        final response = await _race(transport.send(intent), context);
        return _decode<T>(
          intent: intent,
          response: response,
          sellerKey: sellerKey,
          currency: currency,
          schemaVersion: schemaVersion,
          decode: decode,
          knownTypenames: knownTypenames,
          strictTypenames: strictTypenames,
          attempts: attempts,
        );
      } on VendureCancelledException catch (error) {
        return VendureFailed<T>(VendureCancelledFailure(error.reason));
      } on VendureDeadlineExceededException catch (error) {
        return VendureFailed<T>(VendureDeadlineFailure(error.deadline));
      } on VendureTransportException catch (error) {
        final exhausted = attempts >= budget;
        if (!error.isRetryable || exhausted) {
          return VendureFailed<T>(
            VendureTransportFailure(
              message: error.message,
              cause: error.cause,
              statusCode: error.statusCode,
              isRetryable: error.isRetryable,
            ),
          );
        }
        await clock.sleep(retry.backoffFor(attempts));
      }
    }
    // Unreachable: the loop always returns on its last attempt. Kept total for
    // the analyzer rather than asserting.
    return VendureFailed<T>(
      const VendureTransportFailure(
        message: 'Retry budget exhausted',
        isRetryable: false,
      ),
    );
  }

  /// The pre-flight refusal for a cancelled scope or an expired deadline.
  VendureFailure? _preflight(VendureExecutionContext context) {
    if (context.cancellation.isCancelled) {
      return VendureCancelledFailure(context.cancellation.reason);
    }
    final deadline = context.deadline;
    if (deadline != null && deadline.isExpired) {
      return VendureDeadlineFailure(deadline);
    }
    return null;
  }

  /// Races the request against the scope's cancellation and deadline.
  Future<VendureRawResponse> _race(
    Future<VendureRawResponse> request,
    VendureExecutionContext context,
  ) {
    final cancellation = context.cancellation;
    final raced = Future.any<VendureRawResponse>([
      request,
      cancellation.whenCancelled.then<VendureRawResponse>(
        (_) => throw VendureCancelledException(cancellation.reason),
      ),
    ]);

    final deadline = context.deadline;
    if (deadline == null) {
      return raced;
    }
    final remaining = deadline.remaining;
    if (remaining <= Duration.zero) {
      return Future<VendureRawResponse>.error(
        VendureDeadlineExceededException(deadline),
      );
    }
    return raced.timeout(
      remaining,
      onTimeout: () => throw VendureDeadlineExceededException(deadline),
    );
  }

  VendureOutcome<T> _decode<T>({
    required VendureIntent intent,
    required VendureRawResponse response,
    required SellerKey sellerKey,
    required String currency,
    required int schemaVersion,
    required T Function(Map<String, Object?> wire)? decode,
    required Set<String> knownTypenames,
    required bool strictTypenames,
    required int attempts,
  }) {
    final data = response.data;
    if (!response.isWellFormed) {
      return VendureFailed<T>(
        VendureMalformedGraphQLFailure(
          detail: 'the body is not a GraphQL envelope',
          statusCode: response.statusCode,
          contentType: response.contentType,
          bodyExcerpt: response.bodyExcerpt,
        ),
      );
    }
    if (data == null) {
      if (response.hasErrors) {
        return VendureFailed<T>(
          VendureTransportFailure(
            message:
                'GraphQL errors: '
                '${response.errors.map((e) => e.message).join('; ')}',
            statusCode: response.statusCode,
            isRetryable: false,
          ),
        );
      }
      return VendureFailed<T>(
        VendureMalformedGraphQLFailure(
          detail: 'the response carried no `data` object',
          statusCode: response.statusCode,
          contentType: response.contentType,
          bodyExcerpt: response.bodyExcerpt,
        ),
      );
    }

    final unknowns = _scanTypenames(data);
    final outsideVocabulary = knownTypenames.isEmpty
        ? unknowns
        : unknowns
              .where((u) => !knownTypenames.contains(u.typename))
              .toList(growable: false);
    if (strictTypenames && outsideVocabulary.isNotEmpty) {
      final first = outsideVocabulary.first;
      return VendureFailed<T>(
        VendureUnknownTypenameFailure(
          typename: first.typename,
          path: first.path,
        ),
      );
    }

    final T value;
    if (decode == null) {
      if (data is! T) {
        return VendureFailed<T>(
          VendureBoundaryFailure([
            VendureWireViolation(
              path: '',
              expected: 'a payload readable as $T',
              actual: '${data.runtimeType}',
            ),
          ]),
        );
      }
      value = data as T;
    } else {
      try {
        value = decode(data);
      } on VendureBoundaryException catch (error) {
        return VendureFailed<T>(VendureBoundaryFailure(error.violations));
      }
    }

    return VendureOk<T>(
      VendureResult<T>(
        value: value,
        sellerKey: sellerKey,
        currency: currency,
        schemaVersion: schemaVersion,
        fetchedAt: clock.now(),
        partialErrors: response.errors,
        unknownTypenames: outsideVocabulary,
        attempts: attempts,
      ),
    );
  }

  /// Walks the payload and names every `__typename` with its JSON pointer.
  List<VendureUnknownTypename> _scanTypenames(Map<String, Object?> wire) {
    final found = <VendureUnknownTypename>[];
    void visit(Object? node, String path) {
      if (node is Map) {
        for (final entry in node.entries) {
          final key = entry.key;
          final value = entry.value;
          final childPath = '$path/$key';
          if (key == '__typename' && value is String) {
            found.add(VendureUnknownTypename(typename: value, path: childPath));
            continue;
          }
          visit(value, childPath);
        }
        return;
      }
      if (node is List) {
        for (var index = 0; index < node.length; index++) {
          visit(node[index], '$path/$index');
        }
      }
    }

    visit(wire, '');
    return List<VendureUnknownTypename>.unmodifiable(found);
  }
}
