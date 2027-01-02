import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gains/design_system/gains_dialogs.dart';
import 'package:gains/design_system/gains_theme.dart';
import 'package:gains/features/history/data/history_store.dart';
import 'package:gains/features/history/presentation/history_formatters.dart';
import 'package:gains/features/history/presentation/history_screen.dart';
import 'package:gains/features/profile/data/profile_store.dart';
import 'package:gains/features/profile/domain/user_profile.dart';
import 'package:gains/features/workout/domain/workout_session.dart';

WorkoutSummary _sampleSession({
  String routineId = 'demo-back',
  String routineName = 'Rutina de Espalda y Bíceps',
  DateTime? completedAt,
  Duration duration = const Duration(minutes: 45),
  double volume = 4250,
  double? personalRecord = 45.0,
  String? personalRecordExerciseName = 'Jalón al pecho en polea',
  String? notes = 'Buena conexión mente-músculo en todas las series.',
}) => WorkoutSummary(
  routineId: routineId,
  routineName: routineName,
  completedAt: completedAt ?? DateTime(2026, 10, 8, 18, 30),
  duration: duration,
  completedSets: 12,
  totalSets: 12,
  volume: volume,
  exercises: const [
    WorkoutSummaryExercise(
      id: 'back/pulldown',
      name: 'Jalón al pecho en polea',
      completedSets: 6,
      volume: 2150,
    ),
    WorkoutSummaryExercise(
      id: 'back/barbell-row',
      name: 'Remo con barra',
      completedSets: 6,
      volume: 2100,
    ),
  ],
  personalRecord: personalRecord,
  personalRecordExerciseName: personalRecordExerciseName,
  notes: notes,
);

Widget _wrapApp({
  required Widget child,
  ThemeMode themeMode = ThemeMode.light,
  ProviderContainer? container,
}) {
  final app = MaterialApp(
    theme: GainsTheme.light,
    darkTheme: GainsTheme.dark,
    themeMode: themeMode,
    home: Scaffold(body: child),
  );
  if (container != null) {
    return UncontrolledProviderScope(container: container, child: app);
  }
  return ProviderScope(child: app);
}

