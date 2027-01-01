import 'dart:async';

import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

import 'queued_order_mutation.dart';
import 'vendure_commerce_intent.dart';
import 'vendure_commerce_operation.dart';

/// How one drained push ended: the server applied it, or answered an
/// error-union branch (a decision — retire, never re-send).
enum VendureDrainPush { pushed, rejected }

/// Builds the durable queue the order domain writes offline edits into.
///
/// The queue is the kernel's [ZfaSyncOutbox] over [QueuedOrderMutation]: one
/// cumulative entry per request id, a zorphy patch per entry (so the queue has
/// a wire codec), and a retry backoff stamped on the entry itself.
ZfaSyncOutbox<QueuedOrderMutation, String> buildVendureOrderOutbox({
  ZfaOutboxStorage? storage,
  int Function()? nowMillis,
}) => ZfaSyncOutbox<QueuedOrderMutation, String>(
  storage: storage ?? InMemoryOutboxStorage(),
  codec: zfaDescriptorOutboxCodec<QueuedOrderMutation, String>(
    QueuedOrderMutation.descriptor,
    patchFromWire: QueuedOrderMutationPatch.fromWire,
  ),
  createdAtMillis: nowMillis,
  entityTypeName: (_) => 'QueuedOrderMutation',
);

/// The offline write-behind queue for order mutations.
///
/// While the replica is offline a queued mutation is an outbox entry instead
/// of a failed request; [drain] replays them in order once connectivity is
/// back, and only retires an entry after its mutation was actually pushed.
/// That is what makes a cart edit survive a flaky network without being
/// applied twice: the entry carries the mutation's idempotency key.
final class VendureOrderOutbox {
  /// Wraps an [ZfaSyncOutbox] of queued order mutations.
  VendureOrderOutbox({required this.outbox});

  /// The durable queue.
  final ZfaSyncOutbox<QueuedOrderMutation, String> outbox;

  /// The base entity every queued patch is applied to.
  static final QueuedOrderMutation _base = QueuedOrderMutation.fromTrusted(
    id: '',
    operation: '',
    queuedAtMillis: 0,
  );

  /// The number of mutations waiting to be pushed.
  Future<int> get pendingCount => outbox.pendingCount;

  /// Whether nothing is waiting.
  Future<bool> get isEmpty => outbox.isEmpty;

  /// The ids of the mutations waiting to be pushed.
  Future<List<String>> get pendingKeys => outbox.pendingKeys;

  /// Fires after every enqueue, so a driver drains on the event instead of a
  /// timer.
  void Function() onEnqueued(void Function() listener) =>
      outbox.onEnqueued(listener);

  /// Queues [intent] for a later drain.
  ///
  /// The request id is the intent's idempotency key, or its canonical digest
  /// when it carries none, so queuing the same mutation twice composes onto
  /// one entry instead of sending it twice.
  Future<String> enqueue(
    VendureCommerceIntent intent, {
    required ZfaContext context,
  }) async {
    final requestId = intent.idempotencyKey ?? 'auto-${intent.intentDigest()}';
    final patch = QueuedOrderMutationPatch(
      id: PatchValue<String>.set(requestId),
      operation: PatchValue<String>.set(intent.operation.name),
      variables: PatchValue<Map<String, Object?>?>.set(intent.variables),
      queuedAtMillis: PatchValue<int>.set(context.clock.nowMillis),
      idempotencyKey: intent.idempotencyKey == null
          ? const PatchValue<String?>.unchanged()
          : PatchValue<String?>.set(intent.idempotencyKey),
    );
    await outbox.enqueue(
      requestId,
      patch,
      requestId: requestId,
      context: context,
    );
    return requestId;
  }

  /// Pushes every due queued mutation with [push] and retires what landed.
  ///
  /// [push] reports how each entry ended: [VendureDrainPush.pushed] when the
  /// server applied it, or [VendureDrainPush.rejected] when the server answered
  /// an error-union branch. A rejection is retired with the rest of the drain
  /// (the server has decided) but never counted in the returned push count.
  /// The first failed push — a transport error, not a server decision — stops
  /// the drain, stamps a retry backoff on the queue and keeps every unsettled
  /// entry queued. Returns the count of pushed mutations.
  Future<Result<int, AppFailure>> drain({
    required ZfaContext context,
    required Future<Result<VendureDrainPush, AppFailure>> Function(
      VendureCommerceIntent intent,
    )
    push,
    Map<String, ZorphyPatch<QueuedOrderMutation>> remotePatches = const {},
    Duration retryBackoff = const Duration(seconds: 30),
  }) async {
    final resolution = await outbox.resolve(
      remotePatches,
      context: context,
      dueAtMillis: context.clock.nowMillis,
    );
    if (resolution
        case Err<ZfaOutboxDrain<QueuedOrderMutation, String>, AppFailure>(
          :final failure,
        )) {
      return Err<int, AppFailure>(failure);
    }
    final drain =
        (resolution
                as Ok<ZfaOutboxDrain<QueuedOrderMutation, String>, AppFailure>)
            .value;
    var pushed = 0;
    final settledPatches = <String, ZorphyPatch<QueuedOrderMutation>>{};
    final settledEntries = <ZfaOutboxEntry>[];
    final entryByRequestId = <String, ZfaOutboxEntry>{
      for (final entry in drain.entries) entry.requestId: entry,
    };
    for (final entry in drain.patches.entries) {
      final mutation = entry.value.apply(_base);
      final operation = VendureCommerceOperation.values
          .asNameMap()[mutation.operation];
      if (operation == null) {
        final failure = AppFailure.unexpected(
          message:
              'Queued mutation ${entry.key} names an unknown operation '
              '"${mutation.operation}"',
          code: 'vendure.outbox.unknown_operation',
        );
        await outbox.recordAttempt(
          failure: failure,
          nextRetryAtMillis:
              context.clock.nowMillis + retryBackoff.inMilliseconds,
        );
        return Err<int, AppFailure>(failure);
      }
      final intent = vendureIntent(
        operation,
        variables: mutation.variables ?? const {},
        // An entry queued without an explicit key is identified by the queue's
        // request id: carrying it makes a re-send deduplicable instead of a
        // second side effect.
        idempotencyKey: mutation.idempotencyKey ?? entry.key,
      );
      final outcome = await push(intent);
      if (outcome case Err<VendureDrainPush, AppFailure>(:final failure)) {
        // Retire the subset that already settled BEFORE stamping the retry:
        // recordAttempt touches every pending entry, so an un-retired settled
        // entry would be re-sent on the next drain.
        if (settledEntries.isNotEmpty) {
          await outbox.retire(
            ZfaOutboxDrain<QueuedOrderMutation, String>(
              patches: settledPatches,
              entries: settledEntries,
            ),
          );
        }
        await outbox.recordAttempt(
          failure: failure,
          nextRetryAtMillis:
              context.clock.nowMillis + retryBackoff.inMilliseconds,
        );
        return Err<int, AppFailure>(failure);
      }
      if (outcome case Ok<VendureDrainPush, AppFailure>(:final value)) {
        // Retire rejected entries with the rest of the drain: the server has
        // decided, so a rejection is settled — but never counted as pushed.
        settledPatches[entry.key] = entry.value;
        final drained = entryByRequestId[entry.key];
        if (drained != null) settledEntries.add(drained);
        if (value == VendureDrainPush.pushed) pushed++;
      }
    }
    await outbox.retire(drain);
    return Ok<int, AppFailure>(pushed);
  }
}
