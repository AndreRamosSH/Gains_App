import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gains/design_system/gains_theme.dart';
import 'package:gains/features/shell/presentation/gains_shell.dart';
import 'package:gains/features/routines/data/routines_store.dart';
import 'package:gains/features/routines/domain/routine_models.dart';

void main() {
  testWidgets('crea rutina curada, configura carga y retoma sesión minimizada', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final items = await tester.runAsync(() async {
      final raw = await rootBundle.loadString('assets/catalog/exercises_es.json');
      return (jsonDecode(raw) as List<dynamic>).map((x) => Exercise.fromJson(x as Map<String, dynamic>)).toList();
    });
    expect(items, hasLength(106));
    await tester.pumpWidget(ProviderScope(overrides: [exerciseCatalogProvider.overrideWith((ref) async => items!)], child: MaterialApp(theme: GainsTheme.light, home: const GainsShell())));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Entrenar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Crear rutina'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Rutina de prueba');
    await tester.tap(find.text('Añadir'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'jalon al pecho');
    await tester.pumpAndSettle();
    expect(find.text('Jalón al pecho en polea'), findsOneWidget);
    await tester.tap(find.text('Jalón al pecho en polea'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Añadir 1 ejercicio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jalón al pecho en polea'));
    await tester.pumpAndSettle();
    final fields = find.descendant(of: find.byType(BottomSheet).last, matching: find.byType(TextField));
    await tester.enterText(fields.at(2), '35');
    await tester.enterText(fields.at(3), '60');
    await tester.tap(find.text('Carga visual'));
    await tester.pumpAndSettle();
    expect(find.text('35.0 kg'), findsWidgets);
    await tester.tap(find.text('Aplicar cambios'));
    await tester.pumpAndSettle();
    expect(find.textContaining('35.0 kg'), findsOneWidget);
    await tester.tap(find.text('Guardar Rutina'));
    await tester.pumpAndSettle();
    expect(find.text('Rutina de prueba'), findsOneWidget);
    await tester.tap(find.text('Rutina de prueba'));
    await tester.pumpAndSettle();
    expect(find.text('EJERCICIOS'), findsOneWidget);
    await tester.tap(find.byType(FilledButton).last);
    await tester.pumpAndSettle();
    expect(find.text('Técnica'), findsOneWidget);
    await tester.tap(find.byTooltip('Minimizar entrenamiento'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Entreno activo'), findsOneWidget);
    await tester.tap(find.textContaining('Entreno activo'));
    await tester.pumpAndSettle();
    expect(find.text('Técnica'), findsOneWidget);
    await tester.tap(find.byTooltip('Terminar entrenamiento'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terminar'));
    await tester.pumpAndSettle();
    expect(find.text('¡Entreno Finalizado!'), findsOneWidget);
    await tester.tap(find.text('Guardar en Historial'));
    await tester.pumpAndSettle();
    expect(find.text('Historial'), findsWidgets);
    expect(find.text('Rutina de prueba'), findsOneWidget);
    await tester.tap(find.byTooltip('Entrenar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rutina de prueba'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Terminar entrenamiento'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terminar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar en Historial'));
    await tester.pumpAndSettle();
    expect(find.text('Rutina de prueba'), findsNWidgets(2));
  });

  testWidgets('selector y filtros conservan ancho móvil en escritorio', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(ProviderScope(
      overrides: [exerciseCatalogProvider.overrideWith((ref) async => <Exercise>[])],
      child: MaterialApp(theme: GainsTheme.light, home: const GainsShell()),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Entrenar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Crear rutina'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Añadir'));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(const ValueKey('exercise-picker-content'))).width, lessThanOrEqualTo(393));
    await tester.tap(find.byTooltip('Filtrar ejercicios'));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(const ValueKey('exercise-filter-content'))).width, lessThanOrEqualTo(353));
  });
}
