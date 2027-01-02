import 'dart:typed_data';

import 'exercise_media_config.dart';

/// Estadísticas del almacenamiento local de medios de ejercicios.
class MediaCacheStats {
  const MediaCacheStats({
    required this.fileCount,
    required this.exerciseCount,
    required this.totalBytes,
  });

  /// Estado vacío sin archivos en caché.
  static const empty = MediaCacheStats(
    fileCount: 0,
    exerciseCount: 0,
    totalBytes: 0,
  );

  /// Número total de archivos almacenados (miniaturas + animaciones).
  final int fileCount;

  /// Cantidad de ejercicios únicos que tienen al menos un recurso en caché.
  final int exerciseCount;

  /// Peso total ocupado en bytes.
  final int totalBytes;

  bool get isEmpty => fileCount == 0;

  /// Representación legible del tamaño ocupado (ej. `0 B`, `248.5 KB`, `14.2 MB`).
  String get formattedSize {
    if (totalBytes <= 0) return '0 B';
    if (totalBytes < 1024) return '$totalBytes B';
    const kb = 1024;
    const mb = kb * 1024;
    const gb = mb * 1024;
    if (totalBytes < mb) {
      return '${(totalBytes / kb).toStringAsFixed(1)} KB';
    }
    if (totalBytes < gb) {
      return '${(totalBytes / mb).toStringAsFixed(1)} MB';
    }
    return '${(totalBytes / gb).toStringAsFixed(2)} GB';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaCacheStats &&
          other.fileCount == fileCount &&
          other.exerciseCount == exerciseCount &&
          other.totalBytes == totalBytes;

  @override
  int get hashCode => Object.hash(fileCount, exerciseCount, totalBytes);

  @override
  String toString() =>
      'MediaCacheStats(fileCount: $fileCount, exerciseCount: $exerciseCount, '
      'totalBytes: $totalBytes)';
}

/// Construye la clave canónica de caché para [exerciseId] y [kind].
///
/// Ejemplo: `thumb:pectorals/barbell-bench-press` o
/// `gif:pectorals/barbell-bench-press`.
String mediaCacheKeyFor(String exerciseId, ExerciseMediaKind kind) {
  final normalized = ExerciseMediaConfig.normalizeExerciseId(exerciseId);
  return '${kind.folderName}:$normalized';
}

/// Extrae el identificador lógico del ejercicio desde una clave de caché.
String mediaCacheExerciseIdFromKey(String key) {
  final sep = key.indexOf(':');
  if (sep == -1) return key;
  return key.substring(sep + 1);
}

/// Extrae el [ExerciseMediaKind] desde una clave canónica de caché si tiene prefijo.
ExerciseMediaKind? mediaCacheKindFromKey(String key) {
  if (key.startsWith('${ExerciseMediaKind.thumbnail.folderName}:')) {
    return ExerciseMediaKind.thumbnail;
  }
  if (key.startsWith('${ExerciseMediaKind.animation.folderName}:')) {
    return ExerciseMediaKind.animation;
  }
  return null;
}

/// Contrato de almacenamiento multiplataforma para caché offline de medios.
abstract interface class MediaCacheStorage {
  /// Lee los bytes almacenados para [key], o `null` si no existe.
  Future<Uint8List?> read(String key);

  /// Persiste [bytes] bajo [key].
  Future<void> write(String key, Uint8List bytes);

  /// Indica si [key] existe en el almacenamiento con contenido válido.
  Future<bool> exists(String key);

  /// Calcula estadísticas actuales de archivos, ejercicios únicos y tamaño.
  Future<MediaCacheStats> stats();

  /// Elimina todos los recursos almacenados en caché.
  Future<void> clear();
}
