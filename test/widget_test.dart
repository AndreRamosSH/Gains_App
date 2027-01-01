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
    await tester.tap(find.text('Sin rutinas'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -250));
    await tester.pumpAndSettle();
    expect(find.text('Aún no tienes rutinas'), findsOneWidget);
    expect(find.text('0/3'), findsOneWidget);
    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entreno minimizado'));
    await tester.pumpAndSettle();
    expect(find.text('Jalón al pecho en polea'), findsOneWidget);
  });

  testWidgets('Home vacío funciona con el tema oscuro', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: GainsTheme.dark, home: const Scaffold(body: HomeScreen(preview: HomePreview.empty))));
    expect(find.text('Crear primera rutina'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
