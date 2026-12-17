import 'dart:async';

import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart'
    show
        GraphqlOperation,
        GraphqlOperationKind,
        GraphqlPort,
        GraphqlResponseEnvelope;

/// One request a [FakeGraphqlPort] received.
final class FakeGraphqlCall {
  const FakeGraphqlCall({
    required this.kind,
    required this.document,
    required this.variables,
    required this.rootField,
    required this.token,
  });

  /// `query`, `mutation` or `subscription`.
  final String kind;

  /// The GraphQL document sent.
  final String document;

  /// The document's variables.
  final Map<String, Object?> variables;

  /// The first root field of the document's selection set, when readable.
  final String? rootField;

  /// The bearer token the caller held at request time, when the harness wires
  /// a session.
  final String? token;

  @override
  String toString() => 'FakeGraphqlCall($kind ${rootField ?? '?'})';
}

/// A scriptable [GraphqlPort] for deterministic commerce tests.
///
/// The port records every call it receives and answers from a per-root-field
/// script, a fallback handler, or a typed failure. It never touches a network
/// socket, so a checkout/error-union/retry test is pure Dart and repeats
/// exactly. Its optional [latency] is paid on the injected [clock], so a test
/// with a virtual clock never sleeps in wall time.
final class FakeGraphqlPort implements GraphqlPort {
  /// Creates a port with an optional fallback [handler].
  FakeGraphqlPort({this.handler, this.clock, this.tokenProvider});

  /// Answers a call the script has no entry for.
  Map<String, Object?> Function(FakeGraphqlCall call)? handler;

  /// The clock [latency] is waited on; a virtual clock advances instead of
  /// sleeping.
  final ZfaClock? clock;

  /// The credential the caller holds at request time, when the harness wires
  /// one.
  final String? Function()? tokenProvider;

  /// Every call the port received, in order.
  final List<FakeGraphqlCall> sent = <FakeGraphqlCall>[];

  /// When set, every call fails with this failure (offline simulation).
  AppFailure? offlineError;

  /// An optional artificial latency the test can advance a virtual clock by.
  Duration latency = Duration.zero;

  final Map<String, List<Map<String, Object?>>> _script =
      <String, List<Map<String, Object?>>>{};
  final Map<String, List<AppFailure>> _failures = <String, List<AppFailure>>{};

  /// Queues [response] for the next call whose root field is [operation].
  void enqueue(String operation, Map<String, Object?> response) => _script
      .putIfAbsent(operation, () => <Map<String, Object?>>[])
      .add(response);

  /// Queues [error] for the next call whose root field is [operation].
  void enqueueFailure(String operation, AppFailure error) =>
      _failures.putIfAbsent(operation, () => <AppFailure>[]).add(error);

  /// Drops every queued response and failure.
  void clearScript() {
    _script.clear();
    _failures.clear();
  }

  /// How many calls named [operation] (by root field) were sent.
  int count(String operation) =>
      sent.where((call) => call.rootField == operation).length;

  @override
  Future<Result<GraphqlResponseEnvelope<TData>, AppFailure>>
  execute<TVariables, TData>(
    GraphqlOperation<TVariables, TData> operation, {
    TVariables? variables,
    required ZfaContext context,
  }) => _run(_kindName(operation.kind), operation, variables);

  @override
  Stream<Result<GraphqlResponseEnvelope<TData>, AppFailure>>
  subscribe<TVariables, TData>(
    GraphqlOperation<TVariables, TData> operation, {
    TVariables? variables,
    required ZfaContext context,
  }) async* {
    yield await _run('subscription', operation, variables);
  }

  static String _kindName(GraphqlOperationKind kind) => switch (kind) {
    GraphqlOperationKind.query => 'query',
    GraphqlOperationKind.mutation => 'mutation',
    GraphqlOperationKind.subscription => 'subscription',
  };

