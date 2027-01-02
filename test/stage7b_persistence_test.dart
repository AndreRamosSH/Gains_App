import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gains/core/database/app_bootstrap.dart';
import 'package:gains/core/database/database_provider.dart';
import 'package:gains/core/database/gains_database.dart';
import 'package:gains/features/history/data/history_store.dart';
import 'package:gains/features/onboarding/presentation/onboarding_flow.dart';
import 'package:gains/features/profile/data/profile_store.dart';
import 'package:gains/features/profile/domain/user_profile.dart';
import 'package:gains/features/routines/data/routines_store.dart';
import 'package:gains/features/routines/domain/routine_models.dart';
import 'package:gains/features/workout/data/workout_coachmark_provider.dart';

void main() {
  group('Etapa 7B — Persistencia Drift y arranque limpio', () {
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

    test(
      'gainsDatabaseProvider usa GainsDatabase.inMemory() automáticamente en flutter test',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        await container.read(appHydrationProvider.future);

        expect(container.read(profileProvider), isNull);
        expect(container.read(routinesProvider), isEmpty);
        expect(container.read(bodyWeightLogProvider), isEmpty);
        expect(container.read(workoutHistoryProvider), isEmpty);
      },
    );

    test(
      'arranque limpio mantiene perfil null y 0 rutinas, pesajes e historial tras hidratar',
      () async {
        final container = createContainer();
        addTearDown(container.dispose);

        await container.read(appHydrationProvider.future);

        expect(container.read(profileProvider), isNull);
        expect(container.read(routinesProvider), isEmpty);
        expect(container.read(bodyWeightLogProvider), isEmpty);
        expect(container.read(workoutHistoryProvider), isEmpty);
        expect(container.read(workoutCoachmarkSeenProvider), isFalse);

        final settings = container.read(userSettingsProvider);
        expect(settings.weightUnit, WeightUnit.kg);
        expect(settings.restTimerSeconds, 90);
        expect(settings.autoStartRest, isTrue);
        expect(settings.hapticFeedback, isTrue);
        expect(settings.themeMode, ThemeMode.light);
        expect(settings.coachmarkSeen, isFalse);
        expect(settings.homeCoachmarkSeen, isFalse);
        expect(settings.progressCoachmarkSeen, isFalse);
        expect(settings.hasPendingTour, isTrue);
        expect(settings.previewEmptyData, isFalse);

        // Idempotencia de appHydrationProvider al re-ejecutarse.
        container.invalidate(appHydrationProvider);
        await container.read(appHydrationProvider.future);
        expect(container.read(profileProvider), isNull);
        expect(container.read(routinesProvider), isEmpty);
      },
    );

    test(
      'persiste UserProfile (incluido membershipExpiry) y clearProfile tras recrear ProviderContainer',
      () async {
        final container1 = createContainer();
        const onboarding = OnboardingProfile(
          name: 'Sofía',
          avatar: 'Femenino',
          age: 27,
          heightCm: 164,
          weightKg: 60.5,
          targetWeightKg: 57.0,
          trainingDays: 5,
        );

        await container1
            .read(profileProvider.notifier)
            .setFromOnboarding(onboarding);
        expect(container1.read(profileProvider)?.membershipExpiry, '');
        await container1
            .read(profileProvider.notifier)
            .updateProfile(
              name: 'Sofía R.',
              weightKg: 59.8,
              membershipExpiry: '15 DIC',
            );
        container1.dispose();

        final container2 = createContainer();
        expect(container2.read(profileProvider), isNull);
        await container2.read(appHydrationProvider.future);

        final hydrated = container2.read(profileProvider);
        expect(hydrated, isNotNull);
        expect(hydrated!.name, 'Sofía R.');
        expect(hydrated.avatar, 'Femenino');
        expect(hydrated.age, 27);
        expect(hydrated.heightCm, 164);
        expect(hydrated.weightKg, 59.8);
        expect(hydrated.targetWeightKg, 57.0);
        expect(hydrated.trainingDays, 5);
        expect(hydrated.membershipExpiry, '15 DIC');

        await container2.read(profileProvider.notifier).clearProfile();
        container2.dispose();

        final container3 = createContainer();
        addTearDown(container3.dispose);
        await container3.read(appHydrationProvider.future);
        expect(container3.read(profileProvider), isNull);
      },
    );

    test(
      'persiste UserSettings (themeMode y coachmarkSeen), sincroniza workoutCoachmarkSeenProvider y mantiene previewEmptyData solo en memoria',
      () async {
        final container1 = createContainer();
        final settingsNotifier = container1.read(userSettingsProvider.notifier);

        await settingsNotifier.setWeightUnit(WeightUnit.lb);
        await settingsNotifier.setRestTimerSeconds(120);
        await settingsNotifier.setAutoStartRest(false);
        await settingsNotifier.setHapticFeedback(false);
        await settingsNotifier.setThemeMode(ThemeMode.dark);
        await settingsNotifier.setHomeCoachmarkSeen(true);
        await settingsNotifier.setProgressCoachmarkSeen(true);
        settingsNotifier.setPreviewEmptyData(true);

        // Marca el coachmark usando la API histórica de workout_screen.dart.
        expect(container1.read(workoutCoachmarkSeenProvider), isFalse);
        container1.read(workoutCoachmarkSeenProvider.notifier).state = true;
        expect(container1.read(workoutCoachmarkSeenProvider), isTrue);
        expect(container1.read(userSettingsProvider).coachmarkSeen, isTrue);
        expect(container1.read(userSettingsProvider).hasPendingTour, isFalse);
        await settingsNotifier.flush();
        container1.dispose();

        final container2 = createContainer();
        await container2.read(appHydrationProvider.future);

        final hydrated = container2.read(userSettingsProvider);
        expect(hydrated.weightUnit, WeightUnit.lb);
        expect(hydrated.restTimerSeconds, 120);
        expect(hydrated.autoStartRest, isFalse);
        expect(hydrated.hapticFeedback, isFalse);
        expect(hydrated.themeMode, ThemeMode.dark);
        expect(hydrated.coachmarkSeen, isTrue);
        expect(hydrated.homeCoachmarkSeen, isTrue);
        expect(hydrated.progressCoachmarkSeen, isTrue);
        expect(hydrated.hasPendingTour, isFalse);
        expect(hydrated.previewEmptyData, isFalse);
        expect(container2.read(workoutCoachmarkSeenProvider), isTrue);

        // resetTour() reinicia los 3 pasos y sincroniza workoutCoachmarkSeenProvider.
        await container2.read(userSettingsProvider.notifier).resetTour();
        expect(container2.read(workoutCoachmarkSeenProvider), isFalse);
        expect(container2.read(userSettingsProvider).hasPendingTour, isTrue);
        container2.dispose();

        final container2b = createContainer();
        await container2b.read(appHydrationProvider.future);
        final afterResetTour = container2b.read(userSettingsProvider);
        expect(afterResetTour.homeCoachmarkSeen, isFalse);
        expect(afterResetTour.coachmarkSeen, isFalse);
        expect(afterResetTour.progressCoachmarkSeen, isFalse);
        expect(afterResetTour.themeMode, ThemeMode.dark);
        expect(container2b.read(workoutCoachmarkSeenProvider), isFalse);

        // markAllCoachmarksSeen() marca los 3 pasos y persiste.
        await container2b
            .read(userSettingsProvider.notifier)
            .markAllCoachmarksSeen();
        expect(container2b.read(workoutCoachmarkSeenProvider), isTrue);
        expect(container2b.read(userSettingsProvider).hasPendingTour, isFalse);

        // Verifica también ThemeMode.system.
        await container2b
            .read(userSettingsProvider.notifier)
            .setThemeMode(ThemeMode.system);
        container2b.dispose();

        final container3 = createContainer();
        await container3.read(appHydrationProvider.future);
        expect(
          container3.read(userSettingsProvider).themeMode,
          ThemeMode.system,
        );
        expect(container3.read(userSettingsProvider).homeCoachmarkSeen, isTrue);
        expect(
          container3.read(userSettingsProvider).progressCoachmarkSeen,
          isTrue,
        );
        expect(container3.read(workoutCoachmarkSeenProvider), isTrue);

        // reset() limpia preferencias y desmarca coachmark en ambos providers.
        await container3.read(userSettingsProvider.notifier).reset();
        expect(container3.read(workoutCoachmarkSeenProvider), isFalse);
        container3.dispose();

        final container4 = createContainer();
        addTearDown(container4.dispose);
        await container4.read(appHydrationProvider.future);
        expect(
          container4.read(userSettingsProvider),
          const UserSettings(),
        );
        expect(container4.read(workoutCoachmarkSeenProvider), isFalse);
      },
    );

    test(
      'persiste pesajes de BodyWeightLogStore (alta, actualización mismo día y borrado)',
      () async {
        final day1 = DateTime(2027, 2, 10, 7, 30);
        final day2 = DateTime(2027, 2, 14, 8, 15);
        final day3 = DateTime(2027, 2, 16, 7, 45);

        final container1 = createContainer();
        final store1 = container1.read(bodyWeightLogProvider.notifier);

        await store1.addEntry(weightKg: 79.44, date: day1, note: 'Inicio');
        await store1.addEntry(weightKg: 78.6, date: day2);
        await store1.addEntry(weightKg: 78.1, date: day3, note: 'A eliminar');
        // Mismo día reemplaza el registro existente en memoria y BD.
        await store1.addEntry(
          weightKg: 78.3,
          date: DateTime(2027, 2, 14, 9, 0),
          note: 'En ayunas',
        );
        final day3Id = container1
            .read(bodyWeightLogProvider)
            .firstWhere((e) => e.date == day3)
            .id;
        await store1.removeEntry(day3Id);
        container1.dispose();

        final container2 = createContainer();
        await container2.read(appHydrationProvider.future);

        final hydrated = container2.read(bodyWeightLogProvider);
        expect(hydrated, hasLength(2));
        expect(hydrated[0].weightKg, 78.3);
        expect(hydrated[0].note, 'En ayunas');
        expect(hydrated[0].date, DateTime(2027, 2, 14, 9, 0));
        expect(hydrated[1].weightKg, 79.4);
        expect(hydrated[1].note, 'Inicio');
        expect(hydrated[1].date, day1);

        await container2.read(bodyWeightLogProvider.notifier).clear();
        container2.dispose();

        final container3 = createContainer();
        addTearDown(container3.dispose);
        await container3.read(appHydrationProvider.future);
        expect(container3.read(bodyWeightLogProvider), isEmpty);
      },
    );

    test(
      'persiste RoutinesStore con ejercicios, atributos y orden exacto tras recrear ProviderContainer',
      () async {
        const press = Exercise(
          id: 'pectorals/barbell-bench-press',
          name: 'Press de banca con barra',
          muscle: 'pectorals',
          bodyPart: 'chest',
          equipment: 'barbell',
        );
        const lateral = Exercise(
          id: 'delts/dumbbell-lateral-raise',
          name: 'Elevaciones laterales',
          muscle: 'delts',
          bodyPart: 'shoulders',
          equipment: 'dumbbell',
        );
        const row = Exercise(
          id: 'upper-back/barbell-bent-over-row',
          name: 'Remo con barra',
          muscle: 'upper-back',
          bodyPart: 'back',
          equipment: 'barbell',
        );

        const routineA = Routine(
          id: 'custom-empuje',
          name: 'Empuje A',
          focus: ['Pecho', 'Hombros'],
          exercises: [
            RoutineExercise(
              exercise: press,
              sets: 4,
              reps: 8,
              weight: 62.5,
              restSeconds: 120,
              loadType: 'Barra',
            ),
            RoutineExercise(
              exercise: lateral,
              sets: 3,
              reps: 15,
              weight: 10.0,
              restSeconds: 60,
              loadType: 'Mancuernas',
            ),
          ],
        );
        const routineB = Routine(
          id: 'custom-tiron',
          name: 'Tirón B',
          focus: ['Espalda'],
          exercises: [
            RoutineExercise(
              exercise: row,
              sets: 5,
              reps: 6,
              weight: 70.0,
              restSeconds: 150,
              loadType: 'Barra',
            ),
          ],
        );

        final container1 = createContainer();
        final store1 = container1.read(routinesProvider.notifier);

        await store1.save(routineA);
        await store1.save(routineB);
        // Al guardar B después de A, B queda al inicio: [B, A].
        // Editamos A reordenando sus ejercicios y cambiando el nombre.
        final editedA = routineA.copyWith(
          name: 'Empuje A (Editado)',
          focus: const ['Pecho', 'Hombros', 'Tríceps'],
          exercises: [
            routineA.exercises[1].copyWith(reps: 16, weight: 12.0),
            routineA.exercises[0].copyWith(sets: 5, weight: 65.0),
          ],
        );
        await store1.save(editedA);
        container1.dispose();

        final container2 = createContainer();
        await container2.read(appHydrationProvider.future);

        final hydrated = container2.read(routinesProvider);
        expect(hydrated, hasLength(2));
        expect(hydrated[0].id, 'custom-tiron');
        expect(hydrated[0].name, 'Tirón B');
        expect(hydrated[0].focus, ['Espalda']);
        expect(hydrated[0].exercises, hasLength(1));
        expect(hydrated[0].exercises.first.sets, 5);
        expect(hydrated[0].exercises.first.weight, 70.0);

        expect(hydrated[1].id, 'custom-empuje');
        expect(hydrated[1].name, 'Empuje A (Editado)');
        expect(hydrated[1].focus, ['Pecho', 'Hombros', 'Tríceps']);
        expect(hydrated[1].exercises, hasLength(2));
        // Verifica que el orden de los ejercicios persistió tras reordenar.
        expect(
          hydrated[1].exercises[0].exercise.id,
          'delts/dumbbell-lateral-raise',
        );
        expect(hydrated[1].exercises[0].reps, 16);
        expect(hydrated[1].exercises[0].weight, 12.0);
        expect(hydrated[1].exercises[0].loadType, 'Mancuernas');
        expect(
          hydrated[1].exercises[1].exercise.id,
          'pectorals/barbell-bench-press',
        );
        expect(hydrated[1].exercises[1].sets, 5);
        expect(hydrated[1].exercises[1].weight, 65.0);
        expect(hydrated[1].exercises[1].restSeconds, 120);

        // Borrar routineB elimina en cascada sus ejercicios y conserva routineA.
        await container2.read(routinesProvider.notifier).remove('custom-tiron');
        final remainingExerciseRows = await db
            .select(db.routineExercisesTable)
            .get();
        expect(remainingExerciseRows, hasLength(2));
        expect(
          remainingExerciseRows.every((r) => r.routineId == 'custom-empuje'),
          isTrue,
        );
        container2.dispose();

        final container3 = createContainer();
        addTearDown(container3.dispose);
        await container3.read(appHydrationProvider.future);
        expect(container3.read(routinesProvider), hasLength(1));
        expect(container3.read(routinesProvider).single.id, 'custom-empuje');
      },
    );

    test(
      'loadDemoDatasetInContainer y resetAllDataInContainer gestionan datos demo y limpieza total',
      () async {
        final container1 = createContainer();
        container1
            .read(userSettingsProvider.notifier)
            .setPreviewEmptyData(true);

        await loadDemoDatasetInContainer(container1);

        expect(container1.read(profileProvider), UserProfile.demo);
        expect(container1.read(routinesProvider), hasLength(4));
        expect(container1.read(bodyWeightLogProvider), hasLength(8));
        expect(container1.read(workoutHistoryProvider), hasLength(11));
        expect(container1.read(userSettingsProvider).previewEmptyData, isFalse);

        // Llamarlo de nuevo es idempotente (sin duplicados).
        await loadDemoDatasetInContainer(container1);
        expect(container1.read(routinesProvider), hasLength(4));
        expect(container1.read(bodyWeightLogProvider), hasLength(8));
        container1.dispose();

        // Verifica persistencia real tras recrear el contenedor.
        final container2 = createContainer();
        await container2.read(appHydrationProvider.future);
        expect(container2.read(profileProvider), UserProfile.demo);
        expect(container2.read(routinesProvider), hasLength(4));
        expect(container2.read(bodyWeightLogProvider), hasLength(8));

        // Si ya existe un perfil personalizado, loadDemoDataset lo preserva.
        final customProfile = UserProfile.demo.copyWith(
          name: 'Camila',
          membershipExpiry: '30 NOV',
        );
        await container2
            .read(profileProvider.notifier)
            .setProfile(customProfile);
        await loadDemoDatasetInContainer(container2);
        expect(container2.read(profileProvider), customProfile);

        // resetAllData con keepProfile: true conserva perfil y limpia el resto.
        await resetAllDataInContainer(container2, keepProfile: true);
        expect(container2.read(profileProvider), customProfile);
        expect(container2.read(routinesProvider), isEmpty);
        expect(container2.read(bodyWeightLogProvider), isEmpty);
        expect(container2.read(workoutHistoryProvider), isEmpty);
        container2.dispose();

        final container3 = createContainer();
        await container3.read(appHydrationProvider.future);
        expect(container3.read(profileProvider), customProfile);
        expect(container3.read(routinesProvider), isEmpty);
        expect(container3.read(bodyWeightLogProvider), isEmpty);

        // resetAllData completo (keepProfile: false) borra todo incluyendo perfil.
        await loadDemoDatasetInContainer(container3);
        await container3
            .read(userSettingsProvider.notifier)
            .setThemeMode(ThemeMode.dark);
        await resetAllDataInContainer(container3);

        expect(container3.read(profileProvider), isNull);
        expect(container3.read(routinesProvider), isEmpty);
        expect(container3.read(bodyWeightLogProvider), isEmpty);
        expect(container3.read(workoutHistoryProvider), isEmpty);
        expect(container3.read(userSettingsProvider), const UserSettings());
        expect(await db.select(db.userProfiles).get(), isEmpty);
        expect(await db.select(db.userSettingsTable).get(), isEmpty);
        expect(await db.select(db.routinesTable).get(), isEmpty);
        expect(await db.select(db.routineExercisesTable).get(), isEmpty);
        expect(await db.select(db.bodyWeightEntriesTable).get(), isEmpty);
        container3.dispose();

        final container4 = createContainer();
        addTearDown(container4.dispose);
        await container4.read(appHydrationProvider.future);
        expect(container4.read(profileProvider), isNull);
        expect(container4.read(routinesProvider), isEmpty);
        expect(container4.read(bodyWeightLogProvider), isEmpty);
        expect(container4.read(userSettingsProvider), const UserSettings());
      },
    );
  });
}
