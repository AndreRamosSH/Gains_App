import 'dart:collection';
import 'dart:typed_data';

import 'media_cache_storage_interface.dart';

/// Implementación pura en memoria de [MediaCacheStorage].
///
/// Se utiliza automáticamente bajo `flutter test` para evitar accesos a disco o
/// canales de plataforma, y puede inyectarse directamente en pruebas unitarias.
class InMemoryMediaCacheStorage implements MediaCacheStorage {
  InMemoryMediaCacheStorage({this.maxEntries, this.maxBytes});

  /// Límite opcional de entradas LRU (si es `null`, sin límite).
  final int? maxEntries;

  /// Límite opcional de bytes totales (si es `null`, sin límite).
  final int? maxBytes;

  final LinkedHashMap<String, Uint8List> _entries =
      LinkedHashMap<String, Uint8List>();
  int _totalBytes = 0;

  @override
  Future<Uint8List?> read(String key) async {
    final existing = _entries.remove(key);
    if (existing == null || existing.isEmpty) return null;
    // Actualiza orden LRU.
    _entries[key] = existing;
    return Uint8List.fromList(existing);
  }

  @override
  Future<void> write(String key, Uint8List bytes) async {
    if (bytes.isEmpty) return;
    final copy = Uint8List.fromList(bytes);
    final previous = _entries.remove(key);
    if (previous != null) {
      _totalBytes -= previous.length;
    }
    _entries[key] = copy;
    _totalBytes += copy.length;
    _evictIfNeeded();
  }

  @override
  Future<bool> exists(String key) async {
    final existing = _entries[key];
    return existing != null && existing.isNotEmpty;
  }

  @override
  Future<MediaCacheStats> stats() async {
    if (_entries.isEmpty) return MediaCacheStats.empty;
    final exercises = <String>{};
    for (final key in _entries.keys) {
      exercises.add(mediaCacheExerciseIdFromKey(key));
    }
    return MediaCacheStats(
      fileCount: _entries.length,
      exerciseCount: exercises.length,
      totalBytes: _totalBytes,
    );
  }

  @override
  Future<void> clear() async {
    _entries.clear();
    _totalBytes = 0;
  }

  void _evictIfNeeded() {
    while (maxEntries != null &&
        _entries.length > maxEntries! &&
        _entries.isNotEmpty) {
      final oldestKey = _entries.keys.first;
      final removed = _entries.remove(oldestKey);
      if (removed != null) _totalBytes -= removed.length;
    }
    while (maxBytes != null &&
        _totalBytes > maxBytes! &&
        _entries.length > 1) {
      final oldestKey = _entries.keys.first;
      final removed = _entries.remove(oldestKey);
      if (removed != null) _totalBytes -= removed.length;
    }
  }
}
