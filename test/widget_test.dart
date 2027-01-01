import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gains/design_system/gains_theme.dart';
import 'package:gains/features/home/presentation/home_screen.dart';
import 'package:gains/features/shell/presentation/gains_shell.dart';

void main() {
  testWidgets('Home muestra perfil y permite elegir variantes', (tester) async {
    await tester.pumpWidget(ProviderScope(child: MaterialApp(
      theme: GainsTheme.light,
      home: const GainsShell(name: 'Sofi', currentWeight: 65, targetWeight: 60, trainingDays: 3),
    )));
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
}
