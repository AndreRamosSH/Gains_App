/// Tipo de recurso visual de un ejercicio del catálogo de Gains.
enum ExerciseMediaKind {
  /// Miniatura estática ligera en WebP (listas, tarjetas, selector).
  thumbnail,

  /// Animación completa en GIF (vista de técnica e instrucciones).
  animation;

  /// Carpeta lógica en caché para separar miniaturas y animaciones.
  String get folderName => switch (this) {
    ExerciseMediaKind.thumbnail => 'thumb',
    ExerciseMediaKind.animation => 'gif',
  };

  /// Extensión de archivo local sin punto.
  String get fileExtension => switch (this) {
    ExerciseMediaKind.thumbnail => 'webp',
    ExerciseMediaKind.animation => 'gif',
  };

  /// Sufijo esperado en la URL del CDN para cada tipo de medio.
  String get urlSuffix => switch (this) {
    ExerciseMediaKind.thumbnail => '.thumb.webp',
    ExerciseMediaKind.animation => '.gif',
  };
}

/// Configuración desacoplada del origen CDN para los medios de ejercicios.
///
/// NOTA LEGAL PENDIENTE ANTES DE DISTRIBUCIÓN PÚBLICA:
/// El origen por defecto apunta a un repositorio comunitario vía jsDelivr solo
/// para desarrollo y pruebas internas. Antes de publicar Gains en tiendas o
/// distribución pública, sustituye `GAINS_MEDIA_CDN` (mediante
/// `--dart-define=GAINS_MEDIA_CDN=https://tu-cdn.ejemplo.com/ejercicios` o
/// sobrescribiendo [exerciseMediaConfigProvider]) por un CDN y material visual
/// con licencia propia o debidamente autorizada.
class ExerciseMediaConfig {
  const ExerciseMediaConfig({
    this.baseUrl = defaultCdnBaseUrl,
    this.requestTimeout = const Duration(seconds: 12),
  });

  /// URL base configurable en tiempo de compilación vía `--dart-define`.
  static const String defaultCdnBaseUrl = String.fromEnvironment(
    'GAINS_MEDIA_CDN',
    defaultValue:
        'https://cdn.jsdelivr.net/gh/JahelCuadrado/ExerciseGymGifsDB@main',
  );

  /// URL base sin barra final obligatoria.
  final String baseUrl;

  /// Tiempo máximo de espera por cada solicitud HTTP al CDN.
  final Duration requestTimeout;

  /// Normaliza un [exerciseId] removiendo espacios y barras sobrantes al
  /// inicio y final, preservando los separadores internos de ruta.
  static String normalizeExerciseId(String exerciseId) {
    return _trimSlashes(exerciseId.trim());
  }

  /// Construye la URL absoluta del recurso para [exerciseId] y [kind].
  ///
  /// - [ExerciseMediaKind.thumbnail] → `<baseUrl>/<exerciseId>.thumb.webp`
  /// - [ExerciseMediaKind.animation] → `<baseUrl>/<exerciseId>.gif`
  Uri urlFor(String exerciseId, ExerciseMediaKind kind) {
    final cleanBase = _trimTrailingSlashes(baseUrl.trim());
    final cleanId = normalizeExerciseId(exerciseId);
    if (cleanBase.isEmpty || cleanId.isEmpty) {
      throw ArgumentError(
        'baseUrl y exerciseId deben ser no vacíos para construir la URL.',
      );
    }
    return Uri.parse('$cleanBase/$cleanId${kind.urlSuffix}');
  }

  static String _trimTrailingSlashes(String value) {
    var end = value.length;
    while (end > 0 && value.codeUnitAt(end - 1) == 0x2F) {
      end--;
    }
    return value.substring(0, end);
  }

  static String _trimSlashes(String value) {
    var start = 0;
    var end = value.length;
    while (start < end && value.codeUnitAt(start) == 0x2F) {
      start++;
    }
    while (end > start && value.codeUnitAt(end - 1) == 0x2F) {
      end--;
    }
    return value.substring(start, end);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExerciseMediaConfig &&
          other.baseUrl == baseUrl &&
          other.requestTimeout == requestTimeout;

  @override
  int get hashCode => Object.hash(baseUrl, requestTimeout);
}
