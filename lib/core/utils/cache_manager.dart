import 'dart:collection';

/// Simple in-memory cache for frequently accessed data
class CacheManager<K, V> {
  final int maxSize;
  final Duration expiry;
  final LinkedHashMap<K, _CacheEntry<V>> _cache = LinkedHashMap();

  CacheManager({
    this.maxSize = 100,
    this.expiry = const Duration(minutes: 5),
  });

  void put(K key, V value) {
    if (_cache.length >= maxSize) {
      _cache.remove(_cache.keys.first);
    }
    _cache[key] = _CacheEntry(value, DateTime.now());
  }

  V? get(K key) {
    final entry = _cache[key];
    if (entry == null) return null;
    
    if (DateTime.now().difference(entry.timestamp) > expiry) {
      _cache.remove(key);
      return null;
    }
    
    return entry.value;
  }

  void clear() {
    _cache.clear();
  }

  void remove(K key) {
    _cache.remove(key);
  }
}

class _CacheEntry<V> {
  final V value;
  final DateTime timestamp;

  _CacheEntry(this.value, this.timestamp);
}

