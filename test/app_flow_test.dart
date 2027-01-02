import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gains/app/gains_app.dart';
import 'package:gains/core/database/app_bootstrap.dart';
import 'package:gains/core/database/database_provider.dart';
import 'package:gains/core/database/gains_database.dart';
import 'package:gains/design_system/gains_theme.dart';
import 'package:gains/features/history/data/history_store.dart';
import 'package:gains/features/onboarding/presentation/onboarding_flow.dart';
import 'package:gains/features/profile/data/profile_store.dart';
import 'package:gains/features/profile/domain/user_profile.dart';
import 'package:gains/features/routines/data/routines_store.dart';
import 'package:gains/features/routines/domain/routine_models.dart';
import 'package:gains/features/routines/presentation/routine_screens.dart';
import 'package:gains/features/shell/presentation/gains_shell.dart';
import 'package:gains/features/workout/domain/workout_session.dart';
import 'package:gains/features/workout/presentation/workout_screen.dart';

Future<void> _dismissHomeCoachmarkIfVisible(WidgetTester tester) async {
  final skip = find.byKey(const ValueKey('home-coachmark-skip'));
  if (skip.evaluate().isNotEmpty) {
    await tester.tap(skip);
    await tester.pumpAndSettle();
  }
}

Future<void> _completeOnboarding(
  WidgetTester tester, {
  required String name,
  bool female = false,
  int? trainingDays,
  bool dismissTour = true,
}) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 1300));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Empezar'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Omitir'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), name);
  await tester.tap(find.text('Continuar'));
  await tester.pumpAndSettle();
  if (female) {
    await tester.tap(find.text('Femenino'));
  }
  for (var i = 0; i < 5; i++) {
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
  }
  final targetDays = trainingDays ?? 4;
  final dayOption = find.text('$targetDays');
  if (dayOption.evaluate().isNotEmpty) {
    await tester.tap(dayOption);
    await tester.pumpAndSettle();
  }
  await tester.tap(find.text('Comenzar a entrenar'));
  await tester.pumpAndSettle();
  if (dismissTour) {
    await _dismissHomeCoachmarkIfVisible(tester);
  }
}

