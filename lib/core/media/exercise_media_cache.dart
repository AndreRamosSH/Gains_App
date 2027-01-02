import 'dart:collection';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../database/is_flutter_test.dart';
import 'exercise_media_config.dart';
import 'media_cache_storage.dart';

export 'exercise_media_config.dart';
export 'media_cache_storage.dart';

/// Progreso en vivo de una descarga masiva ([ExerciseMediaCache.prefetchExercises]).
class MediaPrefetchProgress {
  const MediaPrefetchProgress({
    required this.completed,
    required this.total,
    required this.downloaded,
    required this.skipped,
    required this.failed,
  });

  /// Cantidad de recursos procesados hasta ahora (`downloaded + skipped + failed`).
  final int completed;

  /// Total de recursos planificados en el lote.
  final int total;

  /// Recursos descargados desde el CDN en esta ejecución.
  final int downloaded;

  /// Recursos omitidos porque ya existían en caché local.
  final int skipped;

  /// Recursos que fallaron por red, timeout o respuesta inválida.
  final int failed;

  /// Fracción completada en el rango `0.0..1.0`.
  double get fraction => total <= 0 ? 1.0 : (completed / total).clamp(0.0, 1.0);

  /// Indica si todos los recursos del lote fueron procesados.
  bool get isComplete => completed >= total;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaPrefetchProgress &&
          other.completed == completed &&
          other.total == total &&
          other.downloaded == downloaded &&
          other.skipped == skipped &&
          other.failed == failed;

  @override
  int get hashCode => Object.hash(completed, total, downloaded, skipped, failed);

  @override
  String toString() =>
      'MediaPrefetchProgress(completed: $completed/$total, '
      'downloaded: $downloaded, skipped: $skipped, failed: $failed)';
}

/// Motor de descarga CDN y caché offline (memoria LRU + disco/web) para medios
/// de ejercicios.
class ExerciseMediaCache {
  ExerciseMediaCache({
    this.config = const ExerciseMediaConfig(),
    MediaCacheStorage? storage,
    http.Client? client,
    bool? networkEnabled,
    this.maxMemoryEntries = 80,
  }) : storage = storage ?? createPlatformMediaCacheStorage(),
       _client = client,
       _ownsClient = client == null,
       networkEnabled =
           networkEnabled ?? (client != null || !isRunningInFlutterTest);

  /// Configuración del origen CDN y timeout de red.
  final ExerciseMediaConfig config;

  /// Almacenamiento subyacente (disco en IO, memoria LRU en Web/tests).
  final MediaCacheStorage storage;

  /// Habilita o bloquea descargas de red.
  ///
  /// Por defecto es `!isRunningInFlutterTest` cuando no se inyecta un
  /// [http.Client] explícito, evitando tráfico HTTP real en tests de widgets.
  final bool networkEnabled;

  /// Máximo de imágenes mantenidas en memoria RAM caliente (política LRU).
  final int maxMemoryEntries;

  http.Client? _client;
  final bool _ownsClient;
  final LinkedHashMap<String, Uint8List> _memoryCache =
      LinkedHashMap<String, Uint8List>();
  final Map<String, Future<Uint8List?>> _inFlight = {};
  final Set<void Function()> _statsListeners = {};
  bool _disposed = false;

  /// Registra un listener que se invoca cuando cambia el contenido en caché.
  void addStatsListener(void Function() listener) {
    if (_disposed) return;
    _statsListeners.add(listener);
  }

  /// Elimina un listener registrado previamente con [addStatsListener].
  void removeStatsListener(void Function() listener) {
    _statsListeners.remove(listener);
  }

  /// Consulta síncrona en memoria caliente sin tocar disco ni red.
  Uint8List? peekMemory(String exerciseId, ExerciseMediaKind kind) {
    if (_disposed) return null;
    final normalized = ExerciseMediaConfig.normalizeExerciseId(exerciseId);
    if (normalized.isEmpty) return null;
    final key = mediaCacheKeyFor(normalized, kind);
    return _readMemory(key);
  }

