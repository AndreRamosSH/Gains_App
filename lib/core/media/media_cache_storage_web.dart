import 'media_cache_storage_interface.dart';
import 'media_cache_storage_memory.dart';

/// Implementación web de [MediaCacheStorage].
///
/// Mantiene un caché LRU acotado en memoria durante la sesión sin depender de
/// `dart:io`, complementando el caché HTTP nativo del navegador para las
/// respuestas del CDN.
class WebMediaCacheStorage extends InMemoryMediaCacheStorage {
  WebMediaCacheStorage({
    super.maxEntries = 160,
    super.maxBytes = 40 * 1024 * 1024,
  });
}

/// Crea el almacenamiento por defecto para la plataforma Web.
MediaCacheStorage createPlatformMediaCacheStorage() => WebMediaCacheStorage();
