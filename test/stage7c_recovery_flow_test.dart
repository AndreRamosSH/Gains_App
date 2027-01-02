import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gains/app/gains_app.dart';
import 'package:gains/core/database/app_bootstrap.dart';
import 'package:gains/core/database/database_provider.dart';
import 'package:gains/core/database/gains_database.dart';
import 'package:gains/features/history/data/history_store.dart';
import 'package:gains/features/profile/data/profile_store.dart';
import 'package:gains/features/profile/domain/user_profile.dart';
import 'package:gains/features/routines/data/routines_store.dart';
import 'package:gains/features/routines/domain/routine_models.dart';
import 'package:gains/features/shell/presentation/gains_shell.dart';
import 'package:gains/features/workout/data/active_workout_draft_store.dart';
import 'package:gains/features/workout/domain/workout_session.dart';
import 'package:gains/features/workout/presentation/workout_screen.dart';

const _testRoutine = Routine(
  id: 'custom-recovery-push',
  name: 'Empuje Recuperable',
  focus: ['Pecho', 'Tríceps'],
  exercises: [
    RoutineExercise(
      exercise: Exercise(
        id: 'pectorals/barbell-bench-press',
        name: 'Press de banca con barra',
        muscle: 'pectorals',
        bodyPart: 'chest',
        equipment: 'barbell',
      ),
      sets: 3,
      reps: 8,
      weight: 60.0,
      restSeconds: 90,
      loadType: 'Barra',
    ),
  ],
);

Future<void> _seedProfileAndRoutine(GainsDatabase db) async {
  final setupContainer = ProviderContainer(
    overrides: [gainsDatabaseProvider.overrideWithValue(db)],
  );
  try {
    await setupContainer
        .read(profileProvider.notifier)
        .setProfile(UserProfile.demo);
    await setupContainer.read(routinesProvider.notifier).save(_testRoutine);
  } finally {
    setupContainer.dispose();
  }
}

Future<void> _configureViewport(WidgetTester tester) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpFreshApp(
  WidgetTester tester,
  GainsDatabase db, {
  Key? scopeKey,
  List<Override> additionalOverrides = const [],
}) async {
  await tester.pumpWidget(
    ProviderScope(
      key: scopeKey ?? UniqueKey(),
      overrides: [
        gainsDatabaseProvider.overrideWithValue(db),
        ...additionalOverrides,
      ],
      child: const GainsApp(),
    ),
  );
  await tester.pumpAndSettle();
}

class _FailingHistoryStore extends WorkoutHistoryStore {
  _FailingHistoryStore();

  @override
  Future<void> addSession(WorkoutSummary summary) async {
    throw StateError('Fallo de escritura simulado');
  }
}

Future<void> _unmountApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

Future<void> _startSessionDismissCoachmarkAndCompleteSet1(
  WidgetTester tester,
) async {
  final skipHomeCoachmark = find.byKey(const ValueKey('home-coachmark-skip'));
  if (skipHomeCoachmark.evaluate().isNotEmpty) {
    await tester.tap(skipHomeCoachmark);
    await tester.pumpAndSettle();
  }

  final startButton = find.byTooltip('Iniciar entrenamiento').first;
  await tester.ensureVisible(startButton);
  await tester.pumpAndSettle();
  await tester.tap(startButton);
  await tester.pumpAndSettle();

  expect(find.byType(WorkoutScreen), findsOneWidget);

  // Descartar coachmark si está visible.
  final skipCoachmark = find.byKey(const ValueKey('workout-coachmark-skip'));
  if (skipCoachmark.evaluate().isNotEmpty) {
    await tester.tap(skipCoachmark);
    await tester.pumpAndSettle();
  }

  // Marcar serie 1 como completada.
  final completeSet1 = find.byTooltip('Completar serie 1');
  await tester.ensureVisible(completeSet1);
  await tester.pumpAndSettle();
  await tester.tap(completeSet1);
  await tester.pumpAndSettle();

  // Cerrar el overlay de descanso automático si apareció.
  final skipRest = find.text('Omitir descanso');
  if (skipRest.evaluate().isNotEmpty) {
    await tester.tap(skipRest);
    await tester.pumpAndSettle();
  }

  expect(find.byTooltip('Desmarcar serie 1'), findsOneWidget);
}

