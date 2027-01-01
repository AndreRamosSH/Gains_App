import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gains/app/gains_app.dart';
import 'package:gains/design_system/gains_theme.dart';
import 'package:gains/features/profile/data/profile_store.dart';
import 'package:gains/features/profile/domain/user_profile.dart';
import 'package:gains/features/shell/presentation/gains_shell.dart';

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
}
