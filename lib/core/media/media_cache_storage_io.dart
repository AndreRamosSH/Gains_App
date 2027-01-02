import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import '../database/is_flutter_test.dart';
import 'exercise_media_config.dart';
import 'media_cache_storage_interface.dart';
import 'media_cache_storage_memory.dart';

/// Almacenamiento persistente en disco para Android, iOS y Desktop.
///
/// Guarda los recursos reales bajo:
/// `<applicationSupportDirectory>/gains_exercise_media/{thumb|gif}/<safe_key>.{webp|gif}`
///
/// Usa `getApplicationSupportDirectory()` por defecto para que Android no purgue
/// los GIFs ni miniaturas descargados bajo presión de memoria, manteniendo el
/// soporte 100% offline en modo avión dentro del gimnasio.
class IoMediaCacheStorage implements MediaCacheStorage {
  IoMediaCacheStorage({
    this.baseDirectory,
    this.baseDirectoryProvider,
    this.rootFolderName = 'gains_exercise_media',
  });

  final Directory? baseDirectory;
  final Future<Directory> Function()? baseDirectoryProvider;
  final String rootFolderName;

  Directory? _resolvedRoot;

  Future<Directory> _rootDir() async {
    final cached = _resolvedRoot;
    if (cached != null) return cached;
    final base =
        baseDirectory ??
        await (baseDirectoryProvider?.call() ??
            getApplicationSupportDirectory());
    final root = Directory('${base.path}${Platform.pathSeparator}$rootFolderName');
    _resolvedRoot = root;
    return root;
  }

  Future<File> _fileForKey(String key) async {
    final root = await _rootDir();
    final kind = mediaCacheKindFromKey(key);
    final folder = kind?.folderName ?? 'misc';
    final ext = kind?.fileExtension ?? 'bin';
    final rawId = mediaCacheExerciseIdFromKey(key);
    final safeStem = sanitizeKeySegment(rawId);
    final sep = Platform.pathSeparator;
    return File('${root.path}$sep$folder$sep$safeStem.$ext');
  }

  /// Convierte un identificador (p. ej. `pectorals/barbell-bench-press`) en un
  /// nombre de archivo seguro y determinista sin separadores de directorio.
  static String sanitizeKeySegment(String value) {
    final normalized = ExerciseMediaConfig.normalizeExerciseId(value);
    if (normalized.isEmpty) return 'unknown';
    return normalized
        .replaceAll('/', '__')
        .replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
  }

  @override
  Future<Uint8List?> read(String key) async {
    try {
      final file = await _fileForKey(key);
      if (!await file.exists()) return null;
      final bytes = await file.readAsBytes();
      return bytes.isEmpty ? null : bytes;
    } on FileSystemException {
      return null;
    }
  }

  @override
  Future<void> write(String key, Uint8List bytes) async {
    if (bytes.isEmpty) return;
    final file = await _fileForKey(key);
    await file.parent.create(recursive: true);
    final tmp = File('${file.path}.tmp');
    try {
      await tmp.writeAsBytes(bytes, flush: true);
      if (await file.exists()) {
        await file.delete();
      }
      await tmp.rename(file.path);
    } on FileSystemException {
      // Respaldo directo si rename falla por bloqueo transitorio en Windows.
      if (await tmp.exists()) {
        try {
          await tmp.delete();
        } on FileSystemException {
          // Ignorar error de limpieza temporal.
        }
      }
      await file.writeAsBytes(bytes, flush: true);
    }
  }

  @override
  Future<bool> exists(String key) async {
    try {
      final file = await _fileForKey(key);
      if (!await file.exists()) return false;
      return await file.length() > 0;
    } on FileSystemException {
      return false;
    }
  }

  @override
  Future<MediaCacheStats> stats() async {
    try {
      final root = await _rootDir();
      if (!await root.exists()) return MediaCacheStats.empty;

      var fileCount = 0;
      var totalBytes = 0;
      final exercises = <String>{};

      await for (final entity in root.list(recursive: true, followLinks: false)) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.isEmpty
            ? ''
            : entity.uri.pathSegments.last;
        if (name.isEmpty || name.endsWith('.tmp')) continue;

        final size = await entity.length();
        if (size <= 0) continue;

        fileCount++;
        totalBytes += size;
        exercises.add(_stemWithoutExtension(name));
      }

      if (fileCount == 0) return MediaCacheStats.empty;
      return MediaCacheStats(
        fileCount: fileCount,
        exerciseCount: exercises.length,
        totalBytes: totalBytes,
      );
    } on FileSystemException {
      return MediaCacheStats.empty;
    }
  }

  @override
  Future<void> clear() async {
    try {
      final root = await _rootDir();
      if (await root.exists()) {
        await root.delete(recursive: true);
      }
    } on FileSystemException {
      // Ignorar si ya fue eliminado o no existe.
    }
  }

  static String _stemWithoutExtension(String filename) {
    final dot = filename.lastIndexOf('.');
    return dot <= 0 ? filename : filename.substring(0, dot);
  }
}

/// Crea el almacenamiento por defecto para plataformas con `dart:io`.
///
/// En `flutter test` devuelve [InMemoryMediaCacheStorage] para evitar lecturas
/// y escrituras reales en disco o errores de plugin `path_provider`.
MediaCacheStorage createPlatformMediaCacheStorage() {
  if (isRunningInFlutterTest) {
    return InMemoryMediaCacheStorage();
  }
  return IoMediaCacheStorage();
}
