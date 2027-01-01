import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gains/app/gains_app.dart';
import 'package:gains/design_system/gains_theme.dart';
import 'package:gains/features/profile/data/profile_store.dart';
import 'package:gains/features/profile/domain/user_profile.dart';
import 'package:gains/features/shell/presentation/gains_shell.dart';
import 'package:gains/features/workout/domain/workout_session.dart';
import 'package:gains/features/workout/presentation/workout_screen.dart';

void main() {
  testWidgets('perfil creado se refleja en Inicio y se puede repetir el onboarding', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const ProviderScope(child: GainsApp()));
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Empezar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Omitir'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Lucía');
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Femenino'));
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comenzar a entrenar'));
    await tester.pumpAndSettle();
    expect(find.text('Buenos días, Lucía'), findsOneWidget);
    expect(find.text('3 Días'), findsOneWidget);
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
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();
    expect(find.text('Empezar'), findsOneWidget);
    await tester.tap(find.text('Empezar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Omitir'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Ana');
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Comenzar a entrenar'));
    await tester.pumpAndSettle();
    expect(find.text('Buenos días, Ana'), findsOneWidget);
  });

  testWidgets('shell conecta Progreso, Historial, Ajustes e Inicio con estado compartido', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: GainsTheme.light, home: const GainsShell()),
      ),
    );
    await tester.pumpAndSettle();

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
        overrides: [activeWorkoutProvider.overrideWith((ref) => activeSession)],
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
}
