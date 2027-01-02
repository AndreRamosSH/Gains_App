import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gains/design_system/gains_theme.dart';
import 'package:gains/features/history/data/history_store.dart';
import 'package:gains/features/home/presentation/home_screen.dart';
import 'package:gains/features/profile/data/profile_store.dart';
import 'package:gains/features/profile/domain/user_profile.dart';
import 'package:gains/features/routines/data/routines_store.dart';
import 'package:gains/features/settings/presentation/settings_screen.dart';
import 'package:gains/features/settings/presentation/settings_widgets.dart';
import 'package:gains/features/shell/presentation/gains_shell.dart';
import 'package:hugeicons/hugeicons.dart';

bool _fontsLoaded = false;

Future<void> _loadAppFonts() async {
  if (_fontsLoaded) return;
  final dmSans = FontLoader('DM Sans')
    ..addFont(rootBundle.load('assets/fonts/DMSans-Variable.ttf'));
  final spaceMono = FontLoader('Space Mono')
    ..addFont(rootBundle.load('assets/fonts/SpaceMono-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/SpaceMono-Bold.ttf'));
  await Future.wait([dmSans.load(), spaceMono.load()]);
  _fontsLoaded = true;
}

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

    await _scrollToAndTap(tester, find.text('Venc. Mensualidad'));
    expect(find.text('Venc. Mensualidad'), findsWidgets);
    await tester.enterText(find.byType(TextField), '15 nov');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(container.read(profileProvider)?.membershipExpiry, '15 NOV');
    expect(find.text('15 NOV'), findsOneWidget);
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
    await tester.enterText(find.byType(TextField), '12');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Ingresa una edad entre 13 y 100 años.'), findsOneWidget);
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
    expect(container.read(userSettingsProvider).themeMode, ThemeMode.dark);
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

    await tester.pumpWidget(
      _buildTestApp(
        container: container,
        onReplay: () => replayed = true,
      ),
    );
    await tester.pumpAndSettle();

    // Confirmación Primary — cargar datos demo.
    expect(container.read(routinesProvider), isEmpty);
    expect(container.read(workoutHistoryProvider), isEmpty);
    expect(container.read(bodyWeightLogProvider), isEmpty);

    await _scrollToAndTap(tester, find.text('Cargar datos demo'));
    expect(find.text('¿Cargar datos demo?'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(container.read(routinesProvider), isEmpty);

    await _scrollToAndTap(tester, find.text('Cargar datos demo'));
    await tester.tap(find.text('Cargar'));
    await tester.pumpAndSettle();
    expect(find.text('Datos demo cargados'), findsOneWidget);
    expect(container.read(routinesProvider), hasLength(4));
    expect(container.read(workoutHistoryProvider), hasLength(11));
    expect(container.read(bodyWeightLogProvider), hasLength(8));

    // Esperar a que el SnackBar flotante desaparezca antes de pulsar otras filas.
    await tester.pump(const Duration(seconds: 3));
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

    // Confirmación Danger — restablecer datos (vuelve a estado limpio conservando perfil).
    container.read(userSettingsProvider.notifier).setWeightUnit(WeightUnit.lb);
    container.read(userSettingsProvider.notifier).setThemeMode(ThemeMode.dark);
    await _scrollToAndTap(tester, find.text('Restablecer Datos'));
    expect(find.text('¿Restablecer datos?'), findsOneWidget);
    await tester.tap(find.text('Restablecer'));
    await tester.pumpAndSettle();
    expect(find.text('Datos restablecidos'), findsOneWidget);
    expect(container.read(profileProvider), UserProfile.demo);
    expect(container.read(routinesProvider), isEmpty);
    expect(container.read(workoutHistoryProvider), isEmpty);
    expect(container.read(bodyWeightLogProvider), isEmpty);
    expect(container.read(userSettingsProvider).weightUnit, WeightUnit.kg);
    expect(container.read(userSettingsProvider).themeMode, ThemeMode.light);
    expect(container.read(previewThemeProvider), ThemeMode.light);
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

  testWidgets('alinea chevrons al borde derecho y no trunca etiquetas en 393 px', (
    tester,
  ) async {
    await _loadAppFonts();
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(profileProvider.notifier).setProfile(UserProfile.demo);

    await tester.pumpWidget(_buildTestApp(container: container));
    await tester.pumpAndSettle();

    final profileCardRect = tester.getRect(
      find.byType(SettingsProfileHeaderCard),
    );
    final expectedChevronRight = profileCardRect.right - 17.0;

    Finder chevronInside(Finder containerFinder) => find.descendant(
      of: containerFinder,
      matching: find.byWidgetPredicate(
        (w) => w is HugeIcon && w.icon == HugeIcons.strokeRoundedArrowRight01,
      ),
    );

    final headerChevronRect = tester.getRect(
      chevronInside(find.byType(SettingsProfileHeaderCard)),
    );
    expect(headerChevronRect.right, closeTo(expectedChevronRight, 1.0));

    final currentWeightValue = tester.widget<Text>(find.text('78.0 KG'));
    expect(currentWeightValue.style?.fontFamily, 'Space Mono');
    expect(currentWeightValue.style?.fontSize, 16);
    expect(currentWeightValue.style?.height, closeTo(22 / 16, 0.001));
    expect(currentWeightValue.style?.fontWeight, FontWeight.w700);

    Future<void> verifyRow(String label, {bool expectNoTruncation = true}) async {
      final labelFinder = find.text(label);
      await tester.scrollUntilVisible(
        labelFinder,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      if (expectNoTruncation) {
        final paragraph = tester.renderObject<RenderParagraph>(labelFinder);
        expect(
          paragraph.didExceedMaxLines,
          isFalse,
          reason: 'La etiqueta "$label" no debe truncarse en 393 px',
        );
      }

      final rowFinder = find.ancestor(
        of: labelFinder,
        matching: find.byType(SettingsRow),
      );
      final chevronRect = tester.getRect(chevronInside(rowFinder));
      expect(
        chevronRect.right,
        closeTo(expectedChevronRight, 1.0),
        reason: 'El chevron de "$label" debe alinearse al borde derecho',
      );
    }

    for (final label in const [
      'Nombre',
      'Peso Actual',
      'Peso Objetivo',
      'Días de Entrenamiento',
      'Venc. Mensualidad',
      'Descanso por Defecto',
      'Unidad de Carga',
      'Idioma',
      'Repetir guía interactiva',
      'Volver a ver la bienvenida',
      'Github',
      'Cargar datos demo',
      'Limpiar historial',
      'Restablecer Datos',
    ]) {
      await verifyRow(label);
    }

    await tester.scrollUntilVisible(
      find.text('Estado de Inicio'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final previewHeading = tester.widget<Text>(find.text('Estado de Inicio'));
    expect(previewHeading.style?.fontSize, 16);
    expect(previewHeading.style?.height, closeTo(22 / 16, 0.001));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'usa UserProfile.empty sin datos demo si profile es null, formatea 1 DÍA/SEM y valida historial vacío',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(_buildTestApp(container: container));
      await tester.pumpAndSettle();

      expect(find.text('André'), findsNothing);
      expect(find.text('28 OCT'), findsNothing);
      expect(find.text('Tu perfil'), findsOneWidget);
      expect(find.text('Sin definir'), findsOneWidget);

      // Singular '1 DÍA/SEM' en el badge del header.
      container
          .read(profileProvider.notifier)
          .setProfile(UserProfile.empty.copyWith(name: 'Camila', trainingDays: 1));
      await tester.pumpAndSettle();
      expect(find.text('META 70.0 KG · 1 DÍA/SEM'), findsOneWidget);

      // Limpiar historial con 0 sesiones muestra SnackBar sin abrir diálogo.
      await _scrollToAndTap(tester, find.text('Limpiar historial'));
      expect(find.text('El historial ya está vacío'), findsOneWidget);
      expect(find.text('¿Limpiar historial?'), findsNothing);

      // Repetir guía interactiva reinicia el tour y cambia a tab Inicio (0).
      container.read(selectedTabProvider.notifier).state = 4;
      await container.read(userSettingsProvider.notifier).markAllCoachmarksSeen();
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView), const Offset(0, 600));
      await tester.pumpAndSettle();
      await _scrollToAndTap(tester, find.text('Repetir guía interactiva'));
      expect(find.text('Guía interactiva reiniciada'), findsOneWidget);
      expect(container.read(selectedTabProvider), 0);
      final settings = container.read(userSettingsProvider);
      expect(settings.homeCoachmarkSeen, isFalse);
      expect(settings.coachmarkSeen, isFalse);
      expect(settings.progressCoachmarkSeen, isFalse);
      expect(tester.takeException(), isNull);
    },
  );
}
