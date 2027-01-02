import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gains/core/media/exercise_media_cache.dart';
import 'package:gains/core/media/exercise_media_providers.dart';
import 'package:gains/design_system/gains_theme.dart';
import 'package:gains/features/profile/data/profile_store.dart';
import 'package:gains/features/profile/domain/user_profile.dart';
import 'package:gains/features/routines/data/routines_store.dart';
import 'package:gains/features/routines/domain/routine_models.dart';
import 'package:gains/features/settings/presentation/settings_screen.dart';
import 'package:gains/features/settings/presentation/settings_widgets.dart';
import 'package:gains/features/shell/presentation/gains_shell.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:hugeicons/hugeicons.dart';

bool _fontsLoaded = false;

Future<void> _loadAppFonts() async {
  if (_fontsLoaded) return;
  final dmSans = FontLoader('DM Sans')
    ..addFont(rootBundle.load('assets/fonts/DMSans-Variable.ttf'));
  final spaceMono = FontLoader('Space Mono')
    ..addFont(rootBundle.load('assets/fonts/SpaceMono-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/SpaceMono-Bold.ttf'));
  await Future.wait([dmSans.load(), spaceMono.load()]);
  _fontsLoaded = true;
}

Widget _buildTestApp({required ProviderContainer container, Key? key}) =>
    UncontrolledProviderScope(
      key: key,
      container: container,
      child: Consumer(
        builder: (context, ref, _) => MaterialApp(
          theme: GainsTheme.light,
          darkTheme: GainsTheme.dark,
          themeMode: ref.watch(previewThemeProvider),
          home: Scaffold(
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 393),
                child: const SettingsScreen(),
              ),
            ),
          ),
        ),
      ),
    );

