import 'dart:async';

import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

/// A [ZfaStore]-backed read-through cache for one commerce entity type.
///
/// The repository is deliberately thin: the store owns normalization,
/// reactivity and the principal-key index; this class only names the entity's
/// descriptor and the read-through policy (serve a cached entity, otherwise
/// fetch and write it back).
///
/// Every member is a trusted boundary: it takes the caller's [ZfaContext]
/// last and answers a [Result], so a store failure and a miss are both
/// visible to the caller without a raw value crossing the seam.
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
  /// under. A slot remembers the latest instance instead. Only keys registered
  /// by a singleton read-through live here: a list page or a keyed entity write
  /// never retargets them.
  final Map<Object, T> _slots = <Object, T>{};

  /// The logical keys registered as singleton slots.
  final Set<Object> _singletonKeys = <Object>{};

  T? _cached(Object key) => _slots[key] ?? store.read(descriptor, key);

  /// The cached entity under [key], or `null`.
  Result<T?, AppFailure> cached(Object key, ZfaContext context) =>
      Ok<T?, AppFailure>(_cached(key));

  /// Every cached entity of this type.
  Result<List<T>, AppFailure> cachedAll(ZfaContext context) =>
      Ok<List<T>, AppFailure>(store.readAll(descriptor));

  void _put(T entity) {
    store.upsert(descriptor, entity);
    for (final key in _slots.keys) {
      _slots[key] = entity;
    }
  }

  /// Writes [entity] into the store and retargets the registered singleton
  /// slots.
  Result<void, AppFailure> put(T entity, ZfaContext context) {
    _put(entity);
    return const Ok<void, AppFailure>(null);
  }

  /// Writes every entity of [entities] into the store.
  ///
  /// The singleton slots are left alone: a page of results is not the latest
  /// instance of the active cart or the signed-in customer.
  Result<void, AppFailure> putAll(Iterable<T> entities, ZfaContext context) {
    for (final entity in entities) {
      store.upsert(descriptor, entity);
    }
    return const Ok<void, AppFailure>(null);
  }

  /// Drops the cached entity under [key], slot included.
  Result<bool, AppFailure> evict(Object key, ZfaContext context) {
    _slots.remove(key);
    _singletonKeys.remove(key);
    return Ok<bool, AppFailure>(store.delete(descriptor, key));
  }

  /// A cancellable stream of the entity under [key]: the current value (slot
  /// or store) first, then one emission per store change.
  Result<Stream<T?>, AppFailure> watch(Object key, ZfaContext context) {
    late final StreamController<T?> controller;
    void Function()? detach;

    controller = StreamController<T?>(
      onListen: () {
        controller.add(_cached(key));
        detach = store.onChange(() {
          if (!controller.isClosed) {
            controller.add(_cached(key));
          }
        });
      },
      onCancel: () {
        detach?.call();
        detach = null;
        return controller.close();
      },
    );
    return Ok<Stream<T?>, AppFailure>(controller.stream);
  }

  /// A cancellable watch over every entity of this type.
  Result<ZfaWatch<List<T>>, AppFailure> watchAll(ZfaContext context) =>
      Ok<ZfaWatch<List<T>>, AppFailure>(store.watchAll(descriptor));

  /// Serves the cached entity under [key], else runs [fetch] and caches a
  /// successful answer.
  Future<Result<T, AppFailure>> readThrough(
    Object key,
    Future<Result<T, AppFailure>> Function() fetch,
    ZfaContext context,
  ) => _readThrough(key, fetch, _ReadPolicy.cacheFirst);

  /// Like [readThrough], but forces the fetch even on a cache hit and
  /// replaces the cached entity with the fresh one.
  Future<Result<T, AppFailure>> refreshThrough(
    Object key,
    Future<Result<T, AppFailure>> Function() fetch,
    ZfaContext context,
  ) => _readThrough(key, fetch, _ReadPolicy.refresh);

  /// Like [readThrough], and registers [key] as a singleton slot: only then
  /// does a later [put] retarget it.
  Future<Result<T, AppFailure>> readThroughSingleton(
    Object key,
    Future<Result<T, AppFailure>> Function() fetch,
    ZfaContext context,
  ) {
    _singletonKeys.add(key);
    return _readThrough(key, fetch, _ReadPolicy.cacheFirst);
  }

  /// [readThroughSingleton] with the cache bypassed.
  Future<Result<T, AppFailure>> refreshThroughSingleton(
    Object key,
    Future<Result<T, AppFailure>> Function() fetch,
    ZfaContext context,
  ) {
    _singletonKeys.add(key);
    return _readThrough(key, fetch, _ReadPolicy.refresh);
  }

  Future<Result<T, AppFailure>> _readThrough(
    Object key,
    Future<Result<T, AppFailure>> Function() fetch,
    _ReadPolicy policy,
  ) async {
    if (policy case _ReadPolicy.cacheFirst) {
      final hit = _cached(key);
      if (hit != null) return Ok<T, AppFailure>(hit);
    }
    final fetched = await fetch();
    final value = fetched.valueOrNull;
    if (value != null) {
      _put(value);
      if (_singletonKeys.contains(key)) {
        _slots[key] = value;
      }
    }
    return fetched;
  }

  /// Serves the cached list when it is non-empty, else runs [fetch] and caches
  /// a successful answer.
  Future<Result<List<T>, AppFailure>> readAllThrough(
    Future<Result<List<T>, AppFailure>> Function() fetch,
    ZfaContext context,
  ) => _readAll(fetch, _ReadPolicy.cacheFirst);

  /// [readAllThrough] with the cache bypassed.
  Future<Result<List<T>, AppFailure>> refreshAllThrough(
    Future<Result<List<T>, AppFailure>> Function() fetch,
    ZfaContext context,
  ) => _readAll(fetch, _ReadPolicy.refresh);

  Future<Result<List<T>, AppFailure>> _readAll(
    Future<Result<List<T>, AppFailure>> Function() fetch,
    _ReadPolicy policy,
  ) async {
    if (policy case _ReadPolicy.cacheFirst) {
      final hits = store.readAll(descriptor);
      if (hits.isNotEmpty) return Ok<List<T>, AppFailure>(hits);
    }
    final fetched = await fetch();
    final value = fetched.valueOrNull;
    if (value != null) {
      for (final entity in value) {
        store.upsert(descriptor, entity);
      }
    }
    return fetched;
  }
}

/// Whether a read-through serves the cache first or forces the fetch.
///
/// An enum, not a `bool`: a boolean parameter is a lifecycle flag the proof
/// chain forbids on a boundary (ZFA007), and a named mode keeps each call
/// site readable.
enum _ReadPolicy { cacheFirst, refresh }