void main() {
  group('Etapa 7C — Flujo end-to-end de recuperación de sesión', () {
    late GainsDatabase db;

    setUp(() {
      db = GainsDatabase.inMemory();
    });

    tearDown(() async {
      await db.close();
    });

    testWidgets('restablecer datos descarta también la sesión minimizada', (
      tester,
    ) async {
      await _configureViewport(tester);
      await _seedProfileAndRoutine(db);
      await _pumpFreshApp(tester, db);
      await _startSessionDismissCoachmarkAndCompleteSet1(tester);

      await tester.tap(find.byTooltip('Minimizar entrenamiento'));
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(GainsShell)),
      );
      expect(container.read(activeWorkoutProvider), isNotNull);
      expect(find.textContaining('Entreno activo'), findsWidgets);

      await resetAllDataInContainer(container, keepProfile: true);
      await tester.pumpAndSettle();

      expect(container.read(activeWorkoutProvider), isNull);
      expect(find.textContaining('Entreno activo'), findsNothing);
      expect(await db.select(db.activeWorkoutDraftsTable).get(), isEmpty);
      await _unmountApp(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('fallo de guardado conserva el borrador para reintentar', (
      tester,
    ) async {
      await _configureViewport(tester);
      await _seedProfileAndRoutine(db);
      await _pumpFreshApp(
        tester,
        db,
        additionalOverrides: [
          workoutHistoryProvider.overrideWith((ref) => _FailingHistoryStore()),
        ],
      );
      await _startSessionDismissCoachmarkAndCompleteSet1(tester);
      await tester.tap(find.byTooltip('Terminar entrenamiento'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Terminar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar en Historial'));
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(GainsShell)),
      );
      expect(container.read(activeWorkoutProvider), isNotNull);
      expect(
        find.textContaining('No se pudo guardar el entrenamiento'),
        findsOneWidget,
      );
      expect(await db.select(db.activeWorkoutDraftsTable).get(), isNotEmpty);
      expect(await db.select(db.workoutSessionsTable).get(), isEmpty);

      await _unmountApp(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'iniciar sesión, marcar serie 1 y reiniciar muestra diálogo Entrenamiento interrumpido y Reanudar restaura el estado exacto',
      (tester) async {
        await _configureViewport(tester);
        await _seedProfileAndRoutine(db);

        // 1. Primer ProviderScope: iniciar rutina, descartar coachmark y completar serie 1.
        await _pumpFreshApp(tester, db);
        expect(find.byType(GainsShell), findsOneWidget);

        await _startSessionDismissCoachmarkAndCompleteSet1(tester);

        // Comprobar que el borrador existe en Drift con routineId y no se reescribe en ticks del timer.
        final draftBeforeTicks = await (db.select(
          db.activeWorkoutDraftsTable,
        )..where((t) => t.id.equals(1))).getSingleOrNull();
        expect(draftBeforeTicks, isNotNull);
        expect(draftBeforeTicks!.routineId, _testRoutine.id);
        expect(draftBeforeTicks.routineName, _testRoutine.name);

        // Avanzar 3 segundos (ticks del cronómetro): no debe disparar saveDraft.
        await tester.pump(const Duration(seconds: 3));
        final draftAfterTicks = await (db.select(
          db.activeWorkoutDraftsTable,
        )..where((t) => t.id.equals(1))).getSingle();
        expect(draftAfterTicks.updatedAt, draftBeforeTicks.updatedAt);

        // 2. Simular cierre/recarga (F5): desmontar primer ProviderScope y montar uno fresco.
        await _unmountApp(tester);
        await _pumpFreshApp(tester, db);

        // Aparece el diálogo de recuperación con los textos exactos.
        expect(
          find.byKey(const ValueKey('interrupted-workout-confirm-dialog')),
          findsOneWidget,
        );
        expect(find.text('Entrenamiento interrumpido'), findsOneWidget);
        expect(
          find.text(
            'Tienes una sesión sin terminar de Empuje Recuperable. ¿Quieres retomarla?',
          ),
          findsOneWidget,
        );
        expect(find.text('Reanudar'), findsOneWidget);
        expect(find.text('Descartar'), findsOneWidget);

        // 3. Pulsar Reanudar abre WorkoutScreen con la serie 1 aún completada.
        await tester.tap(find.text('Reanudar'));
        await tester.pumpAndSettle();

        expect(find.byType(WorkoutScreen), findsOneWidget);
        expect(find.byTooltip('Desmarcar serie 1'), findsOneWidget);
        expect(find.byTooltip('Completar serie 2'), findsOneWidget);

        final shellContainer = ProviderScope.containerOf(
          tester.element(find.byType(WorkoutScreen)),
        );
        final restored = shellContainer.read(activeWorkoutProvider);
        expect(restored, isNotNull);
        expect(restored!.routineId, _testRoutine.id);
        expect(restored.completedSets, 1);

        await _unmountApp(tester);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'pulsar Descartar en Entrenamiento interrumpido limpia el borrador y no vuelve a mostrarse al reiniciar',
      (tester) async {
        await _configureViewport(tester);
        await _seedProfileAndRoutine(db);

        // 1. Iniciar sesión y completar serie 1 para dejar un borrador activo.
        await _pumpFreshApp(tester, db);
        await _startSessionDismissCoachmarkAndCompleteSet1(tester);
        await _unmountApp(tester);

        // 2. Nuevo ProviderScope: aparece diálogo -> pulsar Descartar.
        await _pumpFreshApp(tester, db);
        expect(find.text('Entrenamiento interrumpido'), findsOneWidget);

        await tester.tap(find.text('Descartar'));
        await tester.pumpAndSettle();

        expect(find.text('Entrenamiento interrumpido'), findsNothing);
        expect(find.byType(WorkoutScreen), findsNothing);
        expect(await db.select(db.activeWorkoutDraftsTable).get(), isEmpty);

        final shellContainer = ProviderScope.containerOf(
          tester.element(find.byType(GainsShell)),
        );
        expect(shellContainer.read(activeWorkoutProvider), isNull);

        // 3. Tercer ProviderScope fresco: no vuelve a mostrar el diálogo.
        await _unmountApp(tester);
        await _pumpFreshApp(tester, db);

        expect(find.byType(GainsShell), findsOneWidget);
        expect(find.text('Entrenamiento interrumpido'), findsNothing);
        expect(find.byType(WorkoutScreen), findsNothing);

        await _unmountApp(tester);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'terminar y guardar entrenamiento limpia borrador y persiste la sesión en Historial y Progreso tras reiniciar',
      (tester) async {
        await _configureViewport(tester);
        await _seedProfileAndRoutine(db);

        // 1. Primer ProviderScope: completar serie 1, terminar y guardar en Historial.
        await _pumpFreshApp(tester, db);
        await _startSessionDismissCoachmarkAndCompleteSet1(tester);

        await tester.tap(find.byTooltip('Terminar entrenamiento'));
        await tester.pumpAndSettle();
        expect(find.text('¿Terminar entrenamiento antes?'), findsOneWidget);

        await tester.tap(find.text('Terminar'));
        await tester.pumpAndSettle();
        expect(find.text('¡Entreno Finalizado!'), findsOneWidget);

        await tester.tap(find.text('Guardar en Historial'));
        await tester.pumpAndSettle();

        // Borrador eliminado y sesión ya visible en Historial.
        expect(find.byType(WorkoutScreen), findsNothing);
        expect(find.text('Empuje Recuperable'), findsOneWidget);
        expect(await db.select(db.activeWorkoutDraftsTable).get(), isEmpty);

        // Asegurar flush antes de simular reinicio.
        final container1 = ProviderScope.containerOf(
          tester.element(find.byType(GainsShell)),
        );
        await Future.wait([
          container1.read(workoutHistoryProvider.notifier).flush(),
          container1.read(activeWorkoutDraftStoreProvider).flush(),
        ]);

        // 2. Nuevo ProviderScope fresco: sin diálogo de recuperación; sesión en Historial y Progreso.
        await _unmountApp(tester);
        await _pumpFreshApp(tester, db);

        expect(find.byType(GainsShell), findsOneWidget);
        expect(find.text('Entrenamiento interrumpido'), findsNothing);
        expect(find.byType(WorkoutScreen), findsNothing);

        // Verificar Historial.
        await tester.tap(find.byTooltip('Historial'));
        await tester.pumpAndSettle();
        expect(find.text('Sin sesiones registradas'), findsNothing);
        expect(find.text('Empuje Recuperable'), findsOneWidget);

        // Verificar Progreso (racha activa 1 SEM y 480 kg de volumen = 60 kg x 8 reps).
        await tester.tap(find.byTooltip('Progreso'));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('progress_attendance_card')),
          findsOneWidget,
        );
        expect(find.text('1 SEM'), findsOneWidget);
        expect(find.byKey(const Key('progress_volume_card')), findsOneWidget);
        expect(find.text('480 kg'), findsOneWidget);

        final container2 = ProviderScope.containerOf(
          tester.element(find.byType(GainsShell)),
        );
        final stats = container2.read(workoutStatsProvider);
        expect(stats.totalSessions, 1);
        expect(stats.weeklyAttendance, 1);
        expect(stats.totalVolumeKg, 480.0);

        await _unmountApp(tester);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'un borrador corrupto en Drift se limpia silenciosamente al montar GainsShell',
      (tester) async {
        await _configureViewport(tester);
        await _seedProfileAndRoutine(db);

        // Insertar un borrador corrupto directamente en SQLite.
        await db
            .into(db.activeWorkoutDraftsTable)
            .insertOnConflictUpdate(
              ActiveWorkoutDraftsTableCompanion(
                id: const Value(1),
                routineId: const Value('broken-id'),
                routineName: const Value('Rutina Corrupta'),
                startedAt: Value(DateTime(2027, 4, 1, 10, 0)),
                exerciseIndex: const Value(0),
                showLoad: const Value(false),
                payloadJson: const Value('{json-invalido'),
                updatedAt: Value(DateTime(2027, 4, 1, 10, 5)),
              ),
            );

        await _pumpFreshApp(tester, db);

        expect(find.byType(GainsShell), findsOneWidget);
        expect(find.text('Entrenamiento interrumpido'), findsNothing);
        expect(find.byType(WorkoutScreen), findsNothing);
        expect(await db.select(db.activeWorkoutDraftsTable).get(), isEmpty);

        await _unmountApp(tester);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
