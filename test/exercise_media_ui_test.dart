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
import 'package:gains/design_system/exercise_media_view.dart';
import 'package:gains/design_system/gains_theme.dart';
import 'package:gains/features/routines/data/routines_store.dart';
import 'package:gains/features/routines/domain/routine_models.dart';
import 'package:gains/features/routines/presentation/exercise_picker.dart';
import 'package:gains/features/routines/presentation/routine_widgets.dart';
import 'package:gains/features/workout/domain/workout_session.dart';
import 'package:gains/features/workout/presentation/workout_screen.dart';

/// GIF 1×1 transparente válido en memoria para pruebas de widget.
final Uint8List _valid1x1Gif = base64Decode(
  'R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7',
);

/// PNG 1×1 transparente válido en memoria para pruebas de widget.
final Uint8List _valid1x1Png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

const _sampleExercises = [
  Exercise(
    id: 'pectorals/barbell-bench-press',
    name: 'Press de banca con barra',
    muscle: 'pectorals',
    bodyPart: 'chest',
    equipment: 'barbell',
  ),
  Exercise(
    id: 'lats/lat-pulldown',
    name: 'Jalón al pecho en polea',
    muscle: 'lats',
    bodyPart: 'back',
    equipment: 'cable',
  ),
];

void main() {
  group('ExercisePicker media UI', () {
    testWidgets(
      'muestra miniaturas .thumb.webp cuando el caché recibe bytes válidos',
      (tester) async {
        final requestedPaths = <String>[];
        final storage = InMemoryMediaCacheStorage();
        final client = MockClient((request) async {
          requestedPaths.add(request.url.path);
          return http.Response.bytes(_valid1x1Png, 200);
        });
        final cache = ExerciseMediaCache(
          storage: storage,
          client: client,
          networkEnabled: true,
        );
        addTearDown(cache.dispose);

        for (final theme in [GainsTheme.light, GainsTheme.dark]) {
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                exerciseCatalogProvider.overrideWith(
                  (ref) async => _sampleExercises,
                ),
                exerciseMediaCacheProvider.overrideWithValue(cache),
              ],
              child: MaterialApp(
                theme: theme,
                home: Builder(
                  builder: (context) => Scaffold(
                    body: Center(
                      child: ElevatedButton(
                        onPressed: () => showExercisePicker(context),
                        child: const Text('Abrir selector'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );

          await tester.tap(find.text('Abrir selector'));
          await tester.pumpAndSettle();

          final mediaViews = tester
              .widgetList<ExerciseMediaView>(find.byType(ExerciseMediaView))
              .toList();
          expect(mediaViews, hasLength(2));
          for (final view in mediaViews) {
            expect(view.kind, ExerciseMediaKind.thumbnail);
          }

          expect(find.byType(Image), findsNWidgets(2));
          expect(tester.takeException(), isNull);

          await tester.tap(find.byTooltip('Cerrar'));
          await tester.pumpAndSettle();
        }

        expect(
          requestedPaths,
          containsAll([
            endsWith('/pectorals/barbell-bench-press.thumb.webp'),
            endsWith('/lats/lat-pulldown.thumb.webp'),
          ]),
        );
        expect(requestedPaths.any((p) => p.endsWith('.gif')), isFalse);
      },
    );

    testWidgets(
      'muestra fallback limpio sin errores cuando falla la red en ExercisePicker',
      (tester) async {
        final storage = InMemoryMediaCacheStorage();
        final failingClient = MockClient(
          (_) async => throw const SocketException('Sin conexión'),
        );
        final cache = ExerciseMediaCache(
          storage: storage,
          client: failingClient,
          networkEnabled: true,
        );
        addTearDown(cache.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              exerciseCatalogProvider.overrideWith(
                (ref) async => _sampleExercises,
              ),
              exerciseMediaCacheProvider.overrideWithValue(cache),
            ],
            child: MaterialApp(
              theme: GainsTheme.dark,
              home: Builder(
                builder: (context) => Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () => showExercisePicker(context),
                      child: const Text('Abrir selector'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Abrir selector'));
        await tester.pumpAndSettle();

        expect(find.byType(ExerciseMediaView), findsNWidgets(2));
        expect(find.byType(Image), findsNothing);
        expect(
          find.descendant(
            of: find.byType(ExerciseMediaView),
            matching: find.byType(HugeIcon),
          ),
          findsNWidgets(2),
        );
        expect(
          find.text('Sin conexión · Se mostrará al descargar'),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('RoutineExerciseTile media UI', () {
    testWidgets(
      'muestra miniatura .thumb.webp al recibir bytes y fallback al fallar red',
      (tester) async {
        const item = RoutineExercise(
          exercise: Exercise(
            id: 'pectorals/barbell-bench-press',
            name: 'Press de banca con barra',
            muscle: 'pectorals',
            bodyPart: 'chest',
            equipment: 'barbell',
          ),
          sets: 4,
          reps: 8,
          weight: 60,
          loadType: 'Barra',
        );

        // 1. Caso online con bytes válidos (.thumb.webp) en tema claro y oscuro.
        final requestedPaths = <String>[];
        final onlineCache = ExerciseMediaCache(
          storage: InMemoryMediaCacheStorage(),
          client: MockClient((request) async {
            requestedPaths.add(request.url.path);
            return http.Response.bytes(_valid1x1Png, 200);
          }),
          networkEnabled: true,
        );
        addTearDown(onlineCache.dispose);

        for (final theme in [GainsTheme.light, GainsTheme.dark]) {
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                exerciseMediaCacheProvider.overrideWithValue(onlineCache),
              ],
              child: MaterialApp(
                theme: theme,
                home: const Scaffold(
                  body: Padding(
                    padding: EdgeInsets.all(16),
                    child: RoutineExerciseTile(item: item),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final mediaView = tester.widget<ExerciseMediaView>(
            find.byType(ExerciseMediaView),
          );
          expect(mediaView.exerciseId, 'pectorals/barbell-bench-press');
          expect(mediaView.kind, ExerciseMediaKind.thumbnail);
          expect(mediaView.equipment, 'Barra');
          expect(find.byType(Image), findsOneWidget);
          expect(tester.takeException(), isNull);
        }

        expect(
          requestedPaths,
          contains(endsWith('/pectorals/barbell-bench-press.thumb.webp')),
        );

        // 2. Caso offline con fallback limpio.
        final offlineCache = ExerciseMediaCache(
          storage: InMemoryMediaCacheStorage(),
          client: MockClient((_) async => http.Response('Offline', 503)),
          networkEnabled: true,
        );
        addTearDown(offlineCache.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              exerciseMediaCacheProvider.overrideWithValue(offlineCache),
            ],
            child: MaterialApp(
              theme: GainsTheme.dark,
              home: const Scaffold(
                body: Padding(
                  padding: EdgeInsets.all(16),
                  child: RoutineExerciseTile(item: item),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(Image), findsNothing);
        expect(
          find.descendant(
            of: find.byType(ExerciseMediaView),
            matching: find.byType(HugeIcon),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('WorkoutScreen Técnica media UI', () {
    testWidgets(
      'muestra animación .gif al recibir bytes válidos en tema claro y oscuro',
      (tester) async {
        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final requestedPaths = <String>[];
        final cache = ExerciseMediaCache(
          storage: InMemoryMediaCacheStorage(),
          client: MockClient((request) async {
            requestedPaths.add(request.url.path);
            return http.Response.bytes(_valid1x1Gif, 200);
          }),
          networkEnabled: true,
        );
        addTearDown(cache.dispose);

        for (final theme in [GainsTheme.light, GainsTheme.dark]) {
          final controller = WorkoutSessionController(
            routineName: 'Pecho y Fuerza',
            exercises: const [
              WorkoutExercise(
                id: 'pectorals/barbell-bench-press',
                name: 'Press de banca con barra',
                muscle: 'Pecho',
                equipment: 'Barra',
                sets: 3,
                reps: 8,
                weight: 60,
              ),
            ],
          );

          await tester.pumpWidget(
            ProviderScope(
              overrides: [exerciseMediaCacheProvider.overrideWithValue(cache)],
              child: MaterialApp(
                theme: theme,
                home: WorkoutScreen(
                  controller: controller,
                  showCoachmark: false,
                  onMinimize: () {},
                  onDiscard: () {},
                  onSave: (_) {},
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final mediaView = tester.widget<ExerciseMediaView>(
            find.byType(ExerciseMediaView),
          );
          expect(mediaView.exerciseId, 'pectorals/barbell-bench-press');
          expect(mediaView.kind, ExerciseMediaKind.animation);
          expect(mediaView.showOfflineHint, isTrue);
          expect(mediaView.fit, BoxFit.contain);
          expect(find.byType(Image), findsOneWidget);
          expect(
            find.text('Sin conexión · Se mostrará al descargar'),
            findsNothing,
          );
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(const SizedBox.shrink());
          controller.dispose();
        }

        expect(
          requestedPaths,
          contains(endsWith('/pectorals/barbell-bench-press.gif')),
        );
      },
    );

    testWidgets(
      'muestra fallback "Sin conexión · Se mostrará al descargar" sin error en claro y oscuro',
      (tester) async {
        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final failingCache = ExerciseMediaCache(
          storage: InMemoryMediaCacheStorage(),
          client: MockClient(
            (_) async => throw const SocketException('Modo avión'),
          ),
          networkEnabled: true,
        );
        addTearDown(failingCache.dispose);

        for (final theme in [GainsTheme.light, GainsTheme.dark]) {
          final controller = WorkoutSessionController(
            routineName: 'Espalda',
            exercises: const [
              WorkoutExercise(
                id: 'lats/lat-pulldown',
                name: 'Jalón al pecho en polea',
                muscle: 'Espalda',
                equipment: 'Polea',
                sets: 3,
                reps: 10,
                weight: 45,
              ),
            ],
          );

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                exerciseMediaCacheProvider.overrideWithValue(failingCache),
              ],
              child: MaterialApp(
                theme: theme,
                home: WorkoutScreen(
                  controller: controller,
                  showCoachmark: false,
                  onMinimize: () {},
                  onDiscard: () {},
                  onSave: (_) {},
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(ExerciseMediaView), findsOneWidget);
          expect(find.byType(Image), findsNothing);
          expect(
            find.text('Sin conexión · Se mostrará al descargar'),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: find.byType(ExerciseMediaView),
              matching: find.byType(HugeIcon),
            ),
            findsWidgets,
          );
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(const SizedBox.shrink());
          controller.dispose();
        }
      },
    );

    testWidgets(
      'conserva Image.asset cuando el ejercicio proporciona imageAsset local',
      (tester) async {
        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        var networkCalls = 0;
        final cache = ExerciseMediaCache(
          storage: InMemoryMediaCacheStorage(),
          client: MockClient((_) async {
            networkCalls++;
            return http.Response.bytes(_valid1x1Gif, 200);
          }),
          networkEnabled: true,
        );
        addTearDown(cache.dispose);

        final controller = WorkoutSessionController(
          routineName: 'Espalda',
          exercises: const [
            WorkoutExercise(
              id: 'lats/lat-pulldown',
              name: 'Jalón al pecho en polea',
              muscle: 'Espalda',
              equipment: 'Polea',
              sets: 3,
              reps: 10,
              weight: 45,
              imageAsset: 'assets/figma/workout_exercise.png',
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [exerciseMediaCacheProvider.overrideWithValue(cache)],
            child: MaterialApp(
              theme: GainsTheme.light,
              home: WorkoutScreen(
                controller: controller,
                showCoachmark: false,
                onMinimize: () {},
                onDiscard: () {},
                onSave: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ExerciseMediaView), findsNothing);
        expect(find.byType(Image), findsOneWidget);
        expect(networkCalls, 0);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        controller.dispose();
      },
    );
  });
}
