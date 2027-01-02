import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:gains/design_system/gains_theme.dart';
import 'package:gains/features/home/presentation/home_screen.dart';
import 'package:gains/features/shell/presentation/gains_shell.dart';

Future<void> _dismissHomeCoachmarkIfPresent(WidgetTester tester) async {
  final skip = find.byKey(const ValueKey('home-coachmark-skip'));
  if (skip.evaluate().isNotEmpty) {
    await tester.tap(skip);
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('Home muestra perfil y permite elegir variantes', (tester) async {
    await tester.pumpWidget(ProviderScope(child: MaterialApp(
      theme: GainsTheme.light,
      home: const GainsShell(name: 'Sofi', currentWeight: 65, targetWeight: 60, trainingDays: 3),
    )));
    await tester.pumpAndSettle();
    await _dismissHomeCoachmarkIfPresent(tester);
    expect(find.text('Buenos días, Sofi'), findsOneWidget);
    expect(find.text('65.0 kg'), findsOneWidget);
    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pumpAndSettle();
    final emptyChip = find.text('Sin rutinas');
    await tester.scrollUntilVisible(
      emptyChip,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(emptyChip);
    await tester.pumpAndSettle();
    await tester.tap(emptyChip);
    await tester.pumpAndSettle();
    final viewHome1 = find.text('Ver Inicio');
    await tester.ensureVisible(viewHome1);
    await tester.pumpAndSettle();
    await tester.tap(viewHome1);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -250));
    await tester.pumpAndSettle();
    expect(find.text('Aún no tienes rutinas'), findsOneWidget);
    expect(find.text('0/3'), findsOneWidget);
    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pumpAndSettle();
    final minimizedChip = find.text('Entreno minimizado');
    await tester.scrollUntilVisible(
      minimizedChip,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(minimizedChip);
    await tester.pumpAndSettle();
    await tester.tap(minimizedChip);
    await tester.pumpAndSettle();
    final viewHome2 = find.text('Ver Inicio');
    await tester.ensureVisible(viewHome2);
    await tester.pumpAndSettle();
    await tester.tap(viewHome2);
    await tester.pumpAndSettle();
    expect(find.text('Jalón al pecho en polea'), findsOneWidget);
  });

  testWidgets('Home vacío funciona con el tema oscuro', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: GainsTheme.dark, home: const Scaffold(body: HomeScreen(preview: HomePreview.empty))));
    expect(find.text('Crear primera rutina'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home trunca con ellipsis el saludo para nombres largos', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const longName = 'Alejandro Maximiliano Domínguez Villalobos Santamaría';
    await tester.pumpWidget(
      MaterialApp(
        theme: GainsTheme.light,
        home: const Scaffold(body: HomeScreen(name: longName)),
      ),
    );
    await tester.pumpAndSettle();

    final greeting = tester.widget<Text>(find.text('Buenos días, $longName'));
    expect(greeting.maxLines, 2);
    expect(greeting.overflow, TextOverflow.ellipsis);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Home usa fecha real en español, saludo neutro, icono Award en PR vacío, meta alcanzada y tarjetas KPI pulsables',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      expect(formatHomeDate(DateTime(2027, 1, 2)), 'SÁBADO, 2 DE ENERO');
      expect(formatHomeDate(DateTime(2026, 3, 18)), 'MIÉRCOLES, 18 DE MARZO');

      var weightTapped = 0;
      var attendanceTapped = 0;
      var recordsTapped = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: GainsTheme.light,
          home: Scaffold(
            body: HomeScreen(
              currentWeight: 70.0,
              targetWeight: 70.0,
              trainingDays: 5,
              routines: const [],
              now: DateTime(2027, 1, 2),
              onTapWeight: () => weightTapped++,
              onTapAttendance: () => attendanceTapped++,
              onTapRecords: () => recordsTapped++,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Saludo neutro sin 'André' y fecha real en español mayúsculas.
      expect(find.text('Buenos días'), findsOneWidget);
      expect(find.textContaining('André'), findsNothing);
      expect(find.text('SÁBADO, 2 DE ENERO'), findsOneWidget);
      expect(find.text('JUEVES, 8 DE OCTUBRE'), findsNothing);

      // Asistencia por defecto en 0 y subtítulo consistente.
      expect(find.text('0/5'), findsOneWidget);
      expect(find.text('Meta: 5 días'), findsOneWidget);

      // Meta de peso alcanzada cuando currentWeight == targetWeight.
      expect(find.text('¡Meta alcanzada!'), findsOneWidget);
      expect(find.text('En Proceso'), findsNothing);

      // Lista vacía de rutinas muestra estado vacío (sin tarjetas demo hardcoded).
      expect(find.text('Aún no tienes rutinas'), findsOneWidget);
      expect(find.text('Rutina de Espalda y Bíceps'), findsNothing);

      // Tarjeta PR en estado vacío usa icono Award01 (no WeightScale repetido).
      final hugeIcons = tester
          .widgetList<HugeIcon>(find.byType(HugeIcon))
          .map((w) => w.icon)
          .toList();
      expect(
        hugeIcons.where((i) => i == HugeIcons.strokeRoundedAward01).length,
        1,
      );
      expect(
        hugeIcons
            .where((i) => i == HugeIcons.strokeRoundedWeightScale)
            .length,
        1,
      );

      // Tarjetas KPI disparan sus callbacks opcionales.
      await tester.tap(find.text('Peso Actual'));
      await tester.tap(find.text('Peso Objetivo'));
      await tester.tap(find.text('Asistencia'));
      await tester.tap(find.text('Récords (PR)'));
      await tester.pumpAndSettle();

      expect(weightTapped, 2);
      expect(attendanceTapped, 1);
      expect(recordsTapped, 1);
    },
  );
}
