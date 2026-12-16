import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

/// A [ZfaStore]-backed read-through cache for one commerce entity type.
///
/// The repository is deliberately thin: the store owns normalization,
/// reactivity and the principal-key index; this class only names the entity's
/// descriptor and the read-through policy (serve a cached entity, otherwise
/// fetch and write it back).
final class VendureStoreRepository<T extends ZorphyEntityBase<Object?>> {
  /// Creates a repository over [store]'s bucket for [descriptor]'s type.
  VendureStoreRepository({required this.store, required this.descriptor});

  /// The store this repository reads and writes through.
  final ZfaStore store;

  /// The entity descriptor this repository caches.
  final ZorphyEntityDescriptor<T> descriptor;

  /// Singleton slots: a logical key ("active-order") resolved to the latest
  /// entity written for that slot.
  ///
  /// The store keys every entity by its principal key, so a resource with no
  /// principal key in the request (the active cart, the signed-in customer,
  /// the active channel) cannot be read back by the logical key it was cached
  /// under. The slot remembers the latest instance instead; every write of
  /// this type retargets the slots because these resources are singletons by
  /// definition.
  final Map<Object, T> _latest = <Object, T>{};

  /// The cached entity under [key], or `null`.
  T? cached(Object key) => _latest[key] ?? store.read(descriptor, key);

  /// Every cached entity of this type.
  List<T> cachedAll() => store.readAll(descriptor);

  /// Writes [entity] into the store and retargets every singleton slot.
  void put(T entity) {
    store.upsert(descriptor, entity);
    for (final key in _latest.keys) {
      _latest[key] = entity;
    }
  }

  /// Writes every entity of [entities] into the store.
  void putAll(Iterable<T> entities) {
    for (final entity in entities) {
      put(entity);
    }
  }

  /// Drops the cached entity under [key].
  bool evict(Object key) => store.delete(descriptor, key);

  /// A cancellable watch over the entity under [key].
  ZfaWatch<T?> watch(Object key) => store.watchDocument(descriptor, key);

  /// A cancellable watch over every entity of this type.
  ZfaWatch<List<T>> watchAll() => store.watchAll(descriptor);

  /// Serves the cached entity under [key], else runs [fetch] and caches a
  /// successful answer.
  ///
  /// [refresh] forces the fetch even on a cache hit and replaces the cached
  /// entity with the fresh one.
  Future<Result<T, AppFailure>> readThrough(
    Object key,
    Future<Result<T, AppFailure>> Function() fetch, {
    bool refresh = false,
  }) async {
    if (!refresh) {
      final hit = cached(key);
      if (hit != null) return Ok<T, AppFailure>(hit);
    }
    final fetched = await fetch();
    final value = fetched.valueOrNull;
    if (value != null) {
      put(value);
      _latest[key] = value;
    }
    return fetched;
  }

  /// Serves the cached list when it is non-empty, else runs [fetch] and caches
  /// a successful answer.
  Future<Result<List<T>, AppFailure>> readAllThrough(
    Future<Result<List<T>, AppFailure>> Function() fetch, {
    bool refresh = false,
  }) async {
    if (!refresh) {
      final hits = cachedAll();
      if (hits.isNotEmpty) return Ok<List<T>, AppFailure>(hits);
    }
    final fetched = await fetch();
    final value = fetched.valueOrNull;
    if (value != null) {
      putAll(value);
    }
    return fetched;
  }
}
