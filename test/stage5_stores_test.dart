import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gains/design_system/gains_coachmark.dart';
import 'package:gains/design_system/gains_dialogs.dart';
import 'package:gains/design_system/gains_theme.dart';
import 'package:gains/features/history/data/history_store.dart';
import 'package:gains/features/onboarding/presentation/onboarding_flow.dart';
import 'package:gains/features/profile/data/profile_store.dart';
import 'package:gains/features/profile/domain/user_profile.dart';
import 'package:gains/features/workout/domain/workout_session.dart';
import 'package:hugeicons/hugeicons.dart';

void main() {
  group('Conversión y formateo de unidades', () {
    test('convierte kg ↔ lb de forma reversible', () {
      expect(kgToLb(100), closeTo(220.46226, 0.0001));
      expect(lbToKg(kgToLb(78.5)), closeTo(78.5, 0.0001));
      expect(convertWeight(80, WeightUnit.kg), 80);
      expect(convertWeight(80, WeightUnit.lb), closeTo(176.3698, 0.001));
      expect(weightToKg(176.3698, WeightUnit.lb), closeTo(80, 0.001));
    });

    test('formatea pesos, volúmenes y descansos de forma corta', () {
      expect(formatWeight(78.0, WeightUnit.kg), '78 kg');
      expect(formatWeight(78.5, WeightUnit.kg), '78.5 kg');
      expect(formatWeight(78.0, WeightUnit.kg, trimTrailingZero: false), '78.0 kg');
      expect(formatWeight(100.0, WeightUnit.lb), '220.5 lb');
      expect(formatVolume(450, WeightUnit.kg), '450 kg');
      expect(formatVolume(12450, WeightUnit.kg), '12,450 kg');
      expect(formatVolumeCompact(950, WeightUnit.kg), '950 kg');
      expect(formatVolumeCompact(4300, WeightUnit.kg), '4.3k kg');
      expect(formatVolumeCompact(2000, WeightUnit.kg), '2k kg');
      expect(formatRestClock(90), '1:30');
      expect(formatRestClock(45), '0:45');
      expect(formatRestLabel(90), '90 s');
      expect(formatRestLabel(120), '2 min');
    });
  });

  group('UserProfile y ProfileStore', () {
    test('inicia en null y permite cargar/actualizar desde OnboardingProfile', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(profileProvider), isNull);

      // No crea perfil accidentalmente si aún es null.
      container.read(profileProvider.notifier).updateProfile(name: 'Carlos');
      expect(container.read(profileProvider), isNull);

      const onboarding = OnboardingProfile(
        name: 'Ana',
        avatar: 'Femenino',
        age: 26,
        heightCm: 165,
        weightKg: 62.0,
        targetWeightKg: 58.0,
        trainingDays: 5,
      );
      container.read(profileProvider.notifier).setFromOnboarding(onboarding);
      final saved = container.read(profileProvider);
      expect(saved, isNotNull);
      expect(saved!.name, 'Ana');
      expect(saved.membershipExpiry, '');
      expect(saved.isFemaleAvatar, isTrue);
      expect(saved.portraitAsset, 'assets/figma/cat_female_portrait.png');
      expect(saved.toOnboarding().name, 'Ana');

      expect(UserProfile.demo.membershipExpiry, '28 OCT');
      expect(UserProfile.empty.name, '');
      expect(UserProfile.empty.membershipExpiry, '');

      container.read(profileProvider.notifier).updateProfile(
        name: '   ',
        weightKg: 61.5,
        trainingDays: 4,
        membershipExpiry: '15 NOV',
      );
      final updated = container.read(profileProvider)!;
      expect(updated.name, 'Ana');
      expect(updated.weightKg, 61.5);
      expect(updated.trainingDays, 4);
      expect(updated.membershipExpiry, '15 NOV');

      container.read(profileProvider.notifier).clearProfile();
      expect(container.read(profileProvider), isNull);
    });
  });

  group('UserSettingsStore', () {
    test('mantiene valores por defecto y actualiza preferencias', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final initial = container.read(userSettingsProvider);
      expect(initial.weightUnit, WeightUnit.kg);
      expect(initial.restTimerSeconds, 90);
      expect(initial.autoStartRest, isTrue);
      expect(initial.hapticFeedback, isTrue);
      expect(initial.previewEmptyData, isFalse);
      expect(initial.themeMode, ThemeMode.light);
      expect(initial.coachmarkSeen, isFalse);
      expect(initial.homeCoachmarkSeen, isFalse);
      expect(initial.progressCoachmarkSeen, isFalse);
      expect(initial.hasPendingTour, isTrue);

      final notifier = container.read(userSettingsProvider.notifier);
      notifier.toggleWeightUnit();
      notifier.setRestTimerSeconds(999);
      notifier.setAutoStartRest(false);
      notifier.setHapticFeedback(false);
      notifier.setPreviewEmptyData(true);
      notifier.setThemeMode(ThemeMode.dark);
      notifier.setCoachmarkSeen(true);
      notifier.setHomeCoachmarkSeen(true);
      notifier.setProgressCoachmarkSeen(true);

      final changed = container.read(userSettingsProvider);
      expect(changed.weightUnit, WeightUnit.lb);
      expect(changed.restTimerSeconds, 600);
      expect(changed.autoStartRest, isFalse);
      expect(changed.hapticFeedback, isFalse);
      expect(changed.previewEmptyData, isTrue);
      expect(changed.themeMode, ThemeMode.dark);
      expect(changed.coachmarkSeen, isTrue);
      expect(changed.homeCoachmarkSeen, isTrue);
      expect(changed.progressCoachmarkSeen, isTrue);
      expect(changed.hasPendingTour, isFalse);

      notifier.resetTour();
      final afterResetTour = container.read(userSettingsProvider);
      expect(afterResetTour.homeCoachmarkSeen, isFalse);
      expect(afterResetTour.coachmarkSeen, isFalse);
      expect(afterResetTour.progressCoachmarkSeen, isFalse);
      expect(afterResetTour.hasPendingTour, isTrue);
      // resetTour conserva el resto de preferencias.
      expect(afterResetTour.themeMode, ThemeMode.dark);
      expect(afterResetTour.weightUnit, WeightUnit.lb);

      notifier.markAllCoachmarksSeen();
      final allSeen = container.read(userSettingsProvider);
      expect(allSeen.homeCoachmarkSeen, isTrue);
      expect(allSeen.coachmarkSeen, isTrue);
      expect(allSeen.progressCoachmarkSeen, isTrue);
      expect(allSeen.hasPendingTour, isFalse);

      notifier.reset();
      expect(container.read(userSettingsProvider), const UserSettings());
    });
  });

  group('WorkoutHistoryStore y estadísticas derivadas', () {
    final fixedNow = DateTime(2027, 1, 16, 18, 0); // sábado

    test(
      'inicia vacío por defecto y loadDemoData carga sesiones demo coherentes en español con al menos 3 PRs',
      () {
        final store = WorkoutHistoryStore(now: () => fixedNow);
        expect(store.state, isEmpty);

        store.loadDemoData();
        final sessions = store.state;
        expect(sessions, hasLength(11));
        final names = sessions.map((s) => s.routineName).toSet();
        expect(names, contains('Rutina de Cuerpo Completo'));
        expect(names, contains('Rutina de Cuádriceps'));
        expect(names, contains('Rutina de Espalda y Bíceps'));

        final records = computePersonalRecords(sessions);
        expect(records.length, greaterThanOrEqualTo(3));
        final squat = records.firstWhere(
          (r) => r.exerciseName == 'Sentadilla con barra',
        );
        expect(squat.weightKg, 60.0);
        expect(squat.previousWeightKg, 55.0);
        expect(squat.improvementKg, 5.0);
      },
    );

    test(
      'addSession, removeSession, clearHistory, loadDemoData y resetDemoData funcionan',
      () {
        final store = WorkoutHistoryStore(now: () => fixedNow);
        expect(store.state, isEmpty);

        store.loadDemoData();
        final initialCount = store.state.length;
        expect(initialCount, 11);

        const newSession = WorkoutSummary(
          routineName: 'Rutina Extra',
          duration: Duration(minutes: 35),
          completedSets: 8,
          volume: 2400,
          exercises: [
            WorkoutSummaryExercise(
              id: 'pectorals/barbell-bench-press',
              name: 'Press de banca con barra',
              completedSets: 4,
              volume: 1600,
            ),
          ],
          personalRecord: 50.0,
          personalRecordExerciseName: 'Press de banca con barra',
        );
        store.addSession(newSession);
        expect(store.state.length, initialCount + 1);
        expect(store.state.first.routineName, 'Rutina Extra');
        expect(store.state.first.completedAt, fixedNow);

        store.removeSession(store.state.first);
        expect(store.state.length, initialCount);

        store.clearHistory();
        expect(store.state, isEmpty);

        store.resetDemoData();
        expect(store.state.length, initialCount);
      },
    );

    test('calcula asistencia, racha y volumen por semana con fecha fija', () {
      final sessions = buildDemoWorkoutHistory(now: fixedNow);
      final stats = computeWorkoutStats(
        sessions,
        weeklyGoal: 4,
        now: fixedNow,
        weeksCount: 4,
      );
      expect(stats.totalSessions, sessions.length);
      expect(stats.weeklyAttendance, 3);
      expect(stats.monthlyAttendance, greaterThanOrEqualTo(3));
      expect(stats.currentStreakWeeks, greaterThanOrEqualTo(3));
      expect(stats.bestStreakWeeks, greaterThanOrEqualTo(stats.currentStreakWeeks));
      expect(stats.totalVolumeKg, greaterThan(0));
      expect(stats.weeklyVolumeKg, greaterThan(0));
      expect(stats.weeklyVolume, hasLength(4));
      expect(stats.trainedDays.length, sessions.length);
      expect(stats.personalRecordsCount, greaterThanOrEqualTo(3));
    });

    test(
      'previewEmptyData oculta historial, pesajes y estadísticas sin borrarlos',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        expect(container.read(visibleWorkoutHistoryProvider), isEmpty);
        expect(container.read(visibleBodyWeightLogProvider), isEmpty);

        container.read(workoutHistoryProvider.notifier).loadDemoData();
        await container.read(bodyWeightLogProvider.notifier).loadDemoData();

        expect(container.read(visibleWorkoutHistoryProvider), isNotEmpty);
        expect(container.read(visibleBodyWeightLogProvider), isNotEmpty);
        expect(container.read(personalRecordsProvider), isNotEmpty);
        expect(
          container.read(workoutStatsProvider).totalSessions,
          greaterThan(0),
        );

        container.read(userSettingsProvider.notifier).setPreviewEmptyData(true);

        expect(container.read(visibleWorkoutHistoryProvider), isEmpty);
        expect(container.read(visibleBodyWeightLogProvider), isEmpty);
        expect(container.read(personalRecordsProvider), isEmpty);
        final emptyStats = container.read(workoutStatsProvider);
        expect(emptyStats.totalSessions, 0);
        expect(emptyStats.weeklyAttendance, 0);
        expect(emptyStats.totalVolumeKg, 0);
        expect(emptyStats.weeklyVolume, isEmpty);
        // Los datos reales siguen intactos en los stores base.
        expect(container.read(workoutHistoryProvider), isNotEmpty);
        expect(container.read(bodyWeightLogProvider), isNotEmpty);

        container
            .read(userSettingsProvider.notifier)
            .setPreviewEmptyData(false);
        expect(container.read(visibleWorkoutHistoryProvider), isNotEmpty);
        expect(container.read(visibleBodyWeightLogProvider), isNotEmpty);
      },
    );
  });

  group('BodyWeightLogStore', () {
    test(
      'inicia vacío y permite cargar demo, agregar, reemplazar el mismo día, eliminar y restablecer',
      () async {
        final fixedNow = DateTime(2027, 1, 14, 8, 0);
        final store = BodyWeightLogStore(now: () => fixedNow);
        expect(store.state, isEmpty);

        await store.loadDemoData();
        final initialCount = store.state.length;
        expect(initialCount, 8);
        expect(store.state.first.weightKg, 78.0);

        // Mismo día actualiza el registro existente.
        await store.addEntry(
          weightKg: 77.6,
          date: fixedNow,
          note: 'Actualizado',
        );
        expect(store.state.length, initialCount);
        expect(store.state.first.weightKg, 77.6);
        expect(store.state.first.note, 'Actualizado');

        // Otro día inserta uno nuevo.
        final yesterday = fixedNow.subtract(const Duration(days: 1));
        await store.addEntry(weightKg: 77.9, date: yesterday);
        expect(store.state.length, initialCount + 1);

        final addedId = store.state
            .firstWhere((e) => e.date == yesterday)
            .id;
        await store.removeEntry(addedId);
        expect(store.state.length, initialCount);

        await store.clear();
        expect(store.state, isEmpty);

        await store.resetDemoData();
        expect(store.state.length, initialCount);
        expect(store.state.first.weightKg, 78.0);
      },
    );
  });

  group('WorkoutSummary compatible hacia atrás', () {
    test('WorkoutSessionController puebla completedAt, routineId y totalSets', () {
      final now = DateTime(2027, 1, 10, 12, 0);
      const ex = WorkoutExercise(
        id: 'quads/lever-leg-extension',
        name: 'Extensión de cuádriceps',
        muscle: 'Cuádriceps',
        equipment: 'Máquina',
        sets: 3,
        reps: 12,
        weight: 30,
      );
      final controller = WorkoutSessionController(
        routineId: 'demo-legs',
        routineName: 'Rutina de Cuádriceps',
        exercises: [ex],
        now: () => now,
      );
      addTearDown(controller.dispose);
      controller.toggleSet(0);
      controller.finish();
      final summary = controller.summary;
      expect(summary.routineId, 'demo-legs');
      expect(summary.completedAt, now);
      expect(summary.completedSets, 1);
      expect(summary.totalSets, 3);
      expect(summary.notes, isNull);
    });
  });

  group('GainsDialogs y GainsEmptyState', () {
    testWidgets('showGainsConfirmDialog soporta variantes primary/danger y temas', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      bool? result;
      for (final theme in [GainsTheme.light, GainsTheme.dark]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () async {
                    result = await showGainsConfirmDialog(
                      context,
                      dialogKey: const ValueKey('confirm-dialog'),
                      title: '¿Limpiar historial?',
                      message: 'Esta acción eliminará todas tus sesiones.',
                      confirmLabel: 'Limpiar',
                      variant: GainsConfirmVariant.danger,
                    );
                  },
                  child: const Text('Abrir danger'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Abrir danger'));
        await tester.pumpAndSettle();
        final rect = tester.getRect(find.byKey(const ValueKey('confirm-dialog')));
        expect(rect.width, lessThanOrEqualTo(340));
        expect(find.text('¿Limpiar historial?'), findsOneWidget);
        expect(
          find.text('Esta acción eliminará todas tus sesiones.'),
          findsOneWidget,
        );
        final semanticsHandle = tester.ensureSemantics();
        expect(
          find.bySemanticsLabel('¿Limpiar historial?'),
          findsWidgets,
        );
        expect(
          find.bySemanticsLabel('Esta acción eliminará todas tus sesiones.'),
          findsOneWidget,
        );
        semanticsHandle.dispose();
        await tester.tap(find.text('Limpiar'));
        await tester.pumpAndSettle();
        expect(result, isTrue);
      }

      await tester.pumpWidget(
        MaterialApp(
          theme: GainsTheme.light,
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  result = await showGainsConfirmDialog(
                    context,
                    title: '¿Restablecer datos demo?',
                    message: 'Volverán las sesiones de ejemplo.',
                    confirmLabel: 'Restablecer',
                    variant: GainsConfirmVariant.primary,
                  );
                },
                child: const Text('Abrir primary'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Abrir primary'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(result, isFalse);
    });

    testWidgets('GainsEmptyState renderiza avatar, icono opcional y acción', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: GainsTheme.dark,
          home: Scaffold(
            body: GainsEmptyState(
              showCatAvatar: true,
              title: 'Aún sin sesiones',
              subtitle: 'Completa tu primer entrenamiento para ver tu progreso.',
              actionLabel: 'Ir a entrenar',
              actionIcon: HugeIcons.strokeRoundedPlay,
              onAction: () => tapped = true,
            ),
          ),
        ),
      );
      expect(find.text('Aún sin sesiones'), findsOneWidget);
      expect(find.text('Ir a entrenar'), findsOneWidget);
      await tester.tap(find.text('Ir a entrenar'));
      expect(tapped, isTrue);

      await tester.pumpWidget(
        MaterialApp(
          theme: GainsTheme.light,
          home: const Scaffold(
            body: GainsEmptyState(
              showCatAvatar: false,
              icon: HugeIcons.strokeRoundedHistory,
              title: 'Historial vacío',
              subtitle: 'No hay entrenamientos guardados.',
            ),
          ),
        ),
      );
      expect(find.text('Historial vacío'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('GainsCoachmarkOverlay y measureCoachmarkTarget', () {
    testWidgets(
      'mide objetivo relativo, bloquea fondo fuera del spotlight y dispara Omitir/Siguiente',
      (tester) async {
        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final containerKey = GlobalKey();
        final targetKey = GlobalKey();
        final unmountedKey = GlobalKey();
        var backgroundTaps = 0;
        var targetTaps = 0;
        var skipped = 0;
        var nextTapped = 0;

        Rect? measuredRect;

        await tester.pumpWidget(
          MaterialApp(
            theme: GainsTheme.light,
            home: Scaffold(
              body: Stack(
                key: containerKey,
                children: [
                  Positioned(
                    left: 24,
                    top: 64,
                    child: ElevatedButton(
                      key: const ValueKey('bg-btn'),
                      onPressed: () => backgroundTaps++,
                      child: const Text('Fondo'),
                    ),
                  ),
                  Positioned(
                    left: 40,
                    top: 220,
                    width: 180,
                    height: 48,
                    child: ElevatedButton(
                      key: targetKey,
                      onPressed: () => targetTaps++,
                      child: const Text('Objetivo'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        expect(measureCoachmarkTarget(unmountedKey, containerKey), isNull);
        measuredRect = measureCoachmarkTarget(targetKey, containerKey);
        expect(measuredRect, isNotNull);
        expect(measuredRect!.left, closeTo(40, 0.5));
        expect(measuredRect.top, closeTo(220, 0.5));
        expect(measuredRect.width, closeTo(180, 0.5));
        expect(measuredRect.height, closeTo(48, 0.5));
        expect(coachmarkRectChanged(measuredRect, measuredRect), isFalse);
        expect(
          coachmarkRectChanged(measuredRect, measuredRect.shift(const Offset(2, 0))),
          isTrue,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: GainsTheme.dark,
            home: Scaffold(
              body: Stack(
                key: containerKey,
                children: [
                  Positioned(
                    left: 24,
                    top: 64,
                    child: ElevatedButton(
                      key: const ValueKey('bg-btn'),
                      onPressed: () => backgroundTaps++,
                      child: const Text('Fondo'),
                    ),
                  ),
                  Positioned(
                    left: 40,
                    top: 220,
                    width: 180,
                    height: 48,
                    child: ElevatedButton(
                      key: targetKey,
                      onPressed: () => targetTaps++,
                      child: const Text('Objetivo'),
                    ),
                  ),
                  Positioned.fill(
                    child: GainsCoachmarkOverlay(
                      overlayKey: const ValueKey('home-coachmark-overlay'),
                      spotlightKey: const ValueKey('home-coachmark-spotlight'),
                      tooltipKey: const ValueKey('home-coachmark-tooltip'),
                      skipKey: const ValueKey('home-coachmark-skip'),
                      nextKey: const ValueKey('home-coachmark-next'),
                      targetRect: measuredRect,
                      stepLabel: '1 DE 3',
                      title: 'Organiza tus rutinas',
                      description: 'Crea tu primera rutina o toca Play.',
                      onSkip: () => skipped++,
                      onNext: () => nextTapped++,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('home-coachmark-overlay')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('home-coachmark-spotlight')),
          findsOneWidget,
        );
        expect(find.text('1 DE 3'), findsOneWidget);
        expect(find.text('Organiza tus rutinas'), findsOneWidget);

        // El tooltip se ubica debajo cuando el objetivo está en la mitad superior.
        final tooltipRect = tester.getRect(
          find.byKey(const ValueKey('home-coachmark-tooltip')),
        );
        expect(tooltipRect.top, greaterThan(measuredRect.bottom));

        // Fondo fuera del spotlight queda bloqueado.
        await tester.tap(
          find.byKey(const ValueKey('bg-btn')),
          warnIfMissed: false,
        );
        expect(backgroundTaps, 0);

        // Objetivo dentro del spotlight permanece interactivo.
        await tester.tap(find.byKey(targetKey));
        expect(targetTaps, 1);

        await tester.tap(find.byKey(const ValueKey('home-coachmark-skip')));
        expect(skipped, 1);

        await tester.tap(find.byKey(const ValueKey('home-coachmark-next')));
        expect(nextTapped, 1);
      },
    );

    testWidgets('coloca el tooltip arriba si el objetivo está cerca del borde inferior', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const bottomTarget = Rect.fromLTWH(40, 740, 200, 56);
      await tester.pumpWidget(
        MaterialApp(
          theme: GainsTheme.light,
          home: Scaffold(
            body: GainsCoachmarkOverlay(
              tooltipKey: const ValueKey('bottom-tooltip'),
              targetRect: bottomTarget,
              stepLabel: '3 DE 3',
              title: 'Sigue tu progreso offline',
              description: 'Consulta asistencia, volumen y peso corporal.',
              nextLabel: 'Finalizar',
              onSkip: () {},
              onNext: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final tooltipRect = tester.getRect(
        find.byKey(const ValueKey('bottom-tooltip')),
      );
      expect(tooltipRect.bottom, lessThan(bottomTarget.top));
      expect(find.text('Finalizar'), findsOneWidget);
    });
  });
}
