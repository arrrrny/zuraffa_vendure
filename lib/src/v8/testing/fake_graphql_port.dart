import 'dart:async';

import '../vendure_intent.dart';
import '../vendure_transport.dart';

/// A scriptable [VendureTransport] for deterministic commerce tests.
///
/// The port records every intent it receives and answers from a per-operation
/// script, a fallback handler, or a transport failure. It never touches a
/// network socket, so a checkout/error-union/retry test is pure Dart and
/// repeats exactly.
final class FakeGraphqlPort implements VendureTransport {
  /// Creates a port with an optional fallback [handler].
  FakeGraphqlPort({this.handler});

  /// Answers an intent the script has no entry for.
  VendureRawResponse Function(VendureIntent intent)? handler;

  /// Every intent the port received, in order.
  final List<VendureIntent> sent = <VendureIntent>[];

  /// When set, every send fails with this exception (offline simulation).
  VendureTransportException? offlineError;

  /// An optional artificial latency the test can advance a virtual clock by.
  Duration latency = Duration.zero;

  final Map<String, List<VendureRawResponse>> _script =
      <String, List<VendureRawResponse>>{};
  final Map<String, List<VendureTransportException>> _failures =
      <String, List<VendureTransportException>>{};

  /// Queues [response] for the next [operation] send.
  void enqueue(String operation, VendureRawResponse response) => _script
      .putIfAbsent(operation, () => <VendureRawResponse>[])
      .add(response);

  /// Queues [error] for the next [operation] send.
  void enqueueFailure(String operation, VendureTransportException error) =>
      _failures
          .putIfAbsent(operation, () => <VendureTransportException>[])
          .add(error);

  /// Drops every queued response and failure.
  void clearScript() {
    _script.clear();
    _failures.clear();
  }

  /// How many intents named [operation] were sent.
  int count(String operation) =>
      sent.where((intent) => intent.operation == operation).length;

  @override
  Future<VendureRawResponse> send(VendureIntent intent) async {
    sent.add(intent);
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    final offline = offlineError;
    if (offline != null) throw offline;
    final failures = _failures[intent.operation];
    if (failures != null && failures.isNotEmpty) {
      throw failures.removeAt(0);
    }
    final queued = _script[intent.operation];
    if (queued != null && queued.isNotEmpty) {
      return queued.removeAt(0);
    }
    final fallback = handler;
    if (fallback != null) return fallback(intent);
    return const VendureRawResponse.malformed(
      statusCode: 404,
      bodyExcerpt: 'FakeGraphqlPort has no script for the operation',
    );
  }
}
