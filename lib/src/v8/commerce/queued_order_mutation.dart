import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'queued_order_mutation.zorphy.dart';

/// One order mutation queued while the replica was offline.
///
/// The [ZfaSyncOutbox] holds one cumulative entry per [id]: the entry is a
/// zorphy entity so its patch has a wire codec, and its fields carry the whole
/// mutation (operation name, GraphQL variables, idempotency key) so a drain
/// can rebuild the exact intent that was never sent.
@ZorphyEntity(principalKey: #id)
abstract class $QueuedOrderMutation {
  String get id;
  String get operation;
  Map<String, Object?>? get variables;
  String? get idempotencyKey;
  int get queuedAtMillis;
}
