import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gains/design_system/gains_theme.dart';
import 'package:gains/design_system/load_graphic.dart';
import 'package:gains/features/history/data/history_store.dart';
import 'package:gains/features/profile/data/profile_store.dart';
import 'package:gains/features/profile/domain/user_profile.dart';
import 'package:gains/features/workout/data/workout_coachmark_provider.dart';
import 'package:gains/features/workout/domain/workout_session.dart';
import 'package:gains/features/workout/presentation/workout_screen.dart';

void main() {
  const exercise = WorkoutExercise(
    id: 'lats/cable-pulldown',
    name: 'Jalón al pecho con polea',
    muscle: 'Espalda',
    equipment: 'Polea',
    sets: 2,
    reps: 10,
    weight: 40,
    previousWeight: 40,
    imageAsset: 'assets/figma/workout_exercise.png',
  );

  test(
    'el temporizador conserva la hora final y el resumen usa solo series completadas',
    () {
      var now = DateTime(2027, 1, 1);
      final c = WorkoutSessionController(
        routineName: 'Espalda',
        exercises: [exercise],
        now: () => now,
      );
      addTearDown(c.dispose);
      c.toggleSet(0);
      expect(c.remainingRest.inSeconds, 90);
      now = now.add(const Duration(seconds: 30));
      expect(c.remainingRest.inSeconds, 60);
      c.adjustRest(15);
      expect(c.remainingRest.inSeconds, 75);
      c.finish();
      expect(c.summary.completedSets, 1);
      expect(c.summary.volume, 400);
      expect(c.summary.personalRecord, 40);
    },
  );

  test('el descanso respeta la configuración de cada ejercicio', () {
    var now = DateTime(2027, 1, 1);
    const shortRest = WorkoutExercise(
      id: 'a',
      name: 'A',
      muscle: 'Pecho',
      equipment: 'Barra',
      sets: 1,
      reps: 8,
      weight: 30,
      restSeconds: 45,
    );
    const longRest = WorkoutExercise(
      id: 'b',
      name: 'B',
      muscle: 'Espalda',
      equipment: 'Polea',
      sets: 1,
      reps: 8,
      weight: 30,
      restSeconds: 120,
    );
    final c = WorkoutSessionController(
      routineName: 'Rutina',
      exercises: [shortRest, longRest],
      now: () => now,
    );
    addTearDown(c.dispose);
    c.toggleSet(0);
    expect(c.remainingRest.inSeconds, 45);
    c.skipRest();
    c.selectExercise(1);
    c.startRest();
    expect(c.remainingRest.inSeconds, 120);
    now = now.add(const Duration(seconds: 20));
    expect(c.remainingRest.inSeconds, 100);
  });

  test('el volumen de mancuernas suma el peso de ambas', () {
    const dumbbells = WorkoutExercise(
      id: 'a',
      name: 'Press',
      muscle: 'Pecho',
      equipment: 'Mancuernas',
      sets: 1,
      reps: 10,
      weight: 16,
    );
    final c = WorkoutSessionController(
      routineName: 'Rutina',
      exercises: [dumbbells],
    );
    addTearDown(c.dispose);
    c.toggleSet(0);
    c.finish();
    expect(c.summary.volume, 320);
  });

  test('una serie no se registra con peso vacío o repeticiones inválidas', () {
    final c = WorkoutSessionController(
      routineName: 'Rutina',
      exercises: [exercise],
    );
    addTearDown(c.dispose);
    c.editWeightInput(0, '');
    expect(c.toggleSet(0), isFalse);
    expect(c.completedSets, 0);
    c.editWeightInput(0, '0');
    c.editRepsInput(0, '0');
    expect(c.toggleSet(0), isFalse);
    c.editRepsInput(0, '10');
    expect(c.toggleSet(0), isTrue);
    expect(c.completedSets, 1);
  });

  testWidgets('entrenamiento registra series, descanso, carga y resumen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = WorkoutSessionController(
      routineName: 'Espalda',
      exercises: [exercise],
    );
    WorkoutSummary? saved;
    var minimized = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: GainsTheme.light,
        home: WorkoutScreen(
          controller: controller,
          onMinimize: () => minimized = true,
          onDiscard: () {},
          onSave: (summary) => saved = summary,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Jalón al pecho con polea'), findsOneWidget);
    await tester.tap(find.text('Carga'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+5'));
    await tester.pumpAndSettle();
    expect(controller.current.sets.first.weight, 45);
    await tester.ensureVisible(find.byTooltip('Completar serie 1'));
    await tester.tap(find.byTooltip('Completar serie 1'));
    await tester.pumpAndSettle();
    expect(find.textContaining('DESCANSO · SERIE 1'), findsOneWidget);
    await tester.tap(find.text('+15s'));
    await tester.pump();
    expect(controller.remainingRest.inSeconds, greaterThan(90));
    await tester.tap(find.text('Minimizar'));
    await tester.pumpAndSettle();
    expect(controller.hasRest, isTrue);
    await tester.ensureVisible(find.byTooltip('Minimizar entrenamiento'));
    await tester.tap(find.byTooltip('Minimizar entrenamiento'));
    expect(minimized, isTrue);
    await tester.tap(find.byTooltip('Terminar entrenamiento'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terminar'));
    await tester.pumpAndSettle();
    expect(find.text('¡Entreno Finalizado!'), findsOneWidget);
    expect(find.text('450 kg'), findsOneWidget);
    await tester.tap(find.text('Guardar en Historial'));
    expect(saved?.completedSets, 1);
    expect(saved?.volume, 450);
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });

  testWidgets('la carga visual se adapta al equipo y al ancho pequeño', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final theme in [GainsTheme.light, GainsTheme.dark]) {
      for (final entry in {
        'Barra': 'Barra 20 kg',
        'Polea': '8 placas × 5 kg',
        'Máquina': 'MÁQUINA · 2 PIVOTES',
        'Mancuernas': 'Par (×2) · Mango 2 kg',
      }.entries) {
        final c = WorkoutSessionController(
          routineName: 'Rutina',
          exercises: [
            WorkoutExercise(
              id: entry.key,
              name: 'Ejercicio',
              muscle: 'Pecho',
              equipment: entry.key,
              sets: 1,
              reps: 10,
              weight: 40,
            ),
          ],
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: WorkoutScreen(
              controller: c,
              onMinimize: () {},
              onSave: (_) {},
              onDiscard: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Carga'));
        await tester.pumpAndSettle();
        expect(find.text(entry.value), findsOneWidget, reason: entry.key);
        expect(tester.takeException(), isNull, reason: entry.key);
        await tester.pumpWidget(const SizedBox.shrink());
        c.dispose();
      }
    }
  });

  testWidgets('los diálogos se centran y limitan su ancho en escritorio', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final c = WorkoutSessionController(
      routineName: 'Rutina',
      exercises: [exercise],
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: GainsTheme.light,
        home: WorkoutScreen(
          controller: c,
          onMinimize: () {},
          onSave: (_) {},
          onDiscard: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Terminar entrenamiento'));
    await tester.pumpAndSettle();
    final finishRect = tester.getRect(
      find.byKey(const ValueKey('workout-finish-dialog')),
    );
    expect(finishRect.width, lessThanOrEqualTo(340));
    expect(finishRect.center.dx, closeTo(600, 1));
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('Completar serie 1'));
    await tester.tap(find.byTooltip('Completar serie 1'));
    await tester.pumpAndSettle();
    final restRect = tester.getRect(
      find.byKey(const ValueKey('workout-rest-dialog')),
    );
    expect(restRect.width, lessThanOrEqualTo(340));
    expect(restRect.center.dx, closeTo(600, 1));
    await tester.tap(find.text('Omitir descanso'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Terminar entrenamiento'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terminar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Descartar entrenamiento'));
    await tester.pumpAndSettle();
    final discardRect = tester.getRect(
      find.byKey(const ValueKey('workout-discard-dialog')),
    );
    expect(discardRect.width, lessThanOrEqualTo(340));
    expect(discardRect.center.dx, closeTo(600, 1));
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    c.dispose();
  });

  testWidgets(
    'coachmark aparece la primera vez en ProviderScope y se descarta con Omitir',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer();
      addTearDown(container.dispose);
      final c = WorkoutSessionController(
        routineName: 'Espalda',
        exercises: [exercise],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: GainsTheme.light,
            home: WorkoutScreen(
              controller: c,
              onMinimize: () {},
              onSave: (_) {},
              onDiscard: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('workout-coachmark-overlay')),
        findsOneWidget,
      );
      expect(find.text('2 DE 3'), findsOneWidget);
      expect(find.text('Visualiza tu carga en vivo'), findsOneWidget);
      expect(
        find.text(
          'Cambia a Carga para armar tu barra o polea sincronizada con cada serie.',
        ),
        findsOneWidget,
      );
      // El spotlight recorta el SegmentedControl real sin duplicar sus textos.
      expect(find.text('Técnica'), findsOneWidget);
      expect(find.text('Carga'), findsOneWidget);

      final spotlightRect = tester.getRect(
        find.byKey(const ValueKey('workout-coachmark-spotlight')),
      );
      final tooltipRect = tester.getRect(
        find.byKey(const ValueKey('workout-coachmark-tooltip')),
      );
      expect(tooltipRect.top, closeTo(spotlightRect.bottom + 8, 1));
      expect(tooltipRect.width, closeTo(300, 1));
      expect(container.read(workoutCoachmarkSeenProvider), isFalse);

      await tester.tap(find.byKey(const ValueKey('workout-coachmark-skip')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('workout-coachmark-overlay')),
        findsNothing,
      );
      expect(c.showLoad, isFalse);
      expect(container.read(workoutCoachmarkSeenProvider), isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      c.dispose();
    },
  );

  testWidgets(
    'coachmark cambia a vista Carga con Siguiente o tocando Carga en el spotlight',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // 1. Pulsando Siguiente cambia a Carga y guarda estado visto.
      final container1 = ProviderContainer();
      addTearDown(container1.dispose);
      final c1 = WorkoutSessionController(
        routineName: 'Espalda',
        exercises: [exercise],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container1,
          child: MaterialApp(
            theme: GainsTheme.dark,
            home: WorkoutScreen(
              controller: c1,
              onMinimize: () {},
              onSave: (_) {},
              onDiscard: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('workout-coachmark-overlay')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('workout-coachmark-next')));
      await tester.pumpAndSettle();

      expect(c1.showLoad, isTrue);
      expect(
        find.byKey(const ValueKey('workout-coachmark-overlay')),
        findsNothing,
      );
      expect(container1.read(workoutCoachmarkSeenProvider), isTrue);
      expect(find.text('8 placas × 5 kg'), findsOneWidget);

      // 2. Pulsando Carga directamente en el spotlight también cambia y descarta.
      await tester.pumpWidget(const SizedBox.shrink());
      c1.dispose();
      final container2 = ProviderContainer();
      addTearDown(container2.dispose);
      final c2 = WorkoutSessionController(
        routineName: 'Espalda',
        exercises: [exercise],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container2,
          child: MaterialApp(
            theme: GainsTheme.light,
            home: WorkoutScreen(
              controller: c2,
              onMinimize: () {},
              onSave: (_) {},
              onDiscard: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Carga'));
      await tester.pumpAndSettle();

      expect(c2.showLoad, isTrue);
      expect(
        find.byKey(const ValueKey('workout-coachmark-overlay')),
        findsNothing,
      );
      expect(container2.read(workoutCoachmarkSeenProvider), isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      c2.dispose();
    },
  );

  testWidgets(
    'coachmark bloquea controles de fondo fuera del spotlight mientras está visible',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer();
      addTearDown(container.dispose);
      final c = WorkoutSessionController(
        routineName: 'Espalda',
        exercises: [exercise],
      );
      var minimized = false;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: GainsTheme.light,
            home: WorkoutScreen(
              controller: c,
              onMinimize: () => minimized = true,
              onSave: (_) {},
              onDiscard: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('workout-coachmark-overlay')),
        findsOneWidget,
      );

      // Tocar controles detrás del backdrop desenfocado no debe dispararlos.
      await tester.tap(
        find.byTooltip('Minimizar entrenamiento'),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(minimized, isFalse);

      await tester.tap(
        find.byTooltip('Terminar entrenamiento'),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('workout-finish-dialog')), findsNothing);

      await tester.tap(
        find.byTooltip('Completar serie 1'),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(c.completedSets, 0);

      // Al descartar con Omitir, los controles de fondo vuelven a responder.
      await tester.tap(find.byKey(const ValueKey('workout-coachmark-skip')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Minimizar entrenamiento'));
      expect(minimized, isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      c.dispose();
    },
  );

  testWidgets(
    'coachmark y entrenamiento activo soportan modo oscuro, textos largos y escritorio',
    (tester) async {
      final longExercises = [
        const WorkoutExercise(
          id: 'long-1',
          name:
              'Press de banca inclinado con mancuernas en agarre neutro controlado',
          muscle: 'Pecho superior',
          equipment: 'Mancuernas',
          sets: 2,
          reps: 10,
          weight: 22.5,
          previousWeight: 20,
        ),
        const WorkoutExercise(
          id: 'long-2',
          name: 'Remo unilateral en polea baja con rotación escapular completa',
          muscle: 'Espalda',
          equipment: 'Polea',
          sets: 2,
          reps: 12,
          weight: 35,
        ),
      ];

      for (final size in const [
        Size(320, 568),
        Size(393, 852),
        Size(1280, 800),
      ]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        final c = WorkoutSessionController(
          routineName: 'Rutina de hipertrofia tren superior completo',
          exercises: longExercises,
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: GainsTheme.dark,
            home: WorkoutScreen(
              controller: c,
              showCoachmark: true,
              onMinimize: () {},
              onSave: (_) {},
              onDiscard: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('workout-coachmark-tooltip')),
          findsOneWidget,
        );
        final spotlightRect = tester.getRect(
          find.byKey(const ValueKey('workout-coachmark-spotlight')),
        );
        final tooltipRect = tester.getRect(
          find.byKey(const ValueKey('workout-coachmark-tooltip')),
        );
        expect(tooltipRect.left, greaterThanOrEqualTo(16));
        expect(tooltipRect.right, lessThanOrEqualTo(size.width - 16 + 0.5));
        expect(
          tooltipRect.center.dx,
          closeTo(spotlightRect.center.dx, size.width < 340 ? 20 : 2),
        );
        expect(tester.takeException(), isNull, reason: 'size=$size');

        await tester.tap(find.byKey(const ValueKey('workout-coachmark-skip')));
        await tester.pumpAndSettle();
        c.toggleSet(0);
        c.finish();
        await tester.pumpAndSettle();
        expect(find.text('¡Entreno Finalizado!'), findsOneWidget);
        expect(find.text('Compartir'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('NUEVO RÉCORD (PR)'),
          120,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('NUEVO RÉCORD (PR)'), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'summary size=$size');

        await tester.pumpWidget(const SizedBox.shrink());
        c.dispose();
      }
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  test(
    'controlador convierte edición/ajuste en lb a kg internos y respeta autoStartRest',
    () {
      final c = WorkoutSessionController(
        routineName: 'Espalda',
        exercises: [exercise],
      );
      addTearDown(c.dispose);

      c.editWeightInput(0, '100', unit: WeightUnit.lb);
      expect(c.current.sets[0].weight, closeTo(lbToKg(100), 1e-6));

      c.adjustWeight(5, unit: WeightUnit.lb);
      expect(c.current.sets[0].weight, closeTo(lbToKg(105), 1e-6));

      expect(c.toggleSet(0, autoStartRest: false), isTrue);
      expect(c.current.sets[0].completed, isTrue);
      expect(c.hasRest, isFalse);
    },
  );

  testWidgets(
    'WorkoutScreen y LoadGraphic respetan unidad lb en entreno activo y resumen',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(workoutHistoryProvider.notifier).loadDemoData();
      container
          .read(userSettingsProvider.notifier)
          .setWeightUnit(WeightUnit.lb);
      container.read(workoutCoachmarkSeenProvider.notifier).state = true;

      final c = WorkoutSessionController(
        routineName: 'Espalda',
        exercises: [exercise],
      );
      WorkoutSummary? saved;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: GainsTheme.light,
            home: WorkoutScreen(
              controller: c,
              onMinimize: () {},
              onDiscard: () {},
              onSave: (summary) => saved = summary,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Etiquetas y valores iniciales convertidos a lb (40 kg ≈ 88.2 lb).
      expect(find.text('LB'), findsOneWidget);
      expect(find.text('KG'), findsNothing);
      expect(find.text('PR 88.2 lb'), findsOneWidget);
      expect(find.text('88 lb × 10'), findsNWidgets(2));

      // Vista Carga muestra gráfico y botones rápidos en lb.
      await tester.tap(find.text('Carga'));
      await tester.pumpAndSettle();
      expect(find.text('88.2 lb'), findsOneWidget);
      expect(find.text('-10'), findsOneWidget);
      expect(find.text('+10'), findsOneWidget);

      await tester.tap(find.text('+5'));
      await tester.pumpAndSettle();
      expect(c.current.sets.first.weight, closeTo(40 + lbToKg(5), 1e-6));
      expect(find.text('93.2 lb'), findsOneWidget);

      // Editar peso en lb actualiza el peso interno en kg.
      final firstWeightField = find.byType(TextFormField).first;
      await tester.ensureVisible(firstWeightField);
      await tester.enterText(firstWeightField, '100');
      await tester.pumpAndSettle();
      expect(c.current.sets.first.weight, closeTo(lbToKg(100), 1e-6));
      expect(find.text('100.0 lb'), findsOneWidget);

      // Completar serie muestra descanso con siguiente serie en lb.
      await tester.ensureVisible(find.byTooltip('Completar serie 1'));
      await tester.tap(find.byTooltip('Completar serie 1'));
      await tester.pumpAndSettle();
      expect(find.text('Siguiente: Serie 2 · 88.2 lb × 10'), findsOneWidget);
      await tester.tap(find.text('Omitir descanso'));
      await tester.pumpAndSettle();

      // Finalizar muestra volumen total y PR en lb, conservando volumen interno en kg.
      await tester.tap(find.byTooltip('Terminar entrenamiento'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Terminar'));
      await tester.pumpAndSettle();
      expect(find.text('1,000 lb'), findsOneWidget);
      expect(find.text('100.0 lb'), findsOneWidget);
      expect(find.text('4 sem'), findsOneWidget);

      await tester.tap(find.text('Guardar en Historial'));
      expect(saved?.volume, closeTo(lbToKg(100) * 10, 1e-4));
      expect(saved?.personalRecord, closeTo(lbToKg(100), 1e-4));

      await tester.pumpWidget(const SizedBox.shrink());
      c.dispose();
    },
  );

  testWidgets('GainsLoadGraphic adapta etiquetas y placas a lb sin desbordes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final theme in [GainsTheme.light, GainsTheme.dark]) {
      for (final entry in {
        'Barra': ('Barra 45 lb', lbToKg(95)),
        'Polea': ('9 placas × 10 lb', lbToKg(90)),
        'Máquina': ('MÁQUINA · 2 PIVOTES', lbToKg(100)),
        'Mancuernas': ('Par (×2) · Mango 5 lb', lbToKg(35)),
      }.entries) {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: Center(
                child: GainsLoadGraphic(
                  equipment: entry.key,
                  weight: entry.value.$2,
                  unit: WeightUnit.lb,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(entry.value.$1), findsOneWidget, reason: entry.key);
        expect(tester.takeException(), isNull, reason: entry.key);
      }
    }
  });

  testWidgets(
    'respeta autoStartRest: false y hapticFeedback: false de userSettingsProvider',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final hapticCalls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'HapticFeedback.vibrate') {
              hapticCalls.add(call);
            }
            return null;
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      final container = ProviderContainer();
      addTearDown(container.dispose);
      final settings = container.read(userSettingsProvider.notifier);
      settings.setAutoStartRest(false);
      settings.setHapticFeedback(false);
      container.read(workoutCoachmarkSeenProvider.notifier).state = true;

      final c = WorkoutSessionController(
        routineName: 'Espalda',
        exercises: [exercise],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: GainsTheme.light,
            home: WorkoutScreen(
              controller: c,
              onMinimize: () {},
              onDiscard: () {},
              onSave: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Ajuste rápido en Carga no dispara hápticos cuando está desactivado.
      await tester.tap(find.text('Carga'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('+5'));
      await tester.pumpAndSettle();
      expect(hapticCalls, isEmpty);

      // Completar serie no abre ni inicia el descanso automático ni dispara hápticos.
      await tester.ensureVisible(find.byTooltip('Completar serie 1'));
      await tester.tap(find.byTooltip('Completar serie 1'));
      await tester.pumpAndSettle();
      expect(c.completedSets, 1);
      expect(c.hasRest, isFalse);
      expect(find.byKey(const ValueKey('workout-rest-dialog')), findsNothing);
      expect(hapticCalls, isEmpty);

      // Activar hápticos sí dispara vibración en ajuste rápido.
      settings.setHapticFeedback(true);
      await tester.pumpAndSettle();
      await tester.tap(find.text('+2.5'));
      await tester.pumpAndSettle();
      expect(hapticCalls, isNotEmpty);

      await tester.pumpWidget(const SizedBox.shrink());
      c.dispose();
    },
  );

  testWidgets(
    'WorkoutSummary muestra racha real de workoutStatsProvider y fallback limpio',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // 1. Con historial de 1 semana muestra '1 sem'.
      final singleWeekSession = WorkoutSummary(
        routineName: 'Espalda',
        duration: const Duration(minutes: 40),
        completedSets: 3,
        volume: 1200,
        exercises: const [
          WorkoutSummaryExercise(
            id: 'lats/cable-pulldown',
            name: 'Jalón al pecho con polea',
            completedSets: 3,
            volume: 1200,
          ),
        ],
        completedAt: DateTime.now(),
      );
      final container = ProviderContainer(
        overrides: [
          workoutHistoryProvider.overrideWith(
            (ref) => WorkoutHistoryStore(initial: [singleWeekSession]),
          ),
        ],
      );
      addTearDown(container.dispose);

      final c1 = WorkoutSessionController(
        routineName: 'Espalda',
        exercises: [exercise],
      );
      c1.toggleSet(0);
      c1.finish();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: GainsTheme.dark,
            home: WorkoutScreen(
              controller: c1,
              onMinimize: () {},
              onDiscard: () {},
              onSave: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('1 sem'), findsOneWidget);

      // 2. En modo datos vacíos hace fallback limpio a '—'.
      container.read(userSettingsProvider.notifier).setPreviewEmptyData(true);
      await tester.pumpAndSettle();
      expect(find.text('—'), findsOneWidget);
      expect(find.text('1 sem'), findsNothing);

      // 3. Sin ProviderScope también hace fallback limpio a '—'.
      await tester.pumpWidget(
        MaterialApp(
          theme: GainsTheme.light,
          home: WorkoutScreen(
            controller: c1,
            onMinimize: () {},
            onDiscard: () {},
            onSave: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('—'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      c1.dispose();
    },
  );
}
