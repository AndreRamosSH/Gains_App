import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gains/features/onboarding/presentation/onboarding_flow.dart';
import 'package:gains/design_system/gains_theme.dart';

void main() {
  testWidgets('recorre el perfil, valida el nombre y devuelve los datos', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    OnboardingProfile? profile;
    await tester.pumpWidget(
      MaterialApp(
        home: OnboardingFlow(
          showSplash: false,
          onCompleted: (value) => profile = value,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'welcome');
    await tester.tap(find.text('Empezar'));
    await tester.pumpAndSettle();
    expect(find.text('Visualiza cada kilo en vivo'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'tour');
    await tester.tap(find.text('Omitir'));
    await tester.pumpAndSettle();
    expect(find.text('¿Cómo te llamamos?'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'nombre');
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.text('Escribe tu nombre para continuar'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Andrea');
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.text('Elige tu avatar'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'avatar');
    await tester.tap(find.text('Femenino'));
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.text('¿Cuántos años tienes?'), findsOneWidget);
    await tester.tap(find.text('24'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.text('¿Cuál es tu estatura?'), findsOneWidget);
    await tester.tap(find.text('177'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.text('¿Cuál es tu peso actual?'), findsOneWidget);
    await tester.drag(
      find.byKey(const ValueKey('weight-ruler')),
      const Offset(-40, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.text('¿Cuál es tu peso objetivo?'), findsOneWidget);
    await tester.drag(
      find.byKey(const ValueKey('weight-ruler')),
      const Offset(-40, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.text('¿Cuántos días entrenas por semana?'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'días');
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comenzar a entrenar'));
    await tester.pumpAndSettle();
    expect(profile?.name, 'Andrea');
    expect(profile?.avatar, 'Femenino');
    expect(profile?.age, 24);
    expect(profile?.heightCm, 177);
    expect(profile!.weightKg, greaterThan(78));
    expect(profile!.targetWeightKg, greaterThan(70));
    expect(profile?.trainingDays, 3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el tour respeta el tema oscuro y una pantalla pequeña', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: GainsTheme.dark,
        home: OnboardingFlow(showSplash: false, onCompleted: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      GainsPalette.dark.background,
    );
    await tester.tap(find.text('Empezar'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'tour 1');
    await tester.ensureVisible(find.text('Siguiente'));
    await tester.tap(find.text('Siguiente'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'tour 2');
    await tester.ensureVisible(find.text('Siguiente'));
    await tester.tap(find.text('Siguiente'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'tour 3');
    expect(find.text('100% offline, siempre listo'), findsOneWidget);
  });
}
