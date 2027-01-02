import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gains/design_system/gains_splash_logo.dart';
import 'package:gains/design_system/gains_theme.dart';
import 'package:gains/features/onboarding/presentation/onboarding_flow.dart';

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
    final nameField = tester.widget<TextField>(find.byType(TextField));
    expect(nameField.decoration?.hintText, 'Tu nombre');
    expect(find.text('André'), findsNothing);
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
    await tester.tap(find.text('26'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.text('¿Cuál es tu estatura?'), findsOneWidget);
    await tester.tap(find.text('171'));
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
    expect(find.text('0.0 kg respecto a tu peso actual'), findsOneWidget);
    await tester.drag(
      find.byKey(const ValueKey('weight-ruler')),
      const Offset(-40, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.text('¿Cuántos días entrenas por semana?'), findsOneWidget);
    expect(
      find.text('Elige cuántos días entrenarás por semana'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull, reason: 'días');
    // Sin selección previa, el botón final está deshabilitado y no permite avanzar.
    final disabledButton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Comenzar a entrenar'),
    );
    expect(disabledButton.onPressed, isNull);
    await tester.tap(find.text('Comenzar a entrenar'));
    await tester.pumpAndSettle();
    expect(profile, isNull);
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    expect(find.text('3 días por semana'), findsOneWidget);
    await tester.tap(find.text('Comenzar a entrenar'));
    await tester.pumpAndSettle();
    expect(profile?.name, 'Andrea');
    expect(profile?.avatar, 'Femenino');
    expect(profile?.age, 26);
    expect(profile?.heightCm, 171);
    expect(profile!.weightKg, greaterThan(70));
    expect(profile!.targetWeightKg, greaterThan(profile!.weightKg));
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

      // Tour 01: último botón '−' sin margen derecho extra y chips sin tachado.
      await tester.tap(find.text('Empezar'));
      await tester.pumpAndSettle();
      final minusContainer = tester.widget<Container>(
        find.ancestor(of: find.text('−'), matching: find.byType(Container)).first,
      );
      expect(minusContainer.margin, isNull);
      for (final chipLabel in const ['+20', '+10', '+5', '+2.5', '+1.25']) {
        final chipText = tester.widget<Text>(find.text(chipLabel));
        expect(chipText.style?.decoration, TextDecoration.none);
      }

      // Tour 02: fila coherente (45.0 × 10) con SizedBox(width: 8) y sin tachado en celdas.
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
      final kgRect = tester.getRect(find.text('45.0'));
      final repsRect = tester.getRect(find.text('10'));
      expect(find.text('40.0'), findsNothing);
      expect(
        tester.widget<Text>(find.text('45.0')).style?.decoration,
        TextDecoration.none,
      );
      expect(
        tester.widget<Text>(find.text('10')).style?.decoration,
        TextDecoration.none,
      );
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
      await tester.enterText(find.byType(TextField), 'Camila');
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();

      final inactiveGender = tester.widget<Text>(find.text('Femenino'));
      expect(inactiveGender.style?.color, GainsPalette.dark.secondary);

      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      final wheelNeighbor = tester.widget<Text>(find.text('26'));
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
              of: find.text('0.0 kg respecto a tu peso actual'),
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

  test(
    'GainsSplashLogo.buildSheenGradient recorre en diagonal y calibra claro/oscuro',
    () {
      final startLight = GainsSplashLogo.buildSheenGradient(
        progress: 0,
        isDark: false,
        palette: GainsPalette.light,
      );
      final midLight = GainsSplashLogo.buildSheenGradient(
        progress: 0.5,
        isDark: false,
        palette: GainsPalette.light,
      );
      final endLight = GainsSplashLogo.buildSheenGradient(
        progress: 1,
        isDark: false,
        palette: GainsPalette.light,
      );

      final startBegin = startLight.begin as Alignment;
      final midBegin = midLight.begin as Alignment;
      final endBegin = endLight.begin as Alignment;
      expect(startBegin.x, lessThan(midBegin.x));
      expect(midBegin.x, lessThan(endBegin.x));
      expect(startBegin.y, lessThan(midBegin.y));
      expect(midBegin.y, lessThan(endBegin.y));
      expect(startLight.colors.first.a, 0);
      expect(startLight.colors.last.a, 0);
      expect(startLight.colors[2].a, closeTo(0.70, 0.05));

      final midDark = GainsSplashLogo.buildSheenGradient(
        progress: 0.5,
        isDark: true,
        palette: GainsPalette.dark,
      );
      expect(midDark.colors.first.a, 0);
      expect(midDark.colors.last.a, 0);
      expect(
        midDark.colors[1],
        GainsPalette.dark.primary.withValues(alpha: .52),
      );
      expect(midDark.colors[2].a, greaterThan(0.85));
    },
  );

  testWidgets(
    'GainsSplashLogo aplica ShaderMask srcATop en modo claro y oscuro sin fugas',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: GainsTheme.light,
          home: const Scaffold(body: Center(child: GainsSplashLogo())),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final lightMask = tester.widget<ShaderMask>(
        find.byKey(const ValueKey('gains-splash-logo-sheen')),
      );
      expect(lightMask.blendMode, BlendMode.srcATop);
      final lightSvg = tester.widget<SvgPicture>(find.byType(SvgPicture));
      expect(lightSvg.colorFilter, isNull);

      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        MaterialApp(
          theme: GainsTheme.dark,
          home: const Scaffold(body: Center(child: GainsSplashLogo())),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final darkMask = tester.widget<ShaderMask>(
        find.byKey(const ValueKey('gains-splash-logo-sheen')),
      );
      expect(darkMask.blendMode, BlendMode.srcATop);
      final darkSvg = tester.widget<SvgPicture>(find.byType(SvgPicture));
      expect(darkSvg.colorFilter, GainsSplashLogo.darkInvertFilter);

      // Desmontar limpia el AnimationController sin excepciones ni fugas.
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'GainsSplashLogo respeta MediaQuery.disableAnimations sin animación en bucle',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: GainsTheme.light,
          home: const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(body: Center(child: GainsSplashLogo())),
          ),
        ),
      );

      // pumpAndSettle finaliza de inmediato porque no hay AnimationController activo.
      await tester.pumpAndSettle();
      expect(find.byType(SvgPicture), findsOneWidget);
      expect(find.byType(ShaderMask), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Splash muestra GainsSplashLogo y transiciona limpio a Welcome sin dejarlo montado',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: GainsTheme.light,
          home: OnboardingFlow(showSplash: true, onCompleted: (_) {}),
        ),
      );
      await tester.pump(const Duration(milliseconds: 450));
      expect(find.byType(GainsSplashLogo), findsOneWidget);
      expect(find.byType(ShaderMask), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 850));
      await tester.pumpAndSettle();
      expect(find.byType(GainsSplashLogo), findsNothing);
      expect(find.text('Empezar'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
