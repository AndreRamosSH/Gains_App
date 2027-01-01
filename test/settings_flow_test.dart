import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gains/design_system/gains_theme.dart';
import 'package:gains/features/history/data/history_store.dart';
import 'package:gains/features/home/presentation/home_screen.dart';
import 'package:gains/features/profile/data/profile_store.dart';
import 'package:gains/features/profile/domain/user_profile.dart';
import 'package:gains/features/settings/presentation/settings_screen.dart';
import 'package:gains/features/shell/presentation/gains_shell.dart'
    hide workoutHistoryProvider;

Widget _buildTestApp({
  required ProviderContainer container,
  VoidCallback? onReplay,
  VoidCallback? onOpenHomePreview,
}) => UncontrolledProviderScope(
  container: container,
  child: Consumer(
    builder: (context, ref, _) => MaterialApp(
      theme: GainsTheme.light,
      darkTheme: GainsTheme.dark,
      themeMode: ref.watch(previewThemeProvider),
      home: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 393),
            child: SettingsScreen(
              onReplay: onReplay,
              onOpenHomePreview: onOpenHomePreview,
            ),
          ),
        ),
      ),
    ),
  ),
);

Future<void> _scrollToAndTap(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    250,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('muestra perfil y secciones de Ajustes sin desbordamientos', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(profileProvider.notifier).setProfile(UserProfile.demo);

    await tester.pumpWidget(_buildTestApp(container: container));
    await tester.pumpAndSettle();

    expect(find.text('Ajustes'), findsOneWidget);
    expect(find.text('PERSONALIZA TU EXPERIENCIA'), findsOneWidget);
    expect(find.text('META 70.0 KG · 4 DÍAS/SEM'), findsOneWidget);
    expect(find.text('MI PERFIL'), findsOneWidget);
    expect(find.text('78.0 KG'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('edita nombre y peso actual actualizando perfil y pesajes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(profileProvider.notifier).setProfile(UserProfile.demo);

    await tester.pumpWidget(_buildTestApp(container: container));
    await tester.pumpAndSettle();

    await _scrollToAndTap(tester, find.text('Nombre'));
    expect(find.text('Editar Nombre'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Valeria');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(container.read(profileProvider)?.name, 'Valeria');
    expect(find.text('Valeria'), findsWidgets);

    await _scrollToAndTap(tester, find.text('Peso Actual'));
    expect(find.text('Editar Peso Actual'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '76,5');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(container.read(profileProvider)?.weightKg, 76.5);
    expect(
      container.read(bodyWeightLogProvider).any((e) => e.weightKg == 76.5),
      isTrue,
    );
    expect(find.text('76.5 KG'), findsOneWidget);
  });

  testWidgets('cambia sexo y valida entrada en QuickEditSetting', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(profileProvider.notifier).setProfile(UserProfile.demo);

    await tester.pumpWidget(_buildTestApp(container: container));
    await tester.pumpAndSettle();

    await _scrollToAndTap(tester, find.text('Sexo'));
    await tester.tap(find.text('Femenino'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(container.read(profileProvider)?.avatar, 'Femenino');

    await _scrollToAndTap(tester, find.text('Edad'));
    await tester.enterText(find.byType(TextField), '5');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Ingresa una edad entre 10 y 100 años.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '25');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(container.read(profileProvider)?.age, 25);
  });

  testWidgets('cambia unidad de carga kg a lb y actualiza valores mostrados', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(profileProvider.notifier).setProfile(UserProfile.demo);

    await tester.pumpWidget(_buildTestApp(container: container));
    await tester.pumpAndSettle();

    await _scrollToAndTap(tester, find.text('Unidad de Carga'));
    expect(find.text('Libras'), findsOneWidget);
    await tester.tap(find.text('Libras'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(container.read(userSettingsProvider).weightUnit, WeightUnit.lb);
    expect(find.text('LB'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, 1200));
    await tester.pumpAndSettle();
    expect(find.text('172.0 LB'), findsOneWidget);
    expect(find.text('154.3 LB'), findsOneWidget);
    expect(find.text('META 154.3 LB · 4 DÍAS/SEM'), findsOneWidget);
  });

  testWidgets('edita descanso por defecto usando preset rápido', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(_buildTestApp(container: container));
    await tester.pumpAndSettle();

    await _scrollToAndTap(tester, find.text('Descanso por Defecto'));
    expect(find.text('02:00'), findsOneWidget);
    await tester.tap(find.text('02:00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(container.read(userSettingsProvider).restTimerSeconds, 120);
    expect(find.text('02:00 min'), findsOneWidget);
  });

  testWidgets('alterna tema oscuro, estado de Inicio y modo datos vacíos', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(profileProvider.notifier).setProfile(UserProfile.demo);

    await tester.pumpWidget(_buildTestApp(container: container));
    await tester.pumpAndSettle();

    await _scrollToAndTap(tester, find.text('Temas'));
    expect(container.read(previewThemeProvider), ThemeMode.dark);
    expect(tester.takeException(), isNull);

    await _scrollToAndTap(tester, find.text('Entreno minimizado'));
    expect(
      container.read(homePreviewProvider),
      HomePreview.workoutMinimized,
    );

    await _scrollToAndTap(tester, find.text('Datos vacíos'));
    expect(container.read(userSettingsProvider).previewEmptyData, isTrue);
  });

  testWidgets('confirmaciones primary y danger para bienvenida y datos', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    var replayed = false;
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(profileProvider.notifier).setProfile(UserProfile.demo);
    final demoCount = container.read(workoutHistoryProvider).length;
    expect(demoCount, greaterThan(0));

    await tester.pumpWidget(
      _buildTestApp(
        container: container,
        onReplay: () => replayed = true,
      ),
    );
    await tester.pumpAndSettle();

    // Confirmación Primary — cancelar no dispara replay.
    await _scrollToAndTap(tester, find.text('Volver a ver la bienvenida'));
    expect(find.text('¿Repetir la bienvenida?'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(replayed, isFalse);

    // Confirmación Primary — aceptar dispara replay.
    await _scrollToAndTap(tester, find.text('Volver a ver la bienvenida'));
    await tester.tap(find.text('Repetir'));
    await tester.pumpAndSettle();
    expect(replayed, isTrue);

    // Confirmación Danger — limpiar historial.
    await _scrollToAndTap(tester, find.text('Limpiar historial'));
    expect(find.text('¿Limpiar historial?'), findsOneWidget);
    await tester.tap(find.text('Limpiar'));
    await tester.pumpAndSettle();
    expect(container.read(workoutHistoryProvider), isEmpty);

    // Esperar a que el SnackBar flotante desaparezca antes de pulsar la fila inferior.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // Confirmación Danger — restablecer datos demo.
    container.read(userSettingsProvider.notifier).setWeightUnit(WeightUnit.lb);
    await _scrollToAndTap(tester, find.text('Restablecer Datos'));
    expect(find.text('¿Restablecer datos demo?'), findsOneWidget);
    await tester.tap(find.text('Restablecer'));
    await tester.pumpAndSettle();
    expect(container.read(workoutHistoryProvider).length, demoCount);
    expect(container.read(userSettingsProvider).weightUnit, WeightUnit.kg);
  });

  testWidgets('renderiza QuickEditSetting cómodamente como diálogo en escritorio', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(profileProvider.notifier).setProfile(UserProfile.demo);

    await tester.pumpWidget(_buildTestApp(container: container));
    await tester.pumpAndSettle();

    await _scrollToAndTap(tester, find.text('Peso Objetivo'));
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Editar Peso Objetivo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
