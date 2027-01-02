import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:hugeicons/hugeicons.dart';

import 'package:gains/core/media/exercise_media_cache.dart';
import 'package:gains/core/media/exercise_media_providers.dart';
import 'package:gains/core/media/media_cache_storage_io.dart';
import 'package:gains/design_system/exercise_media_view.dart';
import 'package:gains/design_system/gains_theme.dart';

/// GIF 1×1 transparente válido en memoria para pruebas de widget.
final Uint8List _valid1x1Gif = base64Decode(
  'R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7',
);

/// PNG 1×1 transparente válido en memoria para pruebas de widget.
final Uint8List _valid1x1Png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

void main() {
  group('ExerciseMediaConfig', () {
    test('construye URLs .thumb.webp y .gif con base por defecto', () {
      const config = ExerciseMediaConfig();
      expect(
        config.urlFor(
          'pectorals/barbell-bench-press',
          ExerciseMediaKind.thumbnail,
        ),
        Uri.parse(
          '${ExerciseMediaConfig.defaultCdnBaseUrl}/pectorals/barbell-bench-press.thumb.webp',
        ),
      );
      expect(
        config.urlFor(
          'pectorals/barbell-bench-press',
          ExerciseMediaKind.animation,
        ),
        Uri.parse(
          '${ExerciseMediaConfig.defaultCdnBaseUrl}/pectorals/barbell-bench-press.gif',
        ),
      );
    });

    test('permite sobrescribir baseUrl y limpia barras sobrantes', () {
      const config = ExerciseMediaConfig(
        baseUrl: 'https://media.gains.app/exercises///',
      );
      expect(
        config.urlFor('/legs/barbell-squat/', ExerciseMediaKind.thumbnail),
        Uri.parse(
          'https://media.gains.app/exercises/legs/barbell-squat.thumb.webp',
        ),
      );
      expect(
        config.urlFor('  /legs/barbell-squat/  ', ExerciseMediaKind.animation),
        Uri.parse('https://media.gains.app/exercises/legs/barbell-squat.gif'),
      );
    });

    test('lanza ArgumentError si baseUrl o exerciseId son vacíos', () {
      const config = ExerciseMediaConfig();
      expect(
        () => config.urlFor('///', ExerciseMediaKind.thumbnail),
        throwsArgumentError,
      );
      const emptyBase = ExerciseMediaConfig(baseUrl: '  ');
      expect(
        () => emptyBase.urlFor(
          'pectorals/barbell-bench-press',
          ExerciseMediaKind.animation,
        ),
        throwsArgumentError,
      );
    });
  });

  group('ExerciseMediaCache', () {
    test(
      'descarga, guarda en caché y responde offline en modo avión real',
      () async {
        final storage = InMemoryMediaCacheStorage();
        var onlineCalls = 0;

        final onlineClient = MockClient((request) async {
          onlineCalls++;
          expect(
            request.url.toString(),
            endsWith('/pectorals/barbell-bench-press.thumb.webp'),
          );
          return http.Response.bytes(_valid1x1Png, 200);
        });

        final onlineCache = ExerciseMediaCache(
          storage: storage,
          client: onlineClient,
          networkEnabled: true,
        );

        final first = await onlineCache.getMedia(
          'pectorals/barbell-bench-press',
          ExerciseMediaKind.thumbnail,
        );
        expect(first, equals(_valid1x1Png));
        expect(onlineCalls, 1);

        // Segunda instancia (memoria RAM vacía) simulando modo avión con red fallando.
        var offlineClientCalls = 0;
        final failingClient = MockClient((request) async {
          offlineClientCalls++;
          throw const SocketException('Sin conexión (modo avión)');
        });

        final offlineCache = ExerciseMediaCache(
          storage: storage,
          client: failingClient,
          networkEnabled: true,
        );

        final second = await offlineCache.getMedia(
          'pectorals/barbell-bench-press',
          ExerciseMediaKind.thumbnail,
        );
        expect(second, equals(_valid1x1Png));
        expect(offlineClientCalls, 0);

        // Y un ejercicio no cacheado devuelve null limpiamente sin lanzar.
        final missing = await offlineCache.getMedia(
          'pectorals/chest-dip',
          ExerciseMediaKind.animation,
        );
        expect(missing, isNull);
        expect(offlineClientCalls, 1);

        onlineCache.dispose();
        offlineCache.dispose();
      },
    );

    test('deduplica descargas simultáneas (_inFlight) en una sola petición', () async {
      final storage = InMemoryMediaCacheStorage();
      final completer = Completer<http.Response>();
      var httpCalls = 0;

      final client = MockClient((request) {
        httpCalls++;
        return completer.future;
      });

      final cache = ExerciseMediaCache(
        storage: storage,
        client: client,
        networkEnabled: true,
      );

      final futures = List.generate(
        5,
        (_) => cache.getMedia(
          'pectorals/barbell-bench-press',
          ExerciseMediaKind.animation,
        ),
      );

      // Deja avanzar microtasks hasta que la petición esté en vuelo.
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(httpCalls, 1);

      completer.complete(http.Response.bytes(_valid1x1Gif, 200));
      final results = await Future.wait(futures);

      expect(httpCalls, 1);
      for (final bytes in results) {
        expect(bytes, equals(_valid1x1Gif));
      }

      cache.dispose();
    });

    test('devuelve null ante HTTP != 200, cuerpo vacío o timeout', () async {
      final storage = InMemoryMediaCacheStorage();
      final client = MockClient((request) async {
        final path = request.url.path;
        if (path.contains('not-found')) {
          return http.Response('Not found', 404);
        }
        if (path.contains('empty')) {
          return http.Response.bytes(Uint8List(0), 200);
        }
        await Future<void>.delayed(const Duration(milliseconds: 80));
        return http.Response.bytes(_valid1x1Png, 200);
      });

      final cache = ExerciseMediaCache(
        config: const ExerciseMediaConfig(
          requestTimeout: Duration(milliseconds: 25),
        ),
        storage: storage,
        client: client,
        networkEnabled: true,
      );

      expect(
        await cache.getMedia('x/not-found', ExerciseMediaKind.thumbnail),
        isNull,
      );
      expect(
        await cache.getMedia('x/empty', ExerciseMediaKind.thumbnail),
        isNull,
      );
      expect(
        await cache.getMedia('x/slow', ExerciseMediaKind.thumbnail),
        isNull,
      );

      final stats = await cache.getStats();
      expect(stats, MediaCacheStats.empty);

      cache.dispose();
    });

    test(
      'prefetchExercises omite lo cacheado, cuenta descargas/fallos y reporta progreso',
      () async {
        final storage = InMemoryMediaCacheStorage();
        // Precargamos 1 miniatura en almacenamiento.
        await storage.write(
          mediaCacheKeyFor('pectorals/bench', ExerciseMediaKind.thumbnail),
          _valid1x1Png,
        );

        final requestedUrls = <String>[];
        final client = MockClient((request) async {
          requestedUrls.add(request.url.path);
          if (request.url.path.contains('broken')) {
            return http.Response('error', 500);
          }
          return http.Response.bytes(_valid1x1Gif, 200);
        });

        final cache = ExerciseMediaCache(
          storage: storage,
          client: client,
          networkEnabled: true,
        );

        final progressEvents = <MediaPrefetchProgress>[];
        final result = await cache.prefetchExercises(
          [
            'pectorals/bench',
            'pectorals/bench', // duplicado intencional
            'legs/squat',
            'back/broken',
          ],
          includeThumbnails: true,
          includeAnimations: true,
          concurrency: 2,
          onProgress: progressEvents.add,
        );

        // 3 ejercicios únicos × 2 tipos = 6 tareas:
        // - pectorals/bench thumb: skipped (1)
        // - pectorals/bench gif: downloaded
        // - legs/squat thumb + gif: downloaded (total 3)
        // - back/broken thumb + gif: failed (2)
        expect(result.total, 6);
        expect(result.completed, 6);
        expect(result.skipped, 1);
        expect(result.downloaded, 3);
        expect(result.failed, 2);
        expect(result.isComplete, isTrue);
        expect(result.fraction, 1.0);

        expect(progressEvents.length, 6);
        expect(progressEvents.last, result);
        expect(
          requestedUrls.any((p) => p.endsWith('pectorals/bench.thumb.webp')),
          isFalse,
        );

        cache.dispose();
      },
    );

    test(
      'getStats, clearCache y mediaCacheStatsProvider se mantienen sincronizados',
      () async {
        final storage = InMemoryMediaCacheStorage();
        final client = MockClient((request) async {
          if (request.url.path.endsWith('.gif')) {
            return http.Response.bytes(Uint8List(2048), 200);
          }
          return http.Response.bytes(Uint8List(512), 200);
        });

        final cache = ExerciseMediaCache(
          storage: storage,
          client: client,
          networkEnabled: true,
        );

        final container = ProviderContainer(
          overrides: [exerciseMediaCacheProvider.overrideWithValue(cache)],
        );
        addTearDown(container.dispose);

        await container.read(mediaCacheStatsProvider.notifier).refresh();
        expect(
          container.read(mediaCacheStatsProvider).valueOrNull,
          MediaCacheStats.empty,
        );

        // Descarga miniatura y animación del MISMO ejercicio -> 2 archivos, 1 ejercicio único.
        await cache.getMedia(
          'pectorals/barbell-bench-press',
          ExerciseMediaKind.thumbnail,
        );
        await cache.getMedia(
          'pectorals/barbell-bench-press',
          ExerciseMediaKind.animation,
        );
        await Future<void>.delayed(Duration.zero);

        final stats = await cache.getStats();
        expect(stats.fileCount, 2);
        expect(stats.exerciseCount, 1);
        expect(stats.totalBytes, 2560);
        expect(stats.formattedSize, '2.5 KB');

        await container.read(mediaCacheStatsProvider.notifier).refresh();
        expect(container.read(mediaCacheStatsProvider).valueOrNull, stats);

        // Limpiar desde el notifier.
        await container.read(mediaCacheStatsProvider.notifier).clear();
        expect(await cache.getStats(), MediaCacheStats.empty);
        expect(
          container.read(mediaCacheStatsProvider).valueOrNull,
          MediaCacheStats.empty,
        );
        expect(MediaCacheStats.empty.formattedSize, '0 B');
      },
    );
  });

  group('IoMediaCacheStorage', () {
    late Directory tempDir;
    late IoMediaCacheStorage ioStorage;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('gains_media_cache_test_');
      ioStorage = IoMediaCacheStorage(baseDirectory: tempDir);
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('persiste archivos .webp y .gif en disco, calcula stats y limpia', () async {
      final thumbKey = mediaCacheKeyFor(
        'pectorals/barbell-bench-press',
        ExerciseMediaKind.thumbnail,
      );
      final gifKey = mediaCacheKeyFor(
        'pectorals/barbell-bench-press',
        ExerciseMediaKind.animation,
      );
      final secondKey = mediaCacheKeyFor(
        'legs/barbell-squat',
        ExerciseMediaKind.thumbnail,
      );

      expect(await ioStorage.exists(thumbKey), isFalse);
      expect(await ioStorage.read(thumbKey), isNull);

      await ioStorage.write(thumbKey, _valid1x1Png);
      await ioStorage.write(gifKey, _valid1x1Gif);
      await ioStorage.write(secondKey, _valid1x1Png);

      expect(await ioStorage.exists(thumbKey), isTrue);
      expect(await ioStorage.read(thumbKey), equals(_valid1x1Png));
      expect(await ioStorage.read(gifKey), equals(_valid1x1Gif));

      // Verifica estructura de carpetas reales en disco.
      final sep = Platform.pathSeparator;
      final expectedThumb = File(
        '${tempDir.path}${sep}gains_exercise_media${sep}thumb${sep}pectorals__barbell-bench-press.webp',
      );
      final expectedGif = File(
        '${tempDir.path}${sep}gains_exercise_media${sep}gif${sep}pectorals__barbell-bench-press.gif',
      );
      expect(await expectedThumb.exists(), isTrue);
      expect(await expectedGif.exists(), isTrue);

      final stats = await ioStorage.stats();
      expect(stats.fileCount, 3);
      expect(stats.exerciseCount, 2);
      expect(
        stats.totalBytes,
        _valid1x1Png.length + _valid1x1Gif.length + _valid1x1Png.length,
      );

      await ioStorage.clear();
      expect(await ioStorage.exists(thumbKey), isFalse);
      expect(await ioStorage.stats(), MediaCacheStats.empty);
    });
  });

  group('ExerciseMediaView', () {
    testWidgets('muestra Image.memory cuando hay bytes válidos en caché', (
      tester,
    ) async {
      final storage = InMemoryMediaCacheStorage();
      final client = MockClient(
        (_) async => http.Response.bytes(_valid1x1Png, 200),
      );
      final cache = ExerciseMediaCache(
        storage: storage,
        client: client,
        networkEnabled: true,
      );
      addTearDown(cache.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [exerciseMediaCacheProvider.overrideWithValue(cache)],
          child: MaterialApp(
            theme: GainsTheme.light,
            home: const Scaffold(
              body: Center(
                child: ExerciseMediaView(
                  exerciseId: 'pectorals/barbell-bench-press',
                  kind: ExerciseMediaKind.thumbnail,
                  equipment: 'barbell',
                  width: 80,
                  height: 80,
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(Image), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'muestra fallback limpio y aviso offline cuando falla la red (claro y oscuro)',
      (tester) async {
        final storage = InMemoryMediaCacheStorage();
        final failingClient = MockClient(
          (_) async => http.Response('Offline', 503),
        );
        final cache = ExerciseMediaCache(
          storage: storage,
          client: failingClient,
          networkEnabled: true,
        );
        addTearDown(cache.dispose);

        for (final theme in [GainsTheme.light, GainsTheme.dark]) {
          await tester.pumpWidget(
            ProviderScope(
              overrides: [exerciseMediaCacheProvider.overrideWithValue(cache)],
              child: MaterialApp(
                theme: theme,
                home: const Scaffold(
                  body: Center(
                    child: ExerciseMediaView(
                      exerciseId: 'pectorals/chest-dip',
                      kind: ExerciseMediaKind.animation,
                      equipment: 'bodyweight',
                      width: 260,
                      height: 180,
                      showOfflineHint: true,
                    ),
                  ),
                ),
              ),
            ),
          );

          await tester.pumpAndSettle();

          expect(find.byType(Image), findsNothing);
          expect(find.byType(HugeIcon), findsWidgets);
          expect(
            find.text('Sin conexión · Se mostrará al descargar'),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets('funciona de forma segura fuera de ProviderScope', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: GainsTheme.dark,
          home: const Scaffold(
            body: Center(
              child: ExerciseMediaView(
                exerciseId: 'back/cable-row',
                kind: ExerciseMediaKind.thumbnail,
                equipment: 'cable',
                width: 56,
                height: 56,
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(HugeIcon), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
