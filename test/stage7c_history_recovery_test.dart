import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gains/core/database/app_bootstrap.dart';
import 'package:gains/core/database/database_provider.dart';
import 'package:gains/core/database/gains_database.dart';
import 'package:gains/features/history/data/history_store.dart';
import 'package:gains/features/profile/domain/user_profile.dart';
import 'package:gains/features/workout/data/active_workout_draft_store.dart';
import 'package:gains/features/workout/domain/workout_session.dart';

void main() {
  group('Etapa 7C — Historial Drift y recuperación de sesión activa', () {
    late GainsDatabase db;

    setUp(() {
      db = GainsDatabase.inMemory();
    });

    tearDown(() async {
      await db.close();
    });

    ProviderContainer createContainer() => ProviderContainer(
      overrides: [gainsDatabaseProvider.overrideWithValue(db)],
    );

    const benchPress = WorkoutExercise(
      id: 'pectorals/barbell-bench-press',
      name: 'Press de banca con barra',
      muscle: 'Pecho',
      equipment: 'Barra',
      sets: 2,
      reps: 8,
      weight: 60.0,
      restSeconds: 120,
      previousWeight: 57.5,
      imageAsset: 'assets/figma/workout_exercise.png',
    );

    const pulldown = WorkoutExercise(
      id: 'lats/cable-pulldown',
      name: 'Jalón al pecho en polea',
      muscle: 'Espalda',
      equipment: 'Polea',
      sets: 2,
      reps: 10,
      weight: 45.0,
      restSeconds: 90,
      previousWeight: 42.5,
    );

    test(
      'arranque limpio mantiene 0 sesiones y ningún borrador activo tras hidratar',
      () async {
        final container = createContainer();
        addTearDown(container.dispose);

        await container.read(appHydrationProvider.future);

        expect(container.read(workoutHistoryProvider), isEmpty);
        expect(container.read(visibleWorkoutHistoryProvider), isEmpty);
        expect(
          await container.read(activeWorkoutDraftStoreProvider).loadDraft(),
          isNull,
        );
        expect(await db.select(db.workoutSessionsTable).get(), isEmpty);
        expect(await db.select(db.workoutSessionExercisesTable).get(), isEmpty);
        expect(await db.select(db.activeWorkoutDraftsTable).get(), isEmpty);
      },
    );

    test(
      'persiste WorkoutHistoryStore (addSession, ejercicios, removeSession, clearHistory y loadDemoData) entre dos ProviderContainer',
      () async {
        final t1 = DateTime(2027, 3, 10, 18, 30);
        final t2 = DateTime(2027, 3, 12, 19, 15);
        final t3 = DateTime(2027, 3, 14, 17, 45);

        final container1 = createContainer();
        final store1 = container1.read(workoutHistoryProvider.notifier);

        await store1.addSession(
          WorkoutSummary(
            routineId: 'custom-empuje',
            routineName: 'Empuje A',
            duration: const Duration(minutes: 48, seconds: 20),
            completedSets: 7,
            totalSets: 8,
            volume: 3420.5,
            completedAt: t1,
            personalRecord: 65.0,
            personalRecordExerciseName: 'Press de banca con barra',
            notes: 'Excelente técnica en la última serie.',
            exercises: const [
              WorkoutSummaryExercise(
                id: 'pectorals/barbell-bench-press',
                name: 'Press de banca con barra',
                completedSets: 4,
                volume: 2080.0,
              ),
              WorkoutSummaryExercise(
                id: 'delts/dumbbell-lateral-raise',
                name: 'Elevaciones laterales',
                completedSets: 3,
                volume: 1340.5,
              ),
            ],
          ),
        );
        await store1.addSession(
          WorkoutSummary(
            id: 'session-manual-t2',
            routineId: 'custom-tiron',
            routineName: 'Tirón B',
            duration: const Duration(minutes: 52),
            completedSets: 6,
            totalSets: 6,
            volume: 2850.0,
            completedAt: t2,
            exercises: const [
              WorkoutSummaryExercise(
                id: 'lats/cable-pulldown',
                name: 'Jalón al pecho en polea',
                completedSets: 3,
                volume: 1350.0,
              ),
              WorkoutSummaryExercise(
                id: 'upper-back/barbell-bent-over-row',
                name: 'Remo con barra',
                completedSets: 3,
                volume: 1500.0,
              ),
            ],
          ),
        );
        await store1.addSession(
          WorkoutSummary(
            routineName: 'Piernas C',
            duration: const Duration(minutes: 40),
            completedSets: 5,
            volume: 2100.0,
            completedAt: t3,
            exercises: const [
              WorkoutSummaryExercise(
                id: 'glutes/barbell-full-squat',
                name: 'Sentadilla con barra',
                completedSets: 5,
                volume: 2100.0,
              ),
            ],
          ),
        );

        final inMemory1 = container1.read(workoutHistoryProvider);
        expect(inMemory1, hasLength(3));
        expect(inMemory1.every((s) => s.id != null && s.id!.isNotEmpty), isTrue);
        container1.dispose();

        // Segundo ProviderContainer hidrata desde la misma GainsDatabase.inMemory().
        final container2 = createContainer();
        expect(container2.read(workoutHistoryProvider), isEmpty);
        await container2.read(appHydrationProvider.future);

        final hydrated = container2.read(workoutHistoryProvider);
        expect(hydrated, hasLength(3));
        // Orden descendente por completedAt: t3, t2, t1.
        expect(hydrated[0].routineName, 'Piernas C');
        expect(hydrated[0].completedAt, t3);
        expect(hydrated[0].totalSets, 5);

        expect(hydrated[1].id, 'session-manual-t2');
        expect(hydrated[1].routineName, 'Tirón B');
        expect(hydrated[1].completedAt, t2);
        expect(hydrated[1].exercises, hasLength(2));
        expect(hydrated[1].exercises[0].id, 'lats/cable-pulldown');
        expect(hydrated[1].exercises[1].id, 'upper-back/barbell-bent-over-row');

        expect(hydrated[2].routineName, 'Empuje A');
        expect(hydrated[2].routineId, 'custom-empuje');
        expect(hydrated[2].completedAt, t1);
        expect(hydrated[2].duration, const Duration(minutes: 48, seconds: 20));
        expect(hydrated[2].completedSets, 7);
        expect(hydrated[2].totalSets, 8);
        expect(hydrated[2].volume, 3420.5);
        expect(hydrated[2].personalRecord, 65.0);
        expect(
          hydrated[2].personalRecordExerciseName,
          'Press de banca con barra',
        );
        expect(hydrated[2].notes, 'Excelente técnica en la última serie.');
        expect(hydrated[2].exercises, hasLength(2));
        expect(hydrated[2].exercises[0].name, 'Press de banca con barra');
        expect(hydrated[2].exercises[1].name, 'Elevaciones laterales');

        // removeSession elimina sesión y sus ejercicios en cascada (ON DELETE CASCADE).
        final store2 = container2.read(workoutHistoryProvider.notifier);
        await store2.removeSession(hydrated[1]);
        expect(container2.read(workoutHistoryProvider), hasLength(2));
        final remainingExerciseRows = await db
            .select(db.workoutSessionExercisesTable)
            .get();
        expect(remainingExerciseRows, hasLength(3));
        expect(
          remainingExerciseRows.any((r) => r.sessionId == 'session-manual-t2'),
          isFalse,
        );

        // removeSessionAt elimina el primer elemento (t3).
        await store2.removeSessionAt(0);
        expect(container2.read(workoutHistoryProvider), hasLength(1));
        expect(container2.read(workoutHistoryProvider).single.routineName, 'Empuje A');

        // clearHistory vacía memoria y tablas de sesiones en Drift.
        await store2.clearHistory();
        expect(container2.read(workoutHistoryProvider), isEmpty);
        expect(await db.select(db.workoutSessionsTable).get(), isEmpty);
        expect(await db.select(db.workoutSessionExercisesTable).get(), isEmpty);

        // loadDemoData persiste las 11 sesiones demo en Drift atómicamente.
        await store2.loadDemoData();
        expect(container2.read(workoutHistoryProvider), hasLength(11));
        container2.dispose();

        // Un tercer contenedor hidrata exactamente las 11 sesiones demo y sus ejercicios.
        final container3 = createContainer();
        addTearDown(container3.dispose);
        await container3.read(appHydrationProvider.future);
        final hydratedDemo = container3.read(workoutHistoryProvider);
        expect(hydratedDemo, hasLength(11));
        expect(hydratedDemo.first.exercises, hasLength(4));
        expect(
          hydratedDemo.first.completedAt!.isAfter(hydratedDemo.last.completedAt!),
          isTrue,
        );
      },
    );

    test(
      'persiste y restaura borrador activo con series, estado visual y descanso vigente o expirado',
      () async {
        final startedAt = DateTime(2027, 4, 1, 10, 0, 0);
        var clock = startedAt;

        final controller = WorkoutSessionController(
          routineId: 'demo-full',
          routineName: 'Rutina de Cuerpo Completo',
          exercises: const [benchPress, pulldown],
          now: () => clock,
        );
        addTearDown(controller.dispose);

        // Mutaciones del usuario sobre el primer ejercicio.
        controller.editSet(0, weight: 62.5, reps: 9);
        controller.toggleSet(0, autoStartRest: false);
        controller.addSet();
        controller.editWeightInput(2, '65,5', unit: WeightUnit.kg);
        controller.editRepsInput(2, '0'); // marca repsValid = false

        // Cambia al segundo ejercicio, activa modo carga e inicia descanso.
        controller.selectExercise(1);
        controller.setMode(true);
        controller.editWeightInput(0, '50');
        clock = startedAt.add(const Duration(minutes: 12, seconds: 30));
        controller.toggleSet(0); // inicia descanso de 90s -> restUntil = 10:14:00
        controller.adjustRest(15); // restUntil = 10:14:15

        final container1 = createContainer();
        final draftStore1 = container1.read(activeWorkoutDraftStoreProvider);
        await draftStore1.saveDraft(controller);
        container1.dispose();

        // Recuperación mientras el descanso sigue vigente (10:13:00 -> quedan 75s).
        final container2 = createContainer();
        addTearDown(container2.dispose);
        final draftStore2 = container2.read(activeWorkoutDraftStoreProvider);
        final draft = await draftStore2.loadDraft();

        expect(draft, isNotNull);
        expect(draft!.routineId, 'demo-full');
        expect(draft.routineName, 'Rutina de Cuerpo Completo');
        expect(draft.startedAt, startedAt);
        expect(draft.exerciseIndex, 1);
        expect(draft.showLoad, isTrue);
        expect(draft.restUntil, DateTime(2027, 4, 1, 10, 14, 15));
        expect(draft.restBaseSeconds, 90);

        final activeNow = DateTime(2027, 4, 1, 10, 13, 0);
        final restoredActive = draft.restoreController(now: () => activeNow);
        expect(restoredActive, isNotNull);
        addTearDown(restoredActive!.dispose);

        expect(restoredActive.routineId, 'demo-full');
        expect(restoredActive.routineName, 'Rutina de Cuerpo Completo');
        expect(restoredActive.startedAt, startedAt);
        expect(restoredActive.elapsed, const Duration(minutes: 13));
        expect(restoredActive.exerciseIndex, 1);
        expect(restoredActive.showLoad, isTrue);
        expect(restoredActive.hasRest, isTrue);
        expect(restoredActive.restUntil, DateTime(2027, 4, 1, 10, 14, 15));
        expect(restoredActive.restBaseDuration, const Duration(seconds: 90));
        expect(restoredActive.remainingRest, const Duration(seconds: 75));

        // Verifica series exactas del ejercicio 0 (incluyendo serie añadida e invalidez).
        expect(restoredActive.progress, hasLength(2));
        final ex0 = restoredActive.progress[0];
        expect(ex0.exercise.id, benchPress.id);
        expect(ex0.exercise.previousWeight, 57.5);
        expect(ex0.exercise.imageAsset, 'assets/figma/workout_exercise.png');
        expect(ex0.sets, hasLength(3));
        expect(ex0.sets[0].weight, 62.5);
        expect(ex0.sets[0].reps, 9);
        expect(ex0.sets[0].completed, isTrue);
        expect(ex0.sets[0].weightValid, isTrue);
        expect(ex0.sets[0].repsValid, isTrue);
        expect(ex0.sets[1].completed, isFalse);
        expect(ex0.sets[2].weight, 65.5);
        expect(ex0.sets[2].weightValid, isTrue);
        expect(ex0.sets[2].repsValid, isFalse);

        // Verifica series exactas del ejercicio 1 y que addSet sigue funcionando tras restaurar.
        final ex1 = restoredActive.progress[1];
        expect(ex1.sets, hasLength(2));
        expect(ex1.sets[0].weight, 50.0);
        expect(ex1.sets[0].completed, isTrue);
        restoredActive.addSet();
        expect(restoredActive.progress[1].sets, hasLength(3));

        // Recuperación cuando el descanso ya expiró (10:15:00 > 10:14:15).
        final expiredNow = DateTime(2027, 4, 1, 10, 15, 0);
        final restoredExpired = draft.restoreController(now: () => expiredNow);
        expect(restoredExpired, isNotNull);
        addTearDown(restoredExpired!.dispose);

        expect(restoredExpired.restUntil, isNull);
        expect(restoredExpired.restBaseDuration, isNull);
        expect(restoredExpired.hasRest, isFalse);
        expect(restoredExpired.remainingRest, Duration.zero);
        expect(restoredExpired.startedAt, startedAt);
        expect(restoredExpired.exerciseIndex, 1);
      },
    );

    test(
      'saveDraft ignora sesiones finalizadas; clearDraft y resetAllData eliminan el borrador y el historial',
      () async {
        final startedAt = DateTime(2027, 4, 2, 8, 0);
        final container = createContainer();
        addTearDown(container.dispose);

        final draftStore = container.read(activeWorkoutDraftStoreProvider);

        final finishedController = WorkoutSessionController(
          routineId: 'demo-back',
          routineName: 'Espalda',
          exercises: const [pulldown],
          now: () => startedAt,
        );
        addTearDown(finishedController.dispose);
        finishedController.toggleSet(0);
        finishedController.finish();

        // No debe guardar un entrenamiento ya finalizado.
        await draftStore.saveDraft(finishedController);
        expect(await draftStore.loadDraft(), isNull);

        // Guarda una sesión activa y comprueba clearDraft().
        final activeController = WorkoutSessionController(
          routineId: 'demo-full',
          routineName: 'Full Body',
          exercises: const [benchPress],
          now: () => startedAt,
        );
        addTearDown(activeController.dispose);
        await draftStore.saveDraft(activeController);
        expect(await draftStore.loadDraft(), isNotNull);

        await draftStore.clearDraft();
        expect(await draftStore.loadDraft(), isNull);

        // Guarda borrador + carga dataset demo y verifica resetAllDataInContainer.
        await loadDemoDatasetInContainer(container);
        await draftStore.saveDraft(activeController);
        expect(container.read(workoutHistoryProvider), hasLength(11));
        expect(await draftStore.loadDraft(), isNotNull);

        await resetAllDataInContainer(container);

        expect(container.read(workoutHistoryProvider), isEmpty);
        expect(await draftStore.loadDraft(), isNull);
        expect(await db.select(db.workoutSessionsTable).get(), isEmpty);
        expect(await db.select(db.workoutSessionExercisesTable).get(), isEmpty);
        expect(await db.select(db.activeWorkoutDraftsTable).get(), isEmpty);
      },
    );

    testWidgets(
      'stateRevision incrementa solo en mutaciones reales y nunca en ticks del timer',
      (tester) async {
        var clock = DateTime(2027, 4, 5, 9, 0, 0);
        final controller = WorkoutSessionController(
          routineId: 'rev-test',
          routineName: 'Test Revisión',
          exercises: const [benchPress, pulldown],
          now: () => clock,
        );

        var notifications = 0;
        controller.addListener(() => notifications++);

        expect(controller.stateRevision, 0);

        // Avanzar 5 segundos dispara ticks del _ticker pero NO cambia stateRevision.
        clock = clock.add(const Duration(seconds: 5));
        await tester.pump(const Duration(seconds: 5));
        expect(notifications, 5);
        expect(controller.stateRevision, 0);

        // Mutaciones reales sí incrementan stateRevision de a 1.
        controller.setMode(true);
        expect(controller.stateRevision, 1);

        controller.selectExercise(1);
        expect(controller.stateRevision, 2);

        // Índice fuera de rango no muta ni incrementa.
        controller.selectExercise(99);
        expect(controller.stateRevision, 2);

        controller.editSet(0, weight: 50, reps: 12);
        expect(controller.stateRevision, 3);

        controller.editWeightInput(0, '52.5');
        expect(controller.stateRevision, 4);

        controller.editRepsInput(0, '11');
        expect(controller.stateRevision, 5);

        controller.adjustWeight(2.5);
        expect(controller.stateRevision, 6);

        controller.addSet();
        expect(controller.stateRevision, 7);

        expect(controller.toggleSet(0, autoStartRest: false), isTrue);
        expect(controller.stateRevision, 8);

        controller.startRest();
        expect(controller.stateRevision, 9);

        controller.adjustRest(15);
        expect(controller.stateRevision, 10);

        // Ticks durante descanso (incluida su expiración natural) no incrementan stateRevision.
        final revBeforeTicks = controller.stateRevision;
        clock = clock.add(const Duration(seconds: 120));
        await tester.pump(const Duration(seconds: 120));
        expect(controller.stateRevision, revBeforeTicks);
        expect(controller.restUntil, isNull);

        // adjustRest sin descanso activo no incrementa.
        controller.adjustRest(15);
        expect(controller.stateRevision, revBeforeTicks);

        controller.skipRest();
        expect(controller.stateRevision, revBeforeTicks + 1);

        controller.finish();
        expect(controller.stateRevision, revBeforeTicks + 2);

        controller.dispose();
      },
    );

    test(
      'restoreController devuelve null de forma segura ante payload JSON corrupto y soporta store sin DB',
      () async {
        final corruptDraft = ActiveWorkoutDraft(
          routineName: 'Rota',
          startedAt: DateTime(2027, 4, 6, 10, 0),
          exerciseIndex: 0,
          showLoad: false,
          payloadJson: '{not-valid-json',
          updatedAt: DateTime(2027, 4, 6, 10, 1),
        );
        expect(corruptDraft.restoreController(), isNull);

        final emptyExercisesDraft = ActiveWorkoutDraft(
          routineName: 'Vacía',
          startedAt: DateTime(2027, 4, 6, 10, 0),
          exerciseIndex: 0,
          showLoad: false,
          payloadJson: '{"exercises": []}',
          updatedAt: DateTime(2027, 4, 6, 10, 1),
        );
        expect(emptyExercisesDraft.restoreController(), isNull);

        final inMemoryStore = ActiveWorkoutDraftStore(null);
        expect(await inMemoryStore.loadDraft(), isNull);
        await inMemoryStore.clearDraft();
        await inMemoryStore.flush();
      },
    );
  });
}