void main() {
  void setViewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  group('history_formatters', () {
    test('formatea fechas, duración, series y badges musculares', () {
      expect(formatHistoryDate(DateTime(2026, 10, 8)), 'Jueves, 8 de octubre');
      expect(
        formatHistoryDateTime(DateTime(2026, 10, 8, 18, 30)),
        'Jueves, 8 de octubre · 18:30',
      );
      expect(formatSessionDuration(const Duration(minutes: 45)), '45 min');
      expect(formatSessionDuration(const Duration(seconds: 30)), '<1 min');
      expect(formatSessionSets(1), '1 serie');
      expect(formatSessionSets(12), '12 series');
      expect(inferSessionBadge(_sampleSession()), 'ESPALDA');
      expect(
        inferSessionBadge(
          _sampleSession(
            routineId: 'demo-cardio',
            routineName: 'Rutina de Cardio',
          ),
        ),
        'CARDIO',
      );
      expect(
        inferSessionBadge(
          _sampleSession(
            routineId: 'demo-legs',
            routineName: 'Pierna Completa',
          ),
        ),
        'PIERNAS',
      );
      expect(
        inferSessionBadge(
          _sampleSession(
            routineId: 'demo-full',
            routineName: 'Rutina de Cuerpo Completo',
          ),
        ),
        'FULL BODY',
      );
    });
  });

  testWidgets('muestra lista con datos demo y header dinámico', (tester) async {
    setViewport(tester, const Size(393, 852));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(workoutHistoryProvider.notifier).loadDemoData();
    final demoSessions = container.read(workoutHistoryProvider);

    await tester.pumpWidget(
      _wrapApp(container: container, child: const HistoryScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Historial'), findsOneWidget);
    expect(
      find.text(formatHistoryHeaderSubtitle(demoSessions)),
      findsOneWidget,
    );
    expect(find.text(demoSessions.first.routineName), findsWidgets);
    expect(find.text('PR'), findsWidgets);
    expect(find.textContaining('kg'), findsWidgets);
    expect(find.textContaining('series'), findsWidgets);
  });

  testWidgets('abre Modal HistoryDetail con resumen, PR y notas', (
    tester,
  ) async {
    setViewport(tester, const Size(393, 852));
    final session = _sampleSession();
    final container = ProviderContainer(
      overrides: [
        workoutHistoryProvider.overrideWith(
          (ref) => WorkoutHistoryStore(initial: [session]),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      _wrapApp(container: container, child: const HistoryScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('OCTUBRE · 1 SESIÓN'), findsOneWidget);
    expect(find.text('Jueves, 8 de octubre'), findsOneWidget);
    expect(find.text('ESPALDA'), findsOneWidget);
    expect(find.text('45 min'), findsOneWidget);
    expect(find.text('4,250 kg'), findsOneWidget);
    expect(find.text('12 series'), findsOneWidget);

    await tester.tap(find.text('Rutina de Espalda y Bíceps'));
    await tester.pumpAndSettle();

    expect(find.text('Jueves, 8 de octubre · 18:30'), findsOneWidget);
    expect(find.text('TIEMPO'), findsOneWidget);
    expect(find.text('VOLUMEN'), findsOneWidget);
    expect(find.text('SERIES'), findsOneWidget);
    expect(find.text('Jalón al pecho en polea'), findsOneWidget);
    expect(find.text('Remo con barra'), findsOneWidget);
    expect(find.text('PR 45 kg'), findsOneWidget);
    expect(find.text('45 kg ★'), findsOneWidget);
    expect(find.text('NOTAS'), findsOneWidget);
    expect(
      find.text('Buena conexión mente-músculo en todas las series.'),
      findsOneWidget,
    );
    expect(find.text('Eliminar registro'), findsOneWidget);

    // Cerrar con botón X
    await tester.tap(find.byTooltip('Cerrar'));
    await tester.pumpAndSettle();
    expect(find.text('TIEMPO'), findsNothing);
  });

  testWidgets('permite cancelar y confirmar la eliminación de una sesión', (
    tester,
  ) async {
    setViewport(tester, const Size(393, 852));
    final session = _sampleSession();
    final container = ProviderContainer(
      overrides: [
        workoutHistoryProvider.overrideWith(
          (ref) => WorkoutHistoryStore(initial: [session]),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      _wrapApp(container: container, child: const HistoryScreen()),
    );
    await tester.pumpAndSettle();

    // Abrir detalle -> intentar eliminar -> cancelar
    await tester.tap(find.text('Rutina de Espalda y Bíceps'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar registro'));
    await tester.pumpAndSettle();

    expect(find.text('Cancelar'), findsOneWidget);
    expect(find.text('Eliminar'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(container.read(workoutHistoryProvider), hasLength(1));

    // Confirmar eliminación
    await tester.tap(find.text('Eliminar registro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();

    expect(container.read(workoutHistoryProvider), isEmpty);
    expect(find.byType(GainsEmptyState), findsOneWidget);
    expect(find.text('Sin sesiones registradas'), findsOneWidget);
  });

  testWidgets(
    'muestra estado vacío con previewEmptyData y ejecuta CTA opcional',
    (tester) async {
      setViewport(tester, const Size(393, 852));
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(userSettingsProvider.notifier).setPreviewEmptyData(true);
      var tapped = false;

      await tester.pumpWidget(
        _wrapApp(
          container: container,
          child: HistoryScreen(onStartTraining: () => tapped = true),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('0 SESIONES'), findsOneWidget);
      expect(find.byType(GainsEmptyState), findsOneWidget);
      expect(find.text('Sin sesiones registradas'), findsOneWidget);
      expect(
        find.text(
          'Completa tu primer entreno para ver aquí tus sesiones y récords.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Ir a entrenar'));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    },
  );

  testWidgets('convierte unidades de volumen y PR entre kg y lb', (
    tester,
  ) async {
    setViewport(tester, const Size(393, 852));
    final session = _sampleSession(volume: 1000, personalRecord: 50);
    final container = ProviderContainer(
      overrides: [
        workoutHistoryProvider.overrideWith(
          (ref) => WorkoutHistoryStore(initial: [session]),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      _wrapApp(container: container, child: const HistoryScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('1,000 kg'), findsOneWidget);

    container.read(userSettingsProvider.notifier).setWeightUnit(WeightUnit.lb);
    await tester.pumpAndSettle();
    expect(find.text(formatVolume(1000, WeightUnit.lb)), findsOneWidget);

    await tester.tap(find.text('Rutina de Espalda y Bíceps'));
    await tester.pumpAndSettle();

    expect(find.text('PR ${formatWeight(50, WeightUnit.lb)}'), findsOneWidget);
    expect(find.text('${formatWeight(50, WeightUnit.lb)} ★'), findsOneWidget);
  });

  testWidgets('renderiza correctamente en modo oscuro y escritorio web', (
    tester,
  ) async {
    setViewport(tester, const Size(1280, 800));
    final longSession = _sampleSession(
      routineName:
          'Rutina de Espalda y Bíceps con Enfoque en Densidad y Control Excéntrico',
    );
    final container = ProviderContainer(
      overrides: [
        workoutHistoryProvider.overrideWith(
          (ref) => WorkoutHistoryStore(initial: [longSession]),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      _wrapApp(
        container: container,
        themeMode: ThemeMode.dark,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 393),
            child: const HistoryScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Historial'), findsOneWidget);
    await tester.tap(find.textContaining('Rutina de Espalda y Bíceps'));
    await tester.pumpAndSettle();

    expect(find.text('Eliminar registro'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'HistoryDetail muestra solo ejercicios con series completadas > 0 (y fallback si todos tienen 0)',
    (tester) async {
      setViewport(tester, const Size(393, 852));
      final partialSession = WorkoutSummary(
        routineId: 'custom-chest',
        routineName: 'Pecho y Tríceps',
        completedAt: DateTime(2027, 1, 2, 18, 0),
        duration: const Duration(minutes: 30),
        completedSets: 3,
        totalSets: 6,
        volume: 1440,
        exercises: const [
          WorkoutSummaryExercise(
            id: 'pectorals/barbell-bench-press',
            name: 'Press de banca con barra',
            completedSets: 3,
            volume: 1440,
          ),
          WorkoutSummaryExercise(
            id: 'triceps/cable-pushdown',
            name: 'Extensión de tríceps en polea',
            completedSets: 0,
            volume: 0,
          ),
        ],
      );
      final zeroSession = WorkoutSummary(
        routineId: 'custom-zero',
        routineName: 'Sesión Exploratoria',
        completedAt: DateTime(2027, 1, 1, 10, 0),
        duration: const Duration(minutes: 5),
        completedSets: 0,
        totalSets: 3,
        volume: 0,
        exercises: const [
          WorkoutSummaryExercise(
            id: 'abs/plank',
            name: 'Plancha abdominal',
            completedSets: 0,
            volume: 0,
          ),
        ],
      );

      final container = ProviderContainer(
        overrides: [
          workoutHistoryProvider.overrideWith(
            (ref) => WorkoutHistoryStore(initial: [partialSession, zeroSession]),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _wrapApp(container: container, child: const HistoryScreen()),
      );
      await tester.pumpAndSettle();

      // Sesión parcial: solo muestra Press de banca (completedSets > 0).
      await tester.tap(find.text('Pecho y Tríceps'));
      await tester.pumpAndSettle();
      expect(find.text('Press de banca con barra'), findsOneWidget);
      expect(find.text('Extensión de tríceps en polea'), findsNothing);
      await tester.tap(find.byTooltip('Cerrar'));
      await tester.pumpAndSettle();

      // Sesión con 0 series en todos los ejercicios: fallback muestra todos.
      await tester.tap(find.text('Sesión Exploratoria'));
      await tester.pumpAndSettle();
      expect(find.text('Plancha abdominal'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
