import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
      // Empatar previousWeight (40 == 40) no cuenta como nuevo PR.
      expect(c.summary.personalRecord, isNull);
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
      final settings = container.read(userSettingsProvider);
      expect(settings.homeCoachmarkSeen, isTrue);
      expect(settings.coachmarkSeen, isTrue);
      expect(settings.progressCoachmarkSeen, isTrue);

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

  test(
    'removeSet/insertSet preservan IDs estables, aplican guardia de 1 serie y desmarcan serie al invalidar entrada',
    () {
      final c = WorkoutSessionController(
        routineName: 'Espalda',
        exercises: [
          const WorkoutExercise(
            id: 'bench',
            name: 'Press de banca',
            muscle: 'Pecho',
            equipment: 'Barra',
            sets: 3,
            reps: 10,
            weight: 60,
          ),
        ],
      );
      addTearDown(c.dispose);

      final ids = c.current.sets.map((s) => s.id).toSet();
      expect(ids, hasLength(3));

      c.editSet(0, weight: 60, reps: 10);
      c.editSet(1, weight: 70, reps: 8);
      c.editSet(2, weight: 80, reps: 6);

      // Invalidar peso o reps de una serie completada la desmarca.
      expect(c.toggleSet(0, autoStartRest: false), isTrue);
      expect(c.current.sets[0].completed, isTrue);
      c.editWeightInput(0, '');
      expect(c.current.sets[0].weightValid, isFalse);
      expect(c.current.sets[0].completed, isFalse);

      c.editWeightInput(0, '60');
      expect(c.toggleSet(0, autoStartRest: false), isTrue);
      c.editRepsInput(0, '0');
      expect(c.current.sets[0].repsValid, isFalse);
      expect(c.current.sets[0].completed, isFalse);

      // Eliminar serie intermedia actualiza stateRevision y conserva las demás.
      final revBefore = c.stateRevision;
      final removed = c.current.sets[1];
      expect(c.removeSet(-1), isFalse);
      expect(c.removeSet(99), isFalse);
      expect(c.removeSet(1), isTrue);
      expect(c.stateRevision, revBefore + 1);
      expect(c.current.sets, hasLength(2));
      expect(c.current.sets.map((s) => s.weight).toList(), [60, 80]);

      // insertSet restaura la serie eliminada sin duplicar.
      c.insertSet(1, removed);
      expect(c.current.sets, hasLength(3));
      expect(c.current.sets[1].id, removed.id);
      expect(c.current.sets[1].weight, 70);
      c.insertSet(1, removed);
      expect(c.current.sets, hasLength(3));

      // Guardia de mínimo 1 serie.
      expect(c.removeSet(2), isTrue);
      expect(c.removeSet(1), isTrue);
      expect(c.current.sets, hasLength(1));
      expect(c.removeSet(0), isFalse);
      expect(c.current.sets, hasLength(1));
    },
  );

  test(
    'cálculo de PR exige > estricto con previousWeight y registra PR inicial cuando previousWeight es null',
    () {
      // 1. previousWeight != null: empate no cuenta, superar sí cuenta.
      final withPrev = WorkoutSessionController(
        routineName: 'Pecho',
        exercises: [
          const WorkoutExercise(
            id: 'bench',
            name: 'Press de banca',
            muscle: 'Pecho',
            equipment: 'Barra',
            sets: 2,
            reps: 8,
            weight: 80,
            previousWeight: 80,
          ),
        ],
      );
      addTearDown(withPrev.dispose);
      withPrev.toggleSet(0, autoStartRest: false);
      expect(withPrev.summary.personalRecord, isNull);

      withPrev.editSet(1, weight: 82.5);
      withPrev.toggleSet(1, autoStartRest: false);
      expect(withPrev.summary.personalRecord, 82.5);
      expect(withPrev.summary.personalRecordExerciseName, 'Press de banca');

      // 2. previousWeight == null: peso 0 no genera PR, mayor peso > 0 sí.
      final withoutPrev = WorkoutSessionController(
        routineName: 'Propia',
        exercises: [
          const WorkoutExercise(
            id: 'custom-bench',
            name: 'Press propio',
            muscle: 'Pecho',
            equipment: 'Barra',
            sets: 3,
            reps: 8,
            weight: 0,
            previousWeight: null,
          ),
        ],
      );
      addTearDown(withoutPrev.dispose);
      withoutPrev.toggleSet(0, autoStartRest: false);
      expect(withoutPrev.summary.personalRecord, isNull);

      withoutPrev.editSet(1, weight: 60);
      withoutPrev.toggleSet(1, autoStartRest: false);
      withoutPrev.editSet(2, weight: 75);
      withoutPrev.toggleSet(2, autoStartRest: false);
      expect(withoutPrev.summary.personalRecord, 75);
      expect(withoutPrev.summary.personalRecordExerciseName, 'Press propio');
    },
  );

  testWidgets(
    'eliminar serie intermedia no recicla TextFormField, soporta Deshacer y respeta guardia de 1 serie en 320/393 px',
    (tester) async {
      for (final size in const [Size(320, 568), Size(393, 852)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        final c = WorkoutSessionController(
          routineName: 'Pecho',
          exercises: [
            const WorkoutExercise(
              id: 'bench',
              name: 'Press de banca',
              muscle: 'Pecho',
              equipment: 'Barra',
              sets: 3,
              reps: 10,
              weight: 40,
            ),
          ],
        );
        c.editSet(0, weight: 40, reps: 10);
        c.editSet(1, weight: 50, reps: 8);
        c.editSet(2, weight: 60, reps: 6);

        await tester.pumpWidget(
          MaterialApp(
            theme: GainsTheme.light,
            home: WorkoutScreen(
              controller: c,
              onMinimize: () {},
              onDiscard: () {},
              onSave: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'initial size=$size');

        // Eliminar serie intermedia (índice 1: 50.0 × 8).
        final removeMiddle = find.byKey(const ValueKey('remove-set-1'));
        await tester.scrollUntilVisible(
          removeMiddle,
          120,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(removeMiddle);
        await tester.pumpAndSettle();

        expect(c.current.sets, hasLength(2));
        final fieldsAfterDelete = tester
            .widgetList<TextFormField>(find.byType(TextFormField))
            .map((f) => f.initialValue)
            .toList();
        expect(fieldsAfterDelete, ['40.0', '10', '60.0', '6']);
        expect(find.text('Serie 2 eliminada'), findsOneWidget);
        expect(find.text('Deshacer'), findsOneWidget);

        // Deshacer restaura la serie 50.0 × 8 en su posición original.
        await tester.tap(find.text('Deshacer'));
        await tester.pumpAndSettle();
        expect(c.current.sets, hasLength(3));
        final fieldsAfterUndo = tester
            .widgetList<TextFormField>(find.byType(TextFormField))
            .map((f) => f.initialValue)
            .toList();
        expect(fieldsAfterUndo, ['40.0', '10', '50.0', '8', '60.0', '6']);

        // Eliminar hasta quedar con 1 serie oculta el botón eliminar.
        await tester.tap(find.byKey(const ValueKey('remove-set-2')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('remove-set-1')));
        await tester.pumpAndSettle();
        expect(c.current.sets, hasLength(1));
        expect(find.byKey(const ValueKey('remove-set-0')), findsNothing);
        expect(tester.takeException(), isNull, reason: 'final size=$size');

        await tester.pumpWidget(const SizedBox.shrink());
        c.dispose();
      }
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  testWidgets(
    'REPS bloquea decimales (allowDecimal: false) mientras peso sí acepta decimales',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final c = WorkoutSessionController(
        routineName: 'Pecho',
        exercises: [
          const WorkoutExercise(
            id: 'bench',
            name: 'Press de banca',
            muscle: 'Pecho',
            equipment: 'Barra',
            sets: 1,
            reps: 10,
            weight: 60,
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: GainsTheme.light,
          home: WorkoutScreen(
            controller: c,
            onMinimize: () {},
            onDiscard: () {},
            onSave: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      final weightField = fields.at(0);
      final repsField = fields.at(1);

      // Peso acepta decimal.
      await tester.ensureVisible(weightField);
      await tester.enterText(weightField, '82.5');
      await tester.pump();
      expect(c.current.sets.first.weight, 82.5);

      // REPS filtra puntos y comas y usa teclado entero.
      final repsEditable = tester.widget<EditableText>(
        find.descendant(of: repsField, matching: find.byType(EditableText)),
      );
      expect(repsEditable.keyboardType, TextInputType.number);
      await tester.enterText(repsField, '12.5');
      await tester.pump();
      expect(repsEditable.controller.text, '125');
      expect(c.current.sets.first.reps, 125);
      expect(c.current.sets.first.repsValid, isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      c.dispose();
    },
  );

  testWidgets(
    'GainsLoadGraphic formatea 31.25 kg por lado sin redondear a 31.3 y limpia enteros',
    (tester) async {
      Future<void> pumpBarbell(double kg) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: GainsTheme.light,
            home: Scaffold(
              body: Center(
                child: GainsLoadGraphic(
                  equipment: 'Barra',
                  weight: kg,
                  unit: WeightUnit.kg,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await pumpBarbell(82.5);
      expect(find.text('31.25 kg por lado'), findsOneWidget);
      expect(find.text('31.3 kg por lado'), findsNothing);

      await pumpBarbell(40);
      expect(find.text('10 kg por lado'), findsOneWidget);

      await pumpBarbell(45);
      expect(find.text('12.5 kg por lado'), findsOneWidget);
    },
  );

  testWidgets(
    'modal de descanso muestra Minimizar sin truncar en 393 px y diálogo de finalizar distingue sesión completa',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final c = WorkoutSessionController(
        routineName: 'Espalda',
        exercises: [
          const WorkoutExercise(
            id: 'lats/cable-pulldown',
            name: 'Jalón al pecho',
            muscle: 'Espalda',
            equipment: 'Polea',
            sets: 1,
            reps: 10,
            weight: 45,
            previousWeight: 40,
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: GainsTheme.light,
          home: WorkoutScreen(
            controller: c,
            onMinimize: () {},
            onDiscard: () {},
            onSave: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Al completar la única serie se abre el descanso.
      await tester.ensureVisible(find.byTooltip('Completar serie 1'));
      await tester.tap(find.byTooltip('Completar serie 1'));
      await tester.pumpAndSettle();

      final minimizeButtonRect = tester.getRect(
        find.ancestor(
          of: find.text('Minimizar'),
          matching: find.byType(InkWell),
        ),
      );
      final minimizeParagraph = tester.renderObject<RenderParagraph>(
        find.text('Minimizar'),
      );
      final skipParagraph = tester.renderObject<RenderParagraph>(
        find.text('Omitir descanso'),
      );
      // Con 393 px, el botón Minimizar tiene >= 115 px (antes ~96 px truncaba).
      expect(minimizeButtonRect.width, greaterThanOrEqualTo(115));
      expect(minimizeParagraph.didExceedMaxLines, isFalse);
      expect(skipParagraph.didExceedMaxLines, isFalse);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Omitir descanso'));
      await tester.pumpAndSettle();

      // Con todas las series completadas, el diálogo muestra copy positivo '¿Finalizar entrenamiento?'.
      await tester.tap(find.text('Finalizar entrenamiento'));
      await tester.pumpAndSettle();
      expect(find.text('¿Finalizar entrenamiento?'), findsOneWidget);
      expect(find.text('Finalizar'), findsOneWidget);
      expect(find.text('¿Terminar entrenamiento antes?'), findsNothing);

      await tester.tap(find.text('Finalizar'));
      await tester.pumpAndSettle();
      expect(find.text('¡Entreno Finalizado!'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      c.dispose();
    },
  );

  testWidgets(
    'resumen intercepta Atrás con PopScope, bloquea guardar con 0 series, muestra <1 min y racha mínima 1 sem',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // 1. Sesión vacía (0 series completadas): bloquea Guardar, muestra <1 min y PopScope abre descarte.
      var now = DateTime(2027, 1, 2, 10, 0, 0);
      final emptyController = WorkoutSessionController(
        routineName: 'Vacía',
        exercises: [exercise],
        now: () => now,
      );
      now = now.add(const Duration(seconds: 25));
      emptyController.finish();

      WorkoutSummary? saved;
      var discarded = false;
      final navKey = GlobalKey<NavigatorState>();

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navKey,
          theme: GainsTheme.light,
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (routeContext) => WorkoutScreen(
                      controller: emptyController,
                      onMinimize: () => Navigator.pop(routeContext),
                      onSave: (summary) {
                        saved = summary;
                        Navigator.pop(routeContext);
                      },
                      onDiscard: () {
                        discarded = true;
                        Navigator.pop(routeContext);
                      },
                    ),
                  ),
                );
              },
              child: const Text('Abrir'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();

      expect(find.text('<1 min'), findsOneWidget);
      expect(find.text('0 min'), findsNothing);
      expect(
        find.text('Completa al menos una serie para guardar'),
        findsOneWidget,
      );

      // Tocar Guardar en Historial no guarda sesiones vacías.
      await tester.tap(find.text('Guardar en Historial'));
      await tester.pumpAndSettle();
      expect(saved, isNull);
      expect(find.text('¡Entreno Finalizado!'), findsOneWidget);

      // Pulsar Atrás (maybePop) no cierra silenciosamente: abre diálogo de descarte.
      await navKey.currentState!.maybePop();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('workout-discard-dialog')),
        findsOneWidget,
      );
      expect(find.text('¿Descartar entrenamiento?'), findsOneWidget);
      expect(discarded, isFalse);

      await tester.tap(find.text('Descartar'));
      await tester.pumpAndSettle();
      expect(discarded, isTrue);
      expect(find.text('Abrir'), findsOneWidget);

      emptyController.dispose();

      // 2. Primera sesión real con 1 serie completada en historial vacío muestra racha mínima '1 sem'.
      final container = ProviderContainer(
        overrides: [
          workoutHistoryProvider.overrideWith(
            (ref) => WorkoutHistoryStore(initial: const []),
          ),
        ],
      );
      addTearDown(container.dispose);

      final firstReal = WorkoutSessionController(
        routineName: 'Primera sesión',
        exercises: [exercise],
        now: () => now,
      );
      firstReal.toggleSet(0, autoStartRest: false);
      now = now.add(const Duration(seconds: 30));
      firstReal.finish();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: GainsTheme.dark,
            home: WorkoutScreen(
              controller: firstReal,
              onMinimize: () {},
              onDiscard: () {},
              onSave: (summary) => saved = summary,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('<1 min'), findsOneWidget);
      expect(find.text('1 sem'), findsOneWidget);
      expect(
        find.text('Completa al menos una serie para guardar'),
        findsNothing,
      );
      await tester.tap(find.text('Guardar en Historial'));
      await tester.pumpAndSettle();
      expect(saved?.completedSets, 1);

      await tester.pumpWidget(const SizedBox.shrink());
      firstReal.dispose();
    },
  );
}
