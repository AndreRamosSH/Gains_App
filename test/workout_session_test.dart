import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gains/design_system/gains_theme.dart';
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
}