Future<void> _scrollToAndTap(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    220,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

const _sampleRoutine = Routine(
  id: 'routine-upper',
  name: 'Tren Superior',
  focus: ['Pecho', 'Espalda'],
  exercises: [
    RoutineExercise(
      exercise: Exercise(
        id: 'pectorals/barbell-bench-press',
        name: 'Press de banca con barra',
        muscle: 'pectorals',
        bodyPart: 'chest',
        equipment: 'barbell',
      ),
      weight: 60,
    ),
    RoutineExercise(
      exercise: Exercise(
        id: 'lats/cable-pulldown',
        name: 'Jalón al pecho en polea',
        muscle: 'lats',
        bodyPart: 'back',
        equipment: 'cable',
      ),
      weight: 45,
    ),
  ],
);

void main() {
  testWidgets(
    'muestra aviso cuando el usuario no tiene rutinas y cuando la caché ya está vacía',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final cache = ExerciseMediaCache(
        storage: InMemoryMediaCacheStorage(),
        client: MockClient(
          (_) async => http.Response.bytes(Uint8List(64), 200),
        ),
        networkEnabled: true,
      );
      addTearDown(cache.dispose);

      final container = ProviderContainer(
        overrides: [exerciseMediaCacheProvider.overrideWithValue(cache)],
      );
      addTearDown(container.dispose);
      container.read(profileProvider.notifier).setProfile(UserProfile.demo);

      await tester.pumpWidget(_buildTestApp(container: container));
      await tester.pumpAndSettle();

      await _scrollToAndTap(tester, find.text('Descargar rutinas'));
      expect(
        find.text('Crea o carga rutinas primero para descargar su material'),
        findsOneWidget,
      );
      expect(find.byType(Dialog), findsNothing);

      // Espera a que desaparezca el SnackBar flotante antes de pulsar la siguiente fila.
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      await _scrollToAndTap(tester, find.text('Limpiar caché'));
      expect(find.text('La caché ya está vacía'), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'descarga miniaturas y animaciones con progreso en vivo y actualiza estadísticas en Ajustes',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final storage = InMemoryMediaCacheStorage();
      final requestedPaths = <String>[];
      final firstGate = Completer<void>();
      var requestIndex = 0;

      final client = MockClient((request) async {
        requestedPaths.add(request.url.path);
        final current = requestIndex++;
        if (current == 0) {
          await firstGate.future;
        }
        if (request.url.path.endsWith('.gif')) {
          return http.Response.bytes(Uint8List(1024), 200);
        }
        return http.Response.bytes(Uint8List(512), 200);
      });

      final cache = ExerciseMediaCache(
        storage: storage,
        client: client,
        networkEnabled: true,
      );
      addTearDown(cache.dispose);

      final container = ProviderContainer(
        overrides: [exerciseMediaCacheProvider.overrideWithValue(cache)],
      );
      addTearDown(container.dispose);
      container.read(profileProvider.notifier).setProfile(UserProfile.demo);
      await container.read(routinesProvider.notifier).save(_sampleRoutine);

      await tester.pumpWidget(_buildTestApp(container: container));
      await tester.pumpAndSettle();

      // Estado inicial sin caché.
      await tester.scrollUntilVisible(
        find.text('MATERIAL OFFLINE'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Sin descargar'), findsOneWidget);
      expect(find.text('0 B'), findsOneWidget);

      await _scrollToAndTap(tester, find.text('Descargar rutinas'));
      expect(find.text('Descargar material de rutinas'), findsOneWidget);
      expect(find.textContaining('2 ejercicios (4 archivos)'), findsOneWidget);

      // Inicia descarga y verifica el indicador de progreso en vivo.
      await tester.tap(find.text('Descargar'));
      await tester.pump();
      expect(find.text('Descargando material'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.textContaining('de 4 archivos...'), findsOneWidget);

      // Libera la descarga y espera el resumen final.
      firstGate.complete();
      await tester.pumpAndSettle();

      expect(find.text('Material listo sin conexión'), findsOneWidget);
      expect(
        find.text('Material descargado: 4 nuevos, 0 ya en caché.'),
        findsOneWidget,
      );
      expect(requestedPaths.where((p) => p.endsWith('.thumb.webp')).length, 2);
      expect(requestedPaths.where((p) => p.endsWith('.gif')).length, 2);

      await tester.tap(find.text('Listo'));
      await tester.pumpAndSettle();

      // 2 ejercicios × (512 B + 1024 B) = 3072 B = 3.0 KB.
      expect(find.text('2 ej. · 3.0 KB'), findsOneWidget);
      expect(find.text('3.0 KB'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'muestra aviso claro cuando fallan descargas por falta de conexión',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final storage = InMemoryMediaCacheStorage();
      await storage.write(
        mediaCacheKeyFor(
          'pectorals/barbell-bench-press',
          ExerciseMediaKind.thumbnail,
        ),
        Uint8List(512),
      );

      final cache = ExerciseMediaCache(
        storage: storage,
        client: MockClient((_) async => http.Response('offline', 503)),
        networkEnabled: true,
      );
      addTearDown(cache.dispose);

      final container = ProviderContainer(
        overrides: [exerciseMediaCacheProvider.overrideWithValue(cache)],
      );
      addTearDown(container.dispose);
      container.read(profileProvider.notifier).setProfile(UserProfile.demo);
      await container.read(routinesProvider.notifier).save(_sampleRoutine);

      await tester.pumpWidget(_buildTestApp(container: container));
      await tester.pumpAndSettle();

      await _scrollToAndTap(tester, find.text('Descargar rutinas'));
      await tester.tap(find.text('Descargar'));
      await tester.pumpAndSettle();

      expect(find.text('Descarga parcial'), findsOneWidget);
      expect(
        find.textContaining('Material descargado: 0 nuevos, 1 ya en caché.'),
        findsOneWidget,
      );
      expect(
        find.textContaining('No se pudieron descargar 3 archivos'),
        findsOneWidget,
      );
      await tester.tap(find.text('Listo'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'limpia caché con confirmación danger y vuelve a estado vacío (0 B)',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final storage = InMemoryMediaCacheStorage();
      await storage.write(
        mediaCacheKeyFor(
          'pectorals/barbell-bench-press',
          ExerciseMediaKind.thumbnail,
        ),
        Uint8List(1024),
      );
      await storage.write(
        mediaCacheKeyFor(
          'pectorals/barbell-bench-press',
          ExerciseMediaKind.animation,
        ),
        Uint8List(2048),
      );

      final cache = ExerciseMediaCache(
        storage: storage,
        client: MockClient((_) async => http.Response('offline', 503)),
        networkEnabled: true,
      );
      addTearDown(cache.dispose);

      final container = ProviderContainer(
        overrides: [exerciseMediaCacheProvider.overrideWithValue(cache)],
      );
      addTearDown(container.dispose);
      container.read(profileProvider.notifier).setProfile(UserProfile.demo);

      await tester.pumpWidget(_buildTestApp(container: container));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Limpiar caché'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('1 ej. · 3.0 KB'), findsOneWidget);
      expect(find.text('3.0 KB'), findsOneWidget);

      // Cancelar no borra la caché.
      await _scrollToAndTap(tester, find.text('Limpiar caché'));
      expect(find.text('¿Limpiar caché de ejercicios?'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.text('3.0 KB'), findsOneWidget);

      // Confirmar borra la caché y actualiza a 0 B / Sin descargar.
      await _scrollToAndTap(tester, find.text('Limpiar caché'));
      expect(find.text('¿Limpiar caché de ejercicios?'), findsOneWidget);
      await tester.tap(find.text('Limpiar'));
      await tester.pumpAndSettle();

      expect(find.text('Caché de ejercicios limpiada'), findsOneWidget);
      expect(find.text('Sin descargar'), findsOneWidget);
      expect(find.text('0 B'), findsOneWidget);
      expect(await cache.getStats(), MediaCacheStats.empty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'renderiza sección MATERIAL OFFLINE a 393×852 en claro y oscuro sin overflow ni truncamiento',
    (tester) async {
      await _loadAppFonts();
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        final storage = InMemoryMediaCacheStorage();
        // Caso realista poblado (9 ejercicios de rutinas demo · 22.5 KB en caché).
        for (var i = 0; i < 9; i++) {
          await storage.write(
            mediaCacheKeyFor('group/ex-$i', ExerciseMediaKind.thumbnail),
            Uint8List(1024),
          );
          await storage.write(
            mediaCacheKeyFor('group/ex-$i', ExerciseMediaKind.animation),
            Uint8List(1536),
          );
        }

        final cache = ExerciseMediaCache(
          storage: storage,
          client: MockClient((_) async => http.Response('offline', 503)),
          networkEnabled: true,
        );
        addTearDown(cache.dispose);

        final container = ProviderContainer(
          overrides: [exerciseMediaCacheProvider.overrideWithValue(cache)],
        );
        addTearDown(container.dispose);
        container.read(profileProvider.notifier).setProfile(UserProfile.demo);
        container.read(userSettingsProvider.notifier).setThemeMode(mode);

        await tester.pumpWidget(
          _buildTestApp(container: container, key: ValueKey(mode)),
        );
        await tester.pumpAndSettle();

        final profileCardRect = tester.getRect(
          find.byType(SettingsProfileHeaderCard),
        );
        final expectedChevronRight = profileCardRect.right - 17.0;

        for (final label in const ['Descargar rutinas', 'Limpiar caché']) {
          final labelFinder = find.text(label);
          await tester.scrollUntilVisible(
            labelFinder,
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();

          final paragraph = tester.renderObject<RenderParagraph>(labelFinder);
          expect(
            paragraph.didExceedMaxLines,
            isFalse,
            reason: 'La etiqueta "$label" no debe truncarse en 393 px ($mode)',
          );

          final rowFinder = find.ancestor(
            of: labelFinder,
            matching: find.byType(SettingsRow),
          );
          final chevronFinder = find.descendant(
            of: rowFinder,
            matching: find.byWidgetPredicate(
              (w) =>
                  w is HugeIcon &&
                  w.icon == HugeIcons.strokeRoundedArrowRight01,
            ),
          );
          final chevronRect = tester.getRect(chevronFinder);
          expect(
            chevronRect.right,
            closeTo(expectedChevronRight, 1.0),
            reason:
                'Chevron de "$label" debe alinearse al borde derecho ($mode)',
          );
        }

        // Verifica también que los valores compactos no se trunquen.
        for (final valueText in const ['9 ej. · 22.5 KB', '22.5 KB']) {
          final valueFinder = find.text(valueText);
          expect(valueFinder, findsOneWidget);
          final valueParagraph = tester.renderObject<RenderParagraph>(
            valueFinder,
          );
          expect(
            valueParagraph.didExceedMaxLines,
            isFalse,
            reason: 'El valor "$valueText" no debe truncarse en 393 px ($mode)',
          );
        }

        expect(tester.takeException(), isNull);
      }
    },
  );
}
