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

  testWidgets(
    'regresión Grupo A: Tour 01-03 y perfil cumplen contraste oscuro, espaciado y ancho 393',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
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

      // En escritorio, OnboardingFlow se restringe a maxWidth 393 como el resto de la app.
      final shellConstraint = tester
          .widgetList<ConstrainedBox>(find.byType(ConstrainedBox))
          .any((box) => box.constraints.maxWidth == 393);
      expect(shellConstraint, isTrue);

      // Tour 01: último botón '−' sin margen derecho extra.
      await tester.tap(find.text('Empezar'));
      await tester.pumpAndSettle();
      final minusContainer = tester.widget<Container>(
        find.ancestor(of: find.text('−'), matching: find.byType(Container)).first,
      );
      expect(minusContainer.margin, isNull);

      // Tour 02: fila con SizedBox(width: 8) entre hijos y acentos PR con palette.gold.
      await tester.tap(find.text('Siguiente'));
      await tester.pumpAndSettle();
      expect(find.text('Detecta tus récords al instante'), findsOneWidget);

      final prBadge = tester.widget<Text>(find.text('★ NUEVO RÉCORD PERSONAL'));
      expect(prBadge.style?.color, GainsPalette.dark.gold);
      final prWeight = tester.widget<Text>(find.text('45.0 kg'));
      expect(prWeight.style?.color, GainsPalette.dark.gold);

      final recordRow = tester.widget<Row>(
        find.byKey(const ValueKey('tour-record-row')),
      );
      final spacers = recordRow.children
          .whereType<SizedBox>()
          .where((box) => box.width == 8)
          .length;
      expect(spacers, 4);

      final idxRect = tester.getRect(find.text('1'));
      final prevRect = tester.getRect(find.text('40 kg × 10'));
      final kgRect = tester.getRect(find.text('40.0'));
      final repsRect = tester.getRect(find.text('10'));
      expect(prevRect.left, greaterThan(idxRect.right));
      expect(kgRect.left, greaterThan(prevRect.right));
      expect(repsRect.left, greaterThan(kgRect.right));

      // Tour 03: píldora offline sin color claro hardcoded y racha con gold.
      await tester.tap(find.text('Siguiente'));
      await tester.pumpAndSettle();
      final offlinePill = tester.widget<Container>(
        find
            .ancestor(
              of: find.text('100% OFFLINE · SIN CUENTA'),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(
        (offlinePill.decoration as BoxDecoration).color,
        GainsPalette.dark.primary.withValues(alpha: .15),
      );
      final streakText = tester.widget<Text>(find.text('· 4 DÍAS RACHA'));
      expect(streakText.style?.color, GainsPalette.dark.gold);

      // Perfil en modo oscuro: contraste elevado en avatar inactivo, rueda numérica y peso objetivo.
      await tester.tap(find.text('Configurar perfil'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'André');
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();

      final inactiveGender = tester.widget<Text>(find.text('Femenino'));
      expect(inactiveGender.style?.color, GainsPalette.dark.secondary);

      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      final wheelNeighbor = tester.widget<Text>(find.text('24'));
      expect(wheelNeighbor.style?.color, GainsPalette.dark.secondary);

      // Estatura -> Peso actual -> Peso objetivo
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(find.text('¿Cuál es tu peso objetivo?'), findsOneWidget);

      final deltaPill = tester.widget<Container>(
        find
            .ancestor(
              of: find.text('-8.0 kg respecto a tu peso actual'),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(
        (deltaPill.decoration as BoxDecoration).color,
        GainsPalette.dark.primary.withValues(alpha: .15),
      );

      final rulerNeighbor = tester.widget<Text>(find.text('69'));
      expect(rulerNeighbor.style?.color, GainsPalette.dark.secondary);
      expect(tester.takeException(), isNull);
    },
  );
}
