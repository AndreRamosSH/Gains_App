import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'exercise_media_cache.dart';

/// Configuración CDN activa para las imágenes y GIFs del catálogo de ejercicios.
final exerciseMediaConfigProvider = Provider<ExerciseMediaConfig>(
  (ref) => const ExerciseMediaConfig(),
);

/// Instancia compartida de [ExerciseMediaCache] con limpieza automática al
/// desechar el [ProviderContainer].
final exerciseMediaCacheProvider = Provider<ExerciseMediaCache>((ref) {
  final config = ref.watch(exerciseMediaConfigProvider);
  final cache = ExerciseMediaCache(config: config);
  ref.onDispose(cache.dispose);
  return cache;
});

/// Notifier reactivo que expone [MediaCacheStats] y se actualiza automáticamente
/// tras descargas, precargas o limpiezas de caché.
class MediaCacheStatsNotifier
    extends StateNotifier<AsyncValue<MediaCacheStats>> {
  MediaCacheStatsNotifier(this._cache) : super(const AsyncValue.loading()) {
    _cache.addStatsListener(_handleCacheChanged);
    unawaited(refresh());
  }

  final ExerciseMediaCache _cache;
  int _epoch = 0;

  void _handleCacheChanged() {
    unawaited(refresh());
  }

  /// Recalcula las estadísticas actuales desde el almacenamiento local.
  Future<void> refresh() async {
    final requestEpoch = ++_epoch;
    try {
      final stats = await _cache.getStats();
      if (!mounted || requestEpoch != _epoch) return;
      state = AsyncValue.data(stats);
    } catch (error, stackTrace) {
      if (!mounted || requestEpoch != _epoch) return;
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Elimina todos los archivos en caché y actualiza el estado a vacío.
  Future<void> clear() async {
    final requestEpoch = ++_epoch;
    await _cache.clearCache();
    if (!mounted || requestEpoch > _epoch) return;
    state = const AsyncValue.data(MediaCacheStats.empty);
  }

  @override
  void dispose() {
    _cache.removeStatsListener(_handleCacheChanged);
    super.dispose();
  }
}

/// Estado observable del tamaño y conteo de archivos en el caché offline.
final mediaCacheStatsProvider =
    StateNotifierProvider<MediaCacheStatsNotifier, AsyncValue<MediaCacheStats>>(
      (ref) => MediaCacheStatsNotifier(ref.watch(exerciseMediaCacheProvider)),
    );