  /// Obtiene los bytes del recurso para [exerciseId] y [kind].
  ///
  /// 1. Busca primero en memoria caliente (`_memoryCache`) y luego en [storage].
  /// 2. Si no existe y `allowNetwork && networkEnabled`, descarga desde el CDN
  ///    con deduplicación de solicitudes concurrentes (`_inFlight`), persiste
  ///    en [storage] y guarda en memoria caliente.
  /// 3. Ante error de red, timeout o modo avión devuelve `null` sin lanzar.
  Future<Uint8List?> getMedia(
    String exerciseId,
    ExerciseMediaKind kind, {
    bool allowNetwork = true,
  }) async {
    if (_disposed) return null;
    final normalized = ExerciseMediaConfig.normalizeExerciseId(exerciseId);
    if (normalized.isEmpty) return null;

    final key = mediaCacheKeyFor(normalized, kind);
    final memHit = _readMemory(key);
    if (memHit != null) return memHit;

    if (!allowNetwork || !networkEnabled) {
      final diskHit = await _safeReadStorage(key);
      if (diskHit != null && !_disposed) {
        _writeMemory(key, diskHit);
      }
      return diskHit;
    }

    final existingInFlight = _inFlight[key];
    if (existingInFlight != null) {
      return existingInFlight;
    }

    final future = _loadFromStorageOrDownload(
      normalized,
      kind,
      key,
      notifyOnDownload: true,
    );
    _inFlight[key] = future;
    return future.whenComplete(() {
      if (identical(_inFlight[key], future)) {
        _inFlight.remove(key);
      }
    });
  }

  /// Precarga en lotes controlados los recursos indicados, omitiendo los que ya
  /// existen en caché local y reportando el progreso en vivo.
  Future<MediaPrefetchProgress> prefetchExercises(
    Iterable<String> exerciseIds, {
    bool includeThumbnails = true,
    bool includeAnimations = true,
    int concurrency = 3,
    void Function(MediaPrefetchProgress progress)? onProgress,
  }) async {
    final uniqueIds = <String>{};
    for (final rawId in exerciseIds) {
      final normalized = ExerciseMediaConfig.normalizeExerciseId(rawId);
      if (normalized.isNotEmpty) {
        uniqueIds.add(normalized);
      }
    }

    final tasks = <({String exerciseId, ExerciseMediaKind kind})>[];
    for (final id in uniqueIds) {
      if (includeThumbnails) {
        tasks.add((exerciseId: id, kind: ExerciseMediaKind.thumbnail));
      }
      if (includeAnimations) {
        tasks.add((exerciseId: id, kind: ExerciseMediaKind.animation));
      }
    }

    final total = tasks.length;
    if (total == 0) {
      const empty = MediaPrefetchProgress(
        completed: 0,
        total: 0,
        downloaded: 0,
        skipped: 0,
        failed: 0,
      );
      onProgress?.call(empty);
      return empty;
    }

    var nextIndex = 0;
    var completed = 0;
    var downloaded = 0;
    var skipped = 0;
    var failed = 0;

    MediaPrefetchProgress snapshot() => MediaPrefetchProgress(
      completed: completed,
      total: total,
      downloaded: downloaded,
      skipped: skipped,
      failed: failed,
    );

    Future<void> worker() async {
      while (!_disposed) {
        final index = nextIndex++;
        if (index >= total) break;

        final task = tasks[index];
        final key = mediaCacheKeyFor(task.exerciseId, task.kind);

        final alreadyCached =
            _memoryCache.containsKey(key) || await _safeExistsStorage(key);
        if (alreadyCached) {
          skipped++;
          completed++;
          onProgress?.call(snapshot());
          continue;
        }

        if (!networkEnabled) {
          failed++;
          completed++;
          onProgress?.call(snapshot());
          continue;
        }

        final existingInFlight = _inFlight[key];
        Uint8List? bytes;
        if (existingInFlight != null) {
          bytes = await existingInFlight;
        } else {
          final future = _downloadAndPersist(
            task.exerciseId,
            task.kind,
            key,
            notifyOnDownload: false,
          );
          _inFlight[key] = future;
          try {
            bytes = await future;
          } finally {
            if (identical(_inFlight[key], future)) {
              _inFlight.remove(key);
            }
          }
        }

        if (bytes != null && bytes.isNotEmpty) {
          downloaded++;
          if (downloaded % 5 == 0) {
            _notifyStatsChanged();
          }
        } else {
          failed++;
        }
        completed++;
        onProgress?.call(snapshot());
      }
    }

    final workerCount = concurrency < 1
        ? 1
        : (concurrency > total ? total : concurrency);
    await Future.wait(List.generate(workerCount, (_) => worker()));

    if (downloaded > 0 && !_disposed) {
      _notifyStatsChanged();
    }

    return snapshot();
  }

