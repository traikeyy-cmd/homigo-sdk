import 'dart:async';
import 'dart:collection';

/// Instance-scoped, bounded TTL/LRU cache for read-only snapshots.
/// Use a separate instance per account/tenant and clear it at sign-out.
/// Never use cached values to authorize payments or other sensitive writes.
class HomiGoMemoryCache<K, V> {
  HomiGoMemoryCache({
    this.ttl = const Duration(minutes: 5),
    this.maxEntries = 128,
    this.maxConcurrentLoads = 16,
    Duration Function()? elapsed,
  }) : _elapsed = elapsed ?? _monotonicClock() {
    if (ttl <= Duration.zero || maxEntries < 1 || maxConcurrentLoads < 1) {
      throw ArgumentError('Cache limits and TTL must be positive.');
    }
  }

  final Duration ttl;
  final int maxEntries;
  final int maxConcurrentLoads;
  final Duration Function() _elapsed;
  final _entries = LinkedHashMap<K, _CacheEntry<V>>();
  final _pending = <K, Future<V>>{};
  int _active = 0;
  int _hits = 0, _misses = 0, _joined = 0, _evictions = 0;

  static Duration Function() _monotonicClock() {
    final stopwatch = Stopwatch()..start();
    return () => stopwatch.elapsed;
  }

  ({int hits, int misses, int joined, int evictions, int entries, int active})
      get stats => (
        hits: _hits, misses: _misses, joined: _joined,
        evictions: _evictions, entries: _entries.length, active: _active,
      );

  /// Concurrent reads for the same key share a single in-flight future.
  /// A refresh bypasses a cached value but still joins an active load.
  /// Failed and invalidated loads never populate the cache.
  Future<V> getOrLoad(K key, Future<V> Function() loader, {bool refresh = false}) {
    final entry = _entries.remove(key);
    if (entry != null && _elapsed() < entry.expiresAt) {
      _entries[key] = entry;
      if (!refresh) {
        _hits++;
        return Future<V>.value(entry.value);
      }
    }
    final pending = _pending[key];
    if (pending != null) {
      _joined++;
      return pending;
    }
    if (_active >= maxConcurrentLoads) {
      return Future<V>.error(StateError('Cache load capacity reached.'));
    }
    _misses++;
    _active++;
    final completer = Completer<V>();
    final future = completer.future;
    _pending[key] = future;
    unawaited(Future<void>(() async {
      try {
        final value = await loader();
        if (identical(_pending[key], future)) {
          _entries.remove(key);
          final now = _elapsed();
          _entries.removeWhere((_, item) => item.expiresAt <= now);
          _entries[key] = _CacheEntry(value, now + ttl);
          while (_entries.length > maxEntries) {
            _entries.remove(_entries.keys.first);
            _evictions++;
          }
        }
        completer.complete(value);
      } catch (error, stack) {
        completer.completeError(error, stack);
      } finally {
        _active--;
        if (identical(_pending[key], future)) _pending.remove(key);
      }
    }));
    return future;
  }

  /// Existing callers may finish; their old results cannot refill the cache.
  void invalidate(K key) {
    _entries.remove(key);
    _pending.remove(key);
  }

  /// Call on account/role/country changes and sign-out.
  void clear() {
    _entries.clear();
    _pending.clear();
  }
}

class _CacheEntry<V> {
  const _CacheEntry(this.value, this.expiresAt);
  final V value;
  final Duration expiresAt;
}