  Future<Result<GraphqlResponseEnvelope<TData>, AppFailure>>
  _run<TVariables, TData>(
    String kind,
    GraphqlOperation<TVariables, TData> operation,
    TVariables? variables,
  ) async {
    final encoded = operation.encode(variables);
    final rootField = rootFieldOf(operation.document);
    sent.add(
      FakeGraphqlCall(
        kind: kind,
        document: operation.document,
        variables: Map<String, Object?>.from(encoded),
        rootField: rootField,
        token: tokenProvider?.call(),
      ),
    );

    final virtualClock = clock;
    if (latency > Duration.zero) {
      if (virtualClock != null) {
        await virtualClock.sleep(latency);
      } else {
        await Future<void>.delayed(latency);
      }
    }

    final offline = offlineError;
    if (offline != null) {
      return Err<GraphqlResponseEnvelope<TData>, AppFailure>(offline);
    }

    final key = rootField ?? '';
    final failures = _failures[key];
    if (failures != null && failures.isNotEmpty) {
      return Err<GraphqlResponseEnvelope<TData>, AppFailure>(
        failures.removeAt(0),
      );
    }

    Map<String, Object?>? data;
    final queued = _script[key];
    if (queued != null && queued.isNotEmpty) {
      data = queued.removeAt(0);
    }
    final fallback = handler;
    if (data == null && fallback != null) {
      try {
        data = fallback(
          FakeGraphqlCall(
            kind: kind,
            document: operation.document,
            variables: Map<String, Object?>.from(encoded),
            rootField: rootField,
            token: tokenProvider?.call(),
          ),
        );
      } on AppFailure catch (failure) {
        return Err<GraphqlResponseEnvelope<TData>, AppFailure>(failure);
      }
    }
    if (data == null) {
      return Err<GraphqlResponseEnvelope<TData>, AppFailure>(
        AppFailure.notFound(
          message:
              'FakeGraphqlPort has no script for '
              '${key.isEmpty ? 'the document' : key}',
          code: 'vendure.fake_unscripted',
        ),
      );
    }

    try {
      final decoded = operation.decodeData(Map<String, Object?>.from(data));
      switch (decoded) {
        case BoundaryOk<TData>(:final value):
          return Ok<GraphqlResponseEnvelope<TData>, AppFailure>(
            GraphqlResponseEnvelope<TData>(data: value),
          );
        case BoundaryErr<TData>(:final violations, :final targetType):
          return Err<GraphqlResponseEnvelope<TData>, AppFailure>(
            AppFailure.boundaryViolation(
              message:
                  'Fake payload did not decode to $targetType '
                  '(${violations.length} field violations)',
              violations: violations,
            ),
          );
      }
    } on AppFailure catch (failure) {
      return Err<GraphqlResponseEnvelope<TData>, AppFailure>(failure);
    } on Object catch (error) {
      return Err<GraphqlResponseEnvelope<TData>, AppFailure>(
        AppFailure.unexpected(
          message: 'Fake payload could not be decoded: $error',
          code: 'vendure.boundary',
        ),
      );
    }
  }
}

/// The first root field of [document]'s selection set, or `null`.
///
/// Skips fragment definitions and variable definitions, so a document that
/// composes fragments (`orderFragment + 'query …'`) still resolves to the
/// operation's own root field. This is the harness's scripting key: tests seed
/// answers by root field, exactly as the in-memory server serves them.
String? rootFieldOf(String document) {
  var i = 0;
  final length = document.length;

  bool isNameStart(int c) =>
      (c >= 0x41 && c <= 0x5A) || (c >= 0x61 && c <= 0x7A) || c == 0x5F;
  bool isNamePart(int c) => isNameStart(c) || (c >= 0x30 && c <= 0x39);

  void skipIgnored() {
    while (i < length) {
      final c = document.codeUnitAt(i);
      if (c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D || c == 0x2C) {
        i++;
        continue;
      }
      if (c == 0x23) {
        while (i < length && document.codeUnitAt(i) != 0x0A) {
          i++;
        }
        continue;
      }
      break;
    }
  }

  String? name() {
    skipIgnored();
    if (i >= length || !isNameStart(document.codeUnitAt(i))) {
      return null;
    }
    final start = i;
    i++;
    while (i < length && isNamePart(document.codeUnitAt(i))) {
      i++;
    }
    return document.substring(start, i);
  }

  void skipBraced() {
    while (i < length && document.codeUnitAt(i) != 0x7B) {
      i++;
    }
    if (i >= length) {
      return;
    }
    var depth = 0;
    while (i < length) {
      final c = document.codeUnitAt(i);
      if (c == 0x7B) {
        depth++;
      } else if (c == 0x7D) {
        depth--;
        if (depth == 0) {
          i++;
          return;
        }
      }
      i++;
    }
  }

  void skipParens() {
    while (i < length && document.codeUnitAt(i) != 0x28) {
      i++;
    }
    if (i >= length) {
      return;
    }
    var depth = 0;
    while (i < length) {
      final c = document.codeUnitAt(i);
      if (c == 0x28) {
        depth++;
      } else if (c == 0x29) {
        depth--;
        if (depth == 0) {
          i++;
          return;
        }
      }
      i++;
    }
  }

  while (true) {
    skipIgnored();
    if (i >= length) {
      return null;
    }
    if (document.codeUnitAt(i) == 0x7B) {
      i++;
      return name();
    }
    final word = name();
    if (word == null) {
      i++;
      continue;
    }
    if (word == 'fragment') {
      skipBraced();
      continue;
    }
    if (word == 'query' || word == 'mutation' || word == 'subscription') {
      while (i < length) {
        skipIgnored();
        if (i >= length) {
          return null;
        }
        final c = document.codeUnitAt(i);
        if (c == 0x7B) {
          i++;
          return name();
        }
        if (c == 0x28) {
          skipParens();
          continue;
        }
        i++;
      }
      return null;
    }
  }
}