  /// Devuelve el resumen actual de archivos, ejercicios únicos y tamaño en caché.
  Future<MediaCacheStats> getStats() async {
    try {
      return await storage.stats();
    } catch (_) {
      return MediaCacheStats.empty;
    }
  }

  /// Limpia tanto la memoria caliente como el almacenamiento persistente.
  Future<void> clearCache() async {
    _memoryCache.clear();
    try {
      await storage.clear();
    } catch (_) {
      // Ignorar errores de limpieza en disco para no interrumpir la UI.
    }
    _notifyStatsChanged();
  }

  /// Libera memoria caliente, listeners y cierra el cliente HTTP interno.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _statsListeners.clear();
    _memoryCache.clear();
    if (_ownsClient) {
      _client?.close();
      _client = null;
    }
  }

  Future<Uint8List?> _loadFromStorageOrDownload(
    String exerciseId,
    ExerciseMediaKind kind,
    String key, {
    required bool notifyOnDownload,
  }) async {
    final diskHit = await _safeReadStorage(key);
    if (diskHit != null) {
      if (!_disposed) {
        _writeMemory(key, diskHit);
      }
      return diskHit;
    }
    return _downloadAndPersist(
      exerciseId,
      kind,
      key,
      notifyOnDownload: notifyOnDownload,
    );
  }

  Future<Uint8List?> _downloadAndPersist(
    String exerciseId,
    ExerciseMediaKind kind,
    String key, {
    required bool notifyOnDownload,
  }) async {
    if (_disposed || !networkEnabled) return null;

    try {
      final uri = config.urlFor(exerciseId, kind);
      final client = _client ??= http.Client();
      final response = await client.get(uri).timeout(config.requestTimeout);
      if (_disposed) return null;
      if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
        return null;
      }
      final bytes = Uint8List.fromList(response.bodyBytes);
      try {
        await storage.write(key, bytes);
      } catch (_) {
        // Incluso si el disco falla temporalmente, devolvemos los bytes en RAM.
      }
      if (!_disposed) {
        _writeMemory(key, bytes);
        if (notifyOnDownload) {
          _notifyStatsChanged();
        }
      }
      return bytes;
    } catch (_) {
      return null;
    }
  }

  Future<Uint8List?> _safeReadStorage(String key) async {
    try {
      final bytes = await storage.read(key);
      if (bytes == null || bytes.isEmpty) return null;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  Future<bool> _safeExistsStorage(String key) async {
    try {
      return await storage.exists(key);
    } catch (_) {
      return false;
    }
  }

  Uint8List? _readMemory(String key) {
    final bytes = _memoryCache.remove(key);
    if (bytes == null || bytes.isEmpty) return null;
    _memoryCache[key] = bytes;
    return bytes;
  }

  void _writeMemory(String key, Uint8List bytes) {
    if (maxMemoryEntries <= 0 || bytes.isEmpty) return;
    _memoryCache.remove(key);
    _memoryCache[key] = bytes;
    while (_memoryCache.length > maxMemoryEntries) {
      _memoryCache.remove(_memoryCache.keys.first);
    }
  }

  void _notifyStatsChanged() {
    if (_disposed || _statsListeners.isEmpty) return;
    for (final listener in List<void Function()>.of(_statsListeners)) {
      listener();
    }
  }
}