void main() {
  testWidgets('perfil creado se refleja en Inicio y se puede repetir el onboarding', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const ProviderScope(child: GainsApp()));
    await _completeOnboarding(
      tester,
      name: 'Lucía',
      female: true,
      trainingDays: 3,
    );
    expect(find.text('Buenos días, Lucía'), findsOneWidget);
    expect(find.text('Meta: 3 días'), findsOneWidget);
    expect(find.text('0/3'), findsOneWidget);
    expect(find.text('Aún no tienes rutinas'), findsOneWidget);

    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pumpAndSettle();
    final replayFinder = find.text('Volver a ver la bienvenida');
    await tester.scrollUntilVisible(
      replayFinder,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(replayFinder);
    await tester.pumpAndSettle();
    await tester.tap(replayFinder);
    await tester.pumpAndSettle();
    expect(find.text('¿Repetir la bienvenida?'), findsOneWidget);
    await tester.tap(find.text('Repetir'));
    await _completeOnboarding(tester, name: 'Ana');
    expect(find.text('Buenos días, Ana'), findsOneWidget);
  });

  testWidgets(
    'arranque limpio tras onboarding muestra 0 rutinas, 0 sesiones y 1 pesaje inicial',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const GainsApp()),
      );
      await _completeOnboarding(tester, name: 'André');

      // Inicio arranca limpio (0 rutinas)
      expect(find.text('Buenos días, André'), findsOneWidget);
      expect(find.text('Aún no tienes rutinas'), findsOneWidget);
      expect(find.text('0/4'), findsOneWidget);
      expect(container.read(routinesProvider), isEmpty);
      expect(container.read(workoutHistoryProvider), isEmpty);

      // Peso inicial del onboarding queda registrado en BodyWeightLogStore
      final weighIns = container.read(bodyWeightLogProvider);
      expect(weighIns, hasLength(1));
      expect(
        weighIns.single.weightKg,
        container.read(profileProvider)!.weightKg,
      );
      expect(weighIns.single.note, 'Peso inicial (Onboarding)');

      // Entrenar muestra biblioteca vacía
      await tester.tap(find.byTooltip('Entrenar'));
      await tester.pumpAndSettle();
      expect(find.text('Tu biblioteca está vacía'), findsOneWidget);

      // Historial muestra estado vacío
      await tester.tap(find.byTooltip('Historial'));
      await tester.pumpAndSettle();
      expect(find.text('Sin sesiones registradas'), findsOneWidget);
    },
  );

  testWidgets(
    'botón Cargar datos demo en Ajustes puebla rutinas, historial y pesajes',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const GainsApp()),
      );
      await _completeOnboarding(tester, name: 'André');
      expect(container.read(routinesProvider), isEmpty);
      expect(container.read(workoutHistoryProvider), isEmpty);
      expect(container.read(bodyWeightLogProvider), hasLength(1));

      await tester.tap(find.byTooltip('Ajustes'));
      await tester.pumpAndSettle();

      final loadDemoFinder = find.text('Cargar datos demo');
      await tester.scrollUntilVisible(
        loadDemoFinder,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(loadDemoFinder);
      await tester.pumpAndSettle();
      await tester.tap(loadDemoFinder);
      await tester.pumpAndSettle();

      expect(find.text('¿Cargar datos demo?'), findsOneWidget);
      await tester.tap(find.text('Cargar'));
      await tester.pumpAndSettle();

      expect(find.text('Datos demo cargados'), findsOneWidget);
      expect(container.read(routinesProvider), hasLength(4));
      expect(container.read(workoutHistoryProvider), hasLength(11));
      expect(container.read(bodyWeightLogProvider), hasLength(8));

      // Esperar a que el SnackBar flotante desaparezca antes de pulsar la barra inferior
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      // Al volver a Inicio las rutinas demo ya aparecen pobladas en orden real
      await tester.tap(find.byTooltip('Inicio'));
      await tester.pumpAndSettle();
      expect(find.text('Aún no tienes rutinas'), findsNothing);
      expect(find.text('Rutina de Cuerpo Completo'), findsOneWidget);
      final backRoutineFinder = find.text('Rutina de Espalda y Bíceps');
      await tester.scrollUntilVisible(
        backRoutineFinder,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(backRoutineFinder, findsOneWidget);
    },
  );

  testWidgets(
    'persistencia end-to-end en GainsApp salta onboarding y conserva perfil, membresía, tema, unidad y rutina',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = GainsDatabase.inMemory();
      addTearDown(db.close);

      // 1. Primera sesión: onboarding + cambios en Ajustes + rutina personalizada.
      final container1 = ProviderContainer(
        overrides: [gainsDatabaseProvider.overrideWithValue(db)],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container1,
          child: const GainsApp(),
        ),
      );
      await _completeOnboarding(tester, name: 'André');
      expect(find.byType(GainsShell), findsOneWidget);

      await tester.tap(find.byTooltip('Ajustes'));
      await tester.pumpAndSettle();

      // Editar Venc. Mensualidad -> 15 NOV
      final membershipFinder = find.text('Venc. Mensualidad');
      await tester.scrollUntilVisible(
        membershipFinder,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(membershipFinder);
      await tester.pumpAndSettle();
      await tester.tap(membershipFinder);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '15 nov');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      expect(find.text('15 NOV'), findsOneWidget);

      // Cambiar unidad a LB
      final unitFinder = find.text('Unidad de Carga');
      await tester.scrollUntilVisible(
        unitFinder,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(unitFinder);
      await tester.pumpAndSettle();
      await tester.tap(unitFinder);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Libras'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      // Cambiar tema a Oscuro
      final themeFinder = find.text('Temas');
      await tester.scrollUntilVisible(
        themeFinder,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(themeFinder);
      await tester.pumpAndSettle();
      await tester.tap(themeFinder);
      await tester.pumpAndSettle();

      // Crear y persistir una rutina personalizada
      const customRoutine = Routine(
        id: 'custom-push-7b',
        name: 'Empuje Persistente',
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
            sets: 4,
            reps: 8,
            weight: 60,
          ),
        ],
      );
      await container1.read(routinesProvider.notifier).save(customRoutine);
      await Future.wait([
        container1.read(profileProvider.notifier).flush(),
        container1.read(userSettingsProvider.notifier).flush(),
        container1.read(routinesProvider.notifier).flush(),
        container1.read(bodyWeightLogProvider.notifier).flush(),
      ]);

      // Simular recarga completa (F5): desmontar árbol y desechar primer ProviderContainer
      await tester.pumpWidget(const SizedBox.shrink());
      container1.dispose();

      // 2. Segunda sesión con la misma base de datos
      final container2 = ProviderContainer(
        overrides: [gainsDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(container2.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container2,
          child: const GainsApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Salta onboarding y muestra directamente GainsShell con el estado persistido
      expect(find.byType(OnboardingFlow), findsNothing);
      expect(find.byType(GainsShell), findsOneWidget);
      expect(find.text('Buenos días, André'), findsOneWidget);
      expect(find.text('Empuje Persistente'), findsOneWidget);
      expect(find.textContaining('lb'), findsWidgets);

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.dark);
      expect(container2.read(userSettingsProvider).weightUnit, WeightUnit.lb);
      expect(container2.read(bodyWeightLogProvider), hasLength(1));

      // Verificar Venc. Mensualidad en Ajustes
      await tester.tap(find.byTooltip('Ajustes'));
      await tester.pumpAndSettle();
      final persistedMembership = find.text('15 NOV');
      await tester.scrollUntilVisible(
        persistedMembership,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(persistedMembership, findsOneWidget);
    },
  );

  testWidgets('shell conecta Progreso, Historial, Ajustes e Inicio con estado compartido', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await loadDemoDatasetInContainer(container);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: GainsTheme.light, home: const GainsShell()),
      ),
    );
    await tester.pumpAndSettle();
    await _dismissHomeCoachmarkIfVisible(tester);

    // Inicio muestra datos vivos demo (peso, asistencia real y PR más reciente)
    expect(find.text('78.0 kg'), findsOneWidget);
    expect(find.text('70.0 kg'), findsOneWidget);
    expect(find.text('Sentadilla Hack'), findsOneWidget);
    expect(find.text('40.0 kg'), findsOneWidget);

    // Al cambiar unidad a lb y activar datos vacíos, Inicio se actualiza en vivo
    container.read(userSettingsProvider.notifier).setWeightUnit(WeightUnit.lb);
    await tester.pumpAndSettle();
    expect(find.text('172.0 lb'), findsOneWidget);
    expect(find.text('154.3 lb'), findsOneWidget);
    expect(find.text('88.2 lb'), findsOneWidget);

    container.read(userSettingsProvider.notifier).setPreviewEmptyData(true);
    await tester.pumpAndSettle();
    expect(find.text('0/4'), findsOneWidget);
    expect(find.text('Sin récords aún'), findsOneWidget);

    // Tab Progreso real
    await tester.tap(find.byTooltip('Progreso'));
    await tester.pumpAndSettle();
    expect(find.text('MÉTRICAS Y RENDIMIENTO'), findsOneWidget);
    expect(find.text('0 DÍAS'), findsOneWidget);

    // Tab Historial real en estado vacío con CTA hacia Entrenar
    await tester.tap(find.byTooltip('Historial'));
    await tester.pumpAndSettle();
    expect(find.text('Sin sesiones registradas'), findsOneWidget);
    await tester.tap(find.text('Ir a entrenar'));
    await tester.pumpAndSettle();
    expect(container.read(selectedTabProvider), 1);
    expect(find.text('Entrenamiento'), findsOneWidget);
  });

  testWidgets(
    'iniciar rutina con sesión activa usa diálogo Gains y bottom bar evita semántica duplicada',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final activeSession = WorkoutSessionController(
        routineName: 'Rutina en curso',
        exercises: [
          const WorkoutExercise(
            id: 'bench',
            name: 'Press de banca',
            muscle: 'Pecho',
            equipment: 'Barra',
            sets: 3,
            reps: 8,
            weight: 60,
            restSeconds: 90,
          ),
        ],
      );

      final container = ProviderContainer(
        overrides: [
          activeWorkoutProvider.overrideWith((ref) => activeSession),
          routinesProvider.overrideWith(
            (ref) => RoutinesStore(initial: buildDemoRoutines()),
          ),
        ],
      );
      addTearDown(container.dispose);

      try {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(theme: GainsTheme.dark, home: const GainsShell()),
          ),
        );
        await tester.pumpAndSettle();

        final semantics = tester.ensureSemantics();
        // Los Tooltip de la barra inferior excluyen semántica para no duplicar labels.
        for (final label in GainsShell.labels) {
          final tooltipFinder = find.byTooltip(label);
          final tooltip = tester.widget<Tooltip>(tooltipFinder);
          expect(tooltip.excludeFromSemantics, isTrue);
          final semanticNode = tester.getSemantics(
            find.descendant(
              of: tooltipFinder,
              matching: find.bySemanticsLabel(label),
            ),
          );
          expect(semanticNode.label, label);
        }
        semantics.dispose();

        // Intentar iniciar otra rutina muestra el diálogo Gains (no AlertDialog M3).
        final startButton = find.byTooltip('Iniciar entrenamiento').first;
        await tester.ensureVisible(startButton);
        await tester.pumpAndSettle();
        await tester.tap(startButton);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('active-workout-confirm-dialog')),
          findsOneWidget,
        );
        expect(find.byType(AlertDialog), findsNothing);
        expect(find.text('Entrenamiento activo'), findsOneWidget);
        expect(find.text('Continuar'), findsOneWidget);

        // Cancelar cierra el diálogo sin abrir WorkoutScreen.
        await tester.tap(find.text('Cancelar'));
        await tester.pumpAndSettle();
        expect(find.byType(WorkoutScreen), findsNothing);

        // Confirmar reanuda la sesión activa.
        await tester.tap(startButton);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continuar'));
        await tester.pumpAndSettle();
        expect(find.byType(WorkoutScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        activeSession.dispose();
      }
    },
  );

  testWidgets(
    'tour guiado de 3 pasos cubre Inicio (1 DE 3), Progreso (3 DE 3) y se reinicia desde Ajustes',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const GainsApp()),
      );
      await _completeOnboarding(tester, name: 'Camila', dismissTour: false);

      // Paso 1 DE 3 en Inicio.
      expect(
        find.byKey(const ValueKey('home-coachmark-overlay')),
        findsOneWidget,
      );
      expect(find.text('1 DE 3'), findsOneWidget);
      expect(find.text('Organiza tus rutinas'), findsOneWidget);
      expect(
        container.read(userSettingsProvider).homeCoachmarkSeen,
        isFalse,
      );

      await tester.tap(find.byKey(const ValueKey('home-coachmark-next')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('home-coachmark-overlay')),
        findsNothing,
      );
      expect(
        container.read(userSettingsProvider).homeCoachmarkSeen,
        isTrue,
      );

      // Paso 3 DE 3 en Progreso.
      await tester.tap(find.byTooltip('Progreso'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('progress-coachmark-overlay')),
        findsOneWidget,
      );
      expect(find.text('3 DE 3'), findsOneWidget);
      expect(find.text('Sigue tu progreso offline'), findsOneWidget);
      expect(find.text('Finalizar'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('progress-coachmark-next')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('progress-coachmark-overlay')),
        findsNothing,
      );
      expect(
        container.read(userSettingsProvider).progressCoachmarkSeen,
        isTrue,
      );

      // Repetir guía interactiva en Ajustes reinicia el tour y vuelve a Inicio.
      await tester.tap(find.byTooltip('Ajustes'));
      await tester.pumpAndSettle();
      final repeatFinder = find.text('Repetir guía interactiva');
      await tester.scrollUntilVisible(
        repeatFinder,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(repeatFinder);
      await tester.pumpAndSettle();
      await tester.tap(repeatFinder);
      await tester.pumpAndSettle();

      expect(find.text('Guía interactiva reiniciada'), findsOneWidget);
      expect(container.read(selectedTabProvider), 0);
      expect(
        find.byKey(const ValueKey('home-coachmark-overlay')),
        findsOneWidget,
      );

      // Omitir marca todos los coachmarks como vistos.
      await tester.tap(find.byKey(const ValueKey('home-coachmark-skip')));
      await tester.pumpAndSettle();
      final settings = container.read(userSettingsProvider);
      expect(settings.homeCoachmarkSeen, isTrue);
      expect(settings.coachmarkSeen, isTrue);
      expect(settings.progressCoachmarkSeen, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'CTA Crear primera rutina en Inicio abre RoutineEditorScreen en 1 toque y rutinas propias usan PR previo real',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const customRoutine = Routine(
        id: 'custom-user-push',
        name: 'Empuje Propio',
        focus: ['Pecho'],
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
            weight: 80,
          ),
          RoutineExercise(
            exercise: Exercise(
              id: 'pectorals/cable-fly',
              name: 'Apertura en polea',
              muscle: 'pectorals',
              bodyPart: 'chest',
              equipment: 'cable',
            ),
            sets: 3,
            reps: 12,
            weight: 20,
          ),
        ],
      );

      final priorSession = WorkoutSummary(
        id: 'ws-prior-pr',
        routineId: 'custom-user-push',
        routineName: 'Empuje Propio',
        duration: const Duration(minutes: 40),
        completedSets: 3,
        volume: 1980,
        completedAt: DateTime(2027, 1, 1, 18, 0),
        personalRecord: 82.5,
        personalRecordExerciseName: 'Press de banca con barra',
        exercises: const [
          WorkoutSummaryExercise(
            id: 'pectorals/barbell-bench-press',
            name: 'Press de banca con barra',
            completedSets: 3,
            volume: 1980,
          ),
        ],
      );

      final container = ProviderContainer(
        overrides: [
          profileProvider.overrideWith((_) => ProfileStore(UserProfile.demo)),
          workoutHistoryProvider.overrideWith(
            (_) => WorkoutHistoryStore(initial: [priorSession]),
          ),
          userSettingsProvider.overrideWith(
            (_) => UserSettingsStore(
              const UserSettings(
                homeCoachmarkSeen: true,
                coachmarkSeen: true,
                progressCoachmarkSeen: true,
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(theme: GainsTheme.light, home: const GainsShell()),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Con 0 rutinas, pulsar "Crear primera rutina" abre RoutineEditorScreen en 1 toque.
      final createBtn = find.text('Crear primera rutina');
      await tester.drag(find.byType(ListView).first, const Offset(0, -320));
      await tester.pumpAndSettle();
      await tester.ensureVisible(createBtn);
      await tester.pumpAndSettle();
      await tester.tap(createBtn);
      await tester.pumpAndSettle();
      expect(find.byType(RoutineEditorScreen), findsOneWidget);

      Navigator.of(tester.element(find.byType(RoutineEditorScreen))).pop();
      await tester.pumpAndSettle();

      // 2. Guardar rutina propia y al iniciarla verificar previousWeight real desde PRs.
      await container.read(routinesProvider.notifier).save(customRoutine);
      await tester.pumpAndSettle();

      final startBtn = find.byTooltip('Iniciar entrenamiento').first;
      await tester.ensureVisible(startBtn);
      await tester.pumpAndSettle();
      await tester.tap(startBtn);
      await tester.pumpAndSettle();

      expect(find.byType(WorkoutScreen), findsOneWidget);
      final active = container.read(activeWorkoutProvider)!;
      expect(active.progress[0].exercise.previousWeight, 82.5);
      expect(active.progress[1].exercise.previousWeight, isNull);
      expect(find.textContaining('× 8'), findsWidgets);

      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    },
  );
}
