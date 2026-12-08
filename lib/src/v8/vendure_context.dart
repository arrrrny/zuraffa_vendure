import 'dart:async';

/// The v8 execution context: a cooperative cancellation signal, an advisory
/// deadline, and immutable correlation baggage.
///
/// This is the SDK's twin of zuraffa v8's `ZfaContext` (`package:zuraffa`):
/// the same three coordination fields, the same cooperative semantics — a
/// cancellation is observed at the SDK's own checkpoints and raced against the
/// in-flight transport request, and a deadline is advisory (`isExpired` is
/// checked between attempts) with the remaining time enforced on the request.
///
/// The SDK carries its own bean rather than importing `ZfaContext` because the
/// package's entity layer is still on zorphy 2 (`zuraffa` 8.0.0-dev.1 requires
/// zorphy 3). `VendureExecutionContext.fromZfaSource` is the one-line bridge a
/// zuraffa-8 consumer writes until the entity-layer migration lands — see
/// `MIGRATION-V8.md`.
final class VendureExecutionContext {
  const VendureExecutionContext._({
    required this.cancellation,
    required this.deadline,
    required this.baggage,
  });

  /// A fresh root context with a live (never-cancelled) token and no deadline.
  factory VendureExecutionContext.root({
    VendureCancellationToken? cancellation,
    VendureDeadline? deadline,
    Map<String, String> baggage = const {},
  }) => VendureExecutionContext._(
    cancellation: cancellation ?? VendureCancellationToken(),
    deadline: deadline,
    baggage: Map<String, String>.unmodifiable(baggage),
  );

  /// The non-cancelling system context — work run under it outlives any request
  /// scope. It is a stable, immutable singleton (the `ZfaContext.background`
  /// twin).
  static final VendureExecutionContext background = VendureExecutionContext._(
    cancellation: VendureCancellationToken.system(),
    deadline: null,
    baggage: const {},
  );

  /// Cooperative cancellation signal for this scope.
  final VendureCancellationToken cancellation;

  /// The absolute expiry for this scope, or `null` when unbounded.
  final VendureDeadline? deadline;

  /// Immutable key/value correlation carried across the causal chain.
  final Map<String, String> baggage;

  /// A child scope: [timeout] asks for at most that much time from now, and
  /// [baggage] merges over the parent's (it never replaces it wholesale).
  ///
  /// The child deadline is the EARLIER of the parent's and the requested
  /// timeout — a timeout can only tighten the parent's budget, never extend
  /// it, so a child never outlives the scope that owns it.
  VendureExecutionContext childSpan({
    Duration? timeout,
    Map<String, String>? baggage,
  }) => VendureExecutionContext._(
    cancellation: cancellation,
    deadline: _tighten(deadline, timeout),
    baggage: Map<String, String>.unmodifiable({...this.baggage, ...?baggage}),
  );

  /// The child deadline: [parent]'s, unless [timeout] asks for a nearer one.
  static VendureDeadline? _tighten(VendureDeadline? parent, Duration? timeout) {
    if (timeout == null) {
      return parent;
    }
    final requested = VendureDeadline.after(timeout);
    if (parent == null) {
      return requested;
    }
    return requested.expiresAt.isBefore(parent.expiresAt) ? requested : parent;
  }

  @override
  String toString() =>
      'VendureExecutionContext(cancelled: ${cancellation.isCancelled}, '
      'deadline: ${deadline?.expiresAt.toIso8601String()})';
}

/// A cooperative cancellation signal.
///
/// Work observes it at its own checkpoints ([throwIfCancelled]) and races it
/// against an in-flight request ([whenCancelled]); nothing is killed forcibly.
/// The `ZfaContext.cancellation` / `CancellationToken` twin.
final class VendureCancellationToken {
  /// A live token that cancels when [cancel] is called.
  VendureCancellationToken() : _system = false;

  VendureCancellationToken._system() : _system = true;

  /// A token that never cancels — the system/background scope.
  factory VendureCancellationToken.system() =>
      VendureCancellationToken._system();

  /// A token that is already cancelled, for the pre-flight path.
  factory VendureCancellationToken.cancelled([String? reason]) =>
      VendureCancellationToken()..cancel(reason);

  final bool _system;
  final Completer<void> _cancelled = Completer<void>();

  /// A future that never completes — the system token's `whenCancelled`.
  static final Completer<void> _never = Completer<void>();
  String? _reason;

  /// Whether cancellation has been requested.
  bool get isCancelled => !_system && _cancelled.isCompleted;

  /// Alias kept for call-site readability (`isCancellationRequested` reads
  /// better at a boundary check).
  bool get isCancellationRequested => isCancelled;

  /// The reason the caller supplied, when there was one.
  String? get reason => _reason;

  /// Requests cancellation. Idempotent: the first reason wins and later calls
  /// are no-ops, so a second canceller cannot overwrite the diagnosis.
  void cancel([String? reason]) {
    if (_system || _cancelled.isCompleted) {
      return;
    }
    _reason = reason;
    _cancelled.complete();
  }

  /// Throws [VendureCancelledException] when cancellation has been requested —
  /// the explicit checkpoint a loop calls between units of work.
  void throwIfCancelled() {
    if (isCancelled) {
      throw VendureCancelledException(_reason);
    }
  }

  /// Completes when cancellation is requested (never, for the system token).
  Future<void> get whenCancelled => _system ? _never.future : _cancelled.future;
}

/// Thrown at a cancellation checkpoint, and used internally to fail the raced
/// request the moment its scope is cancelled.
class VendureCancelledException implements Exception {
  const VendureCancelledException([this.reason]);

  final String? reason;

  @override
  String toString() => reason == null
      ? 'VendureCancelledException'
      : 'VendureCancelledException: $reason';
}

/// An absolute point in time after which work should stop.
///
/// Advisory: cooperative work checks [isExpired] at its own checkpoints. The
/// `ZfaContext.deadline` / `Deadline` twin.
final class VendureDeadline {
  const VendureDeadline(this.expiresAt);

  /// A deadline [duration] from now.
  factory VendureDeadline.after(Duration duration) =>
      VendureDeadline(DateTime.now().toUtc().add(duration));

  /// The instant this deadline expires at.
  final DateTime expiresAt;

  /// Whether the deadline has passed.
  bool get isExpired => !DateTime.now().toUtc().isBefore(expiresAt);

  /// Time left before expiry (negative once expired).
  Duration get remaining => expiresAt.difference(DateTime.now().toUtc());

  @override
  String toString() => 'VendureDeadline(${expiresAt.toIso8601String()})';
}

/// Thrown when a request outlives its scope's deadline.
class VendureDeadlineExceededException implements Exception {
  const VendureDeadlineExceededException(this.deadline);

  final VendureDeadline deadline;

  @override
  String toString() =>
      'VendureDeadlineExceededException(${deadline.expiresAt.toIso8601String()})';
}
