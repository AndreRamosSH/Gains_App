import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:gains/design_system/gains_dialogs.dart';
import 'package:gains/design_system/gains_theme.dart';
import 'package:gains/features/profile/data/profile_store.dart';
import 'package:gains/features/profile/domain/user_profile.dart';
import 'package:gains/features/shell/presentation/gains_shell.dart';
import 'package:gains/features/routines/data/routines_store.dart';
import 'package:gains/features/routines/domain/routine_models.dart';
import 'package:gains/features/routines/presentation/configure_exercise.dart';
import 'package:gains/features/routines/presentation/exercise_picker.dart';
import 'package:gains/features/routines/presentation/routine_screens.dart';
import 'package:gains/features/routines/presentation/routine_widgets.dart';

Future<void> _dismissHomeCoachmarkIfPresent(WidgetTester tester) async {
  final skip = find.byKey(const ValueKey('home-coachmark-skip'));
  if (skip.evaluate().isNotEmpty) {
    await tester.tap(skip);
    await tester.pumpAndSettle();
  }
}

Future<void> _completeFirstSetAndSkipRest(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Completar serie 1'));
  await tester.pumpAndSettle();
  final skipRest = find.text('Omitir descanso');
  if (skipRest.evaluate().isNotEmpty) {
    await tester.tap(skipRest);
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets(
    'crea rutina curada, configura carga y retoma sesión minimizada',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final items = await tester.runAsync(() async {
        final raw = await rootBundle.loadString(
          'assets/catalog/exercises_es.json',
        );
        return (jsonDecode(raw) as List<dynamic>)
            .map((x) => Exercise.fromJson(x as Map<String, dynamic>))
            .toList();
      });
      expect(items, hasLength(106));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            exerciseCatalogProvider.overrideWith((ref) async => items!),
          ],
          child: MaterialApp(theme: GainsTheme.light, home: const GainsShell()),
        ),
      );
      await tester.pumpAndSettle();
      await _dismissHomeCoachmarkIfPresent(tester);
      await tester.tap(find.byTooltip('Entrenar'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Crear rutina'));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('Pecho')).dy,
        tester.getTopLeft(find.text('Brazos')).dy,
      );
      expect(
        tester.getTopLeft(find.text('Hombros')).dy,
        greaterThan(tester.getTopLeft(find.text('Pecho')).dy),
      );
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
      final fields = find.descendant(
        of: find.byType(BottomSheet).last,
        matching: find.byType(TextField),
      );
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
      expect(find.text('Visualiza tu carga en vivo'), findsOneWidget);
      await tester.tap(find.text('Omitir'));
      await tester.pumpAndSettle();
      expect(find.text('Visualiza tu carga en vivo'), findsNothing);
      await tester.tap(find.byTooltip('Minimizar entrenamiento'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Entreno activo'), findsOneWidget);
      await tester.tap(find.textContaining('Entreno activo'));
      await tester.pumpAndSettle();
      expect(find.text('Técnica'), findsOneWidget);
      await _completeFirstSetAndSkipRest(tester);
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
      await _completeFirstSetAndSkipRest(tester);
      await tester.tap(find.byTooltip('Terminar entrenamiento'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Terminar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar en Historial'));
      await tester.pumpAndSettle();
      expect(find.text('Rutina de prueba'), findsNWidgets(2));
    },
  );

  testWidgets('selector y filtros conservan ancho móvil en escritorio', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          exerciseCatalogProvider.overrideWith((ref) async => <Exercise>[]),
        ],
        child: MaterialApp(theme: GainsTheme.light, home: const GainsShell()),
      ),
    );
    await tester.pumpAndSettle();
    await _dismissHomeCoachmarkIfPresent(tester);
    await tester.tap(find.byTooltip('Entrenar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Crear rutina'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Añadir'));
    await tester.pumpAndSettle();
    expect(
      tester
          .getSize(find.byKey(const ValueKey('exercise-picker-content')))
          .width,
      lessThanOrEqualTo(393),
    );
    await tester.tap(find.byTooltip('Filtrar ejercicios'));
    await tester.pumpAndSettle();
    expect(
      tester
          .getSize(find.byKey(const ValueKey('exercise-filter-content')))
          .width,
      lessThanOrEqualTo(353),
    );
  });

  testWidgets(
    'configuración sincroniza carga por equipo y deshace el último disco',
    (tester) async {
      const exercise = Exercise(
        id: 'test',
        name: 'Prensa',
        muscle: 'pectorals',
        bodyPart: 'chest',
        equipment: 'barbell',
      );
      RoutineExercise? result;
      await tester.pumpWidget(
        MaterialApp(
          theme: GainsTheme.light,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async =>
                      result = await showExerciseConfiguration(
                        context,
                        const RoutineExercise(exercise: exercise, weight: 20),
                      ),
                  child: const Text('Configurar'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Configurar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Carga visual'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('+20'));
      await tester.pumpAndSettle();
      expect(find.text('Total: 60.0 kg'), findsOneWidget);
      await tester.tap(find.text('+5'));
      await tester.pumpAndSettle();
      expect(find.text('Total: 70.0 kg'), findsOneWidget);
      await tester.tap(find.text('−'));
      await tester.pumpAndSettle();
      expect(find.text('Total: 60.0 kg'), findsOneWidget);
      await tester.tap(find.text('Mancuernas'));
      await tester.pumpAndSettle();
      expect(find.text('60.0 kg c/u · Total: 120.0 kg'), findsOneWidget);
      await tester.tap(find.text('Parámetros'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(2), '12');
      await tester.tap(find.text('Carga visual'));
      await tester.pumpAndSettle();
      expect(find.text('12.0 kg c/u · Total: 24.0 kg'), findsOneWidget);
      expect(find.text('Añadir discos por lado'), findsOneWidget);
      await tester.tap(find.text('+5'));
      await tester.pumpAndSettle();
      expect(find.text('22.0 kg c/u · Total: 44.0 kg'), findsOneWidget);
      await tester.tap(find.text('−'));
      await tester.pumpAndSettle();
      expect(find.text('12.0 kg c/u · Total: 24.0 kg'), findsOneWidget);
      await tester.ensureVisible(find.text('Aplicar cambios'));
      await tester.tap(find.text('Aplicar cambios'));
      await tester.pumpAndSettle();
      expect(result?.weight, 12);
      expect(result?.loadType, 'Mancuernas');
    },
  );

  testWidgets(
    'TrainingScreen muestra estado vacío fiel a Figma 325:1503 cuando no hay rutinas',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var createTapped = false;
      final store = RoutinesStore();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [routinesProvider.overrideWith((ref) => store)],
          child: MaterialApp(
            theme: GainsTheme.light,
            home: Scaffold(
              body: TrainingScreen(
                onOpenRoutine: (_) {},
                onCreateRoutine: () => createTapped = true,
                onStartRoutine: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('COMIENZA TU CAMINO'), findsOneWidget);
      expect(find.text('ORGANIZA TUS RUTINAS'), findsNothing);
      expect(find.text('NO PAIN NO GAIN'), findsNothing);
      expect(find.byType(GainsEmptyState), findsOneWidget);
      expect(find.text('Tu biblioteca está vacía'), findsOneWidget);
      expect(
        find.text(
          'Arma tu primera rutina eligiendo ejercicios del catálogo offline.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Crear rutina'));
      await tester.pumpAndSettle();
      expect(createTapped, isTrue);
    },
  );

  testWidgets(
    'ExercisePicker usa GainsEmptyState Sin resultados y filtros Gains en 2 columnas',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const sample = [
        Exercise(
          id: 'lats/cable-pulldown',
          name: 'Jalón al pecho en polea',
          muscle: 'lats',
          bodyPart: 'back',
          equipment: 'cable',
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            exerciseCatalogProvider.overrideWith((ref) async => sample),
          ],
          child: MaterialApp(
            theme: GainsTheme.dark,
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => showExercisePicker(context),
                    child: const Text('Abrir picker'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Abrir picker'));
      await tester.pumpAndSettle();

      // Búsqueda sin resultados usa GainsEmptyState (278:903)
      await tester.enterText(find.byType(TextField), 'inexistente-xyz');
      await tester.pumpAndSettle();
      expect(find.byType(GainsEmptyState), findsOneWidget);
      expect(find.text('Sin resultados'), findsOneWidget);
      expect(
        find.text(
          'Prueba con otro nombre o ajusta los filtros de músculo y equipo.',
        ),
        findsOneWidget,
      );

      // Abrir diálogo de filtros y verificar 2 columnas iguales y botones alineados
      await tester.tap(find.byTooltip('Filtrar ejercicios'));
      await tester.pumpAndSettle();
      final espalRect = tester.getRect(find.text('Espalda'));
      final pechoRect = tester.getRect(find.text('Pecho'));
      expect(espalRect.top, closeTo(pechoRect.top, 0.5));
      expect(find.byType(ChoiceChip), findsNothing);

      final limpiarHeight = tester
          .getSize(
            find
                .ancestor(
                  of: find.text('Limpiar'),
                  matching: find.byType(InkWell),
                )
                .first,
          )
          .height;
      final verHeight = tester.getSize(find.byType(FilledButton).last).height;
      expect(limpiarHeight, 48);
      expect(verHeight, 48);

      await tester.tap(find.text('Espalda'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ver ejercicios'));
      await tester.pumpAndSettle();

      // Chip de filtro activo sin Icon(Icons.close) genérico
      expect(find.byIcon(Icons.close), findsNothing);
      expect(find.text('Espalda'), findsOneWidget);
    },
  );

  testWidgets(
    'RoutineDetailScreen usa confirmación danger de Gains y formatea duración',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      expect(formatRoutineDuration(6), '30 min');
      expect(formatRoutineDuration(12), '1 h');
      expect(formatRoutineDuration(16), '1 h 20 min');

      final store = RoutinesStore(initial: buildDemoRoutines());
      await tester.pumpWidget(
        ProviderScope(
          overrides: [routinesProvider.overrideWith((ref) => store)],
          child: MaterialApp(
            theme: GainsTheme.light,
            home: Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: ElevatedButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => RoutineDetailScreen(
                          routineId: 'demo-back',
                          onStart: (_) {},
                        ),
                      ),
                    ),
                    child: const Text('Ver detalle'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Ver detalle'));
      await tester.pumpAndSettle();

      // demo-back tiene 12 series -> 60 min -> '1 h'
      expect(find.text('1 h'), findsOneWidget);
      expect(find.text('60 min'), findsNothing);

      // Abrir menú y solicitar eliminación
      await tester.tap(find.byTooltip('Opciones de rutina'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eliminar rutina'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('delete-routine-confirm-dialog')),
        findsOneWidget,
      );
      expect(find.byType(AlertDialog), findsNothing);

      // Cancelar mantiene la rutina
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(store.state.any((r) => r.id == 'demo-back'), isTrue);

      // Confirmar elimina la rutina y vuelve atrás
      await tester.tap(find.byTooltip('Opciones de rutina'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eliminar rutina'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eliminar'));
      await tester.pumpAndSettle();

      expect(store.state.any((r) => r.id == 'demo-back'), isFalse);
      expect(find.text('Ver detalle'), findsOneWidget);
    },
  );

  testWidgets(
    'RoutineEditorScreen oculta hint de reordenar vacío y usa token danger',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: GainsTheme.dark,
            home: const RoutineEditorScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Añade ejercicios a tu rutina'), findsOneWidget);
      expect(
        find.text(
          'Toca un ejercicio para configurar metas · Mantén pulsado para ordenar',
        ),
        findsNothing,
      );

      await tester.tap(find.text('Guardar Rutina'));
      await tester.pumpAndSettle();
      final errorWidget = tester.widget<Text>(
        find.text('Escribe un nombre y añade al menos un ejercicio.'),
      );
      expect(errorWidget.style?.color, const Color(0xfff87171));
    },
  );

  testWidgets(
    'rutinas y configuración respetan userSettingsProvider.weightUnit (lb y kg)',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const exercise = Exercise(
        id: 'pectorals/barbell-bench-press',
        name: 'Press de banca con barra',
        muscle: 'pectorals',
        bodyPart: 'chest',
        equipment: 'barbell',
      );
      const item = RoutineExercise(exercise: exercise, weight: 40);
      final settingsStore = UserSettingsStore(
        const UserSettings(weightUnit: WeightUnit.lb),
      );
      RoutineExercise? configured;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            userSettingsProvider.overrideWith((ref) => settingsStore),
          ],
          child: MaterialApp(
            theme: GainsTheme.light,
            home: Scaffold(
              body: Builder(
                builder: (context) => Column(
                  children: [
                    RoutineExerciseTile(
                      item: item,
                      onTap: () async {
                        configured = await showExerciseConfiguration(
                          context,
                          item,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 40.0 kg -> 88.2 lb
      expect(find.textContaining('88.2 lb'), findsOneWidget);

      // Abrir modal de configuración en lb
      await tester.tap(find.text('Press de banca con barra'));
      await tester.pumpAndSettle();
      expect(find.text('CARGA INICIAL (LB)'), findsOneWidget);
      expect(find.text('88.2'), findsOneWidget);

      // Botón 180s alineado al borde derecho del campo de descanso
      final restFieldRight = tester
          .getTopRight(find.byType(TextField).at(3))
          .dx;
      final btn180Right = tester
          .getTopRight(
            find.ancestor(
              of: find.text('180s'),
              matching: find.byType(InkWell),
            ),
          )
          .dx;
      expect(btn180Right, closeTo(restFieldRight, 0.5));

      await tester.enterText(find.byType(TextField).at(2), '100');
      await tester.tap(find.text('Carga visual'));
      await tester.pumpAndSettle();
      expect(find.text('100.0 lb'), findsOneWidget);

      await tester.tap(find.text('Aplicar cambios'));
      await tester.pumpAndSettle();
      expect(configured, isNotNull);
      expect(configured!.weight, closeTo(lbToKg(100), 0.01));

      // Cambiar unidad a kg actualiza RoutineExerciseTile reactivamente
      settingsStore.setWeightUnit(WeightUnit.kg);
      await tester.pumpAndSettle();
      expect(find.textContaining('40.0 kg'), findsOneWidget);
    },
  );

  testWidgets(
    'Carga visual en lb usa discos imperiales, bases 45 lb / 5 lb y GainsLoadGraphic en lb',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const exercise = Exercise(
        id: 'pectorals/barbell-bench-press',
        name: 'Press de banca con barra',
        muscle: 'pectorals',
        bodyPart: 'chest',
        equipment: 'barbell',
      );
      RoutineExercise? result;

      await tester.pumpWidget(
        MaterialApp(
          theme: GainsTheme.light,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async =>
                      result = await showExerciseConfiguration(
                        context,
                        const RoutineExercise(exercise: exercise, weight: 0),
                        weightUnit: WeightUnit.lb,
                      ),
                  child: const Text('Configurar LB'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Configurar LB'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Carga visual'));
      await tester.pumpAndSettle();

      // Barra en lb y botones rápidos imperiales (45, 25, 10, 5, 2.5).
      expect(find.text('Barra 45 lb'), findsOneWidget);
      expect(find.text('+45'), findsOneWidget);
      expect(find.text('+25'), findsOneWidget);
      expect(find.text('+20'), findsNothing);

      // +45 por lado sobre barra de 45 lb => 135.0 lb (no +88 lb).
      await tester.tap(find.text('+45'));
      await tester.pumpAndSettle();
      expect(find.text('Total: 135.0 lb'), findsOneWidget);
      expect(find.text('135.0 lb'), findsOneWidget);

      // Deshacer vuelve a la barra de 45.0 lb.
      await tester.tap(find.text('−'));
      await tester.pumpAndSettle();
      expect(find.text('Total: 45.0 lb'), findsOneWidget);

      // Cambiar a Mancuernas en lb desde 0: base 5 lb + 5 por lado => 15.0 lb c/u.
      await tester.tap(find.text('Parámetros'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(2), '0');
      await tester.tap(find.text('Carga visual'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mancuernas'));
      await tester.pumpAndSettle();
      expect(find.text('Par (×2) · Mango 5 lb'), findsOneWidget);
      await tester.tap(find.text('+5'));
      await tester.pumpAndSettle();
      expect(find.text('15.0 lb c/u · Total: 30.0 lb'), findsOneWidget);

      await tester.ensureVisible(find.text('Aplicar cambios'));
      await tester.tap(find.text('Aplicar cambios'));
      await tester.pumpAndSettle();
      expect(result, isNotNull);
      expect(result!.weight, closeTo(lbToKg(15), 0.05));
    },
  );

  testWidgets(
    'RoutineEditorScreen confirma al salir con cambios sin guardar, oculta Limpiar al editar, incluye Cardio y hereda descanso',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const sampleExercise = Exercise(
        id: 'cardio/run',
        name: 'Caminadora inclinada',
        muscle: 'cardio',
        bodyPart: 'cardio',
        equipment: 'machine',
      );
      final settingsStore = UserSettingsStore(
        const UserSettings(restTimerSeconds: 120),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            userSettingsProvider.overrideWith((ref) => settingsStore),
            exerciseCatalogProvider.overrideWith(
              (ref) async => const [sampleExercise],
            ),
          ],
          child: MaterialApp(
            theme: GainsTheme.light,
            home: Builder(
              builder: (context) => Scaffold(
                body: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<Routine>(
                          builder: (_) => const RoutineEditorScreen(),
                        ),
                      ),
                      child: const Text('Crear nueva'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<Routine>(
                          builder: (_) => RoutineEditorScreen(
                            initial: buildDemoRoutines().first,
                          ),
                        ),
                      ),
                      child: const Text('Editar existente'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      // 1) Nueva rutina: chip Cardio, descanso por defecto de Ajustes, confirmación Limpiar y Back.
      await tester.tap(find.text('Crear nueva'));
      await tester.pumpAndSettle();
      expect(find.text('Limpiar'), findsOneWidget);
      expect(find.text('Cardio'), findsOneWidget);

      await tester.tap(find.text('Cardio'));
      await tester.enterText(find.byType(TextField), 'Cardio HIIT');
      await tester.tap(find.text('Añadir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Caminadora inclinada'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Añadir 1 ejercicio'));
      await tester.pumpAndSettle();

      // Verifica que el ejercicio heredó restTimerSeconds == 120 de Ajustes.
      await tester.tap(find.text('Caminadora inclinada'));
      await tester.pumpAndSettle();
      final restField = tester.widget<TextField>(
        find.descendant(
          of: find.byType(BottomSheet).last,
          matching: find.byType(TextField),
        ).at(3),
      );
      expect(restField.controller?.text, '120');
      await tester.tap(find.byTooltip('Cerrar'));
      await tester.pumpAndSettle();

      // Limpiar pide confirmación cuando hay datos cargados.
      await tester.tap(find.text('Limpiar'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('clear-routine-confirm-dialog')),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.text('Caminadora inclinada'), findsOneWidget);

      // Pulsar Volver con cambios sin guardar muestra diálogo '¿Descartar cambios?'.
      await tester.tap(find.byTooltip('Volver'));
      await tester.pumpAndSettle();
      expect(find.text('¿Descartar cambios?'), findsOneWidget);
      await tester.tap(find.text('Seguir editando'));
      await tester.pumpAndSettle();
      expect(find.text('Nueva Rutina'), findsOneWidget);

      // Confirmar descarte sale del editor.
      await tester.tap(find.byTooltip('Volver'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Descartar'));
      await tester.pumpAndSettle();
      expect(find.text('Crear nueva'), findsOneWidget);

      // 2) Editar rutina existente oculta el botón Limpiar.
      await tester.tap(find.text('Editar existente'));
      await tester.pumpAndSettle();
      expect(find.text('Editar Rutina'), findsOneWidget);
      expect(find.text('Limpiar'), findsNothing);
    },
  );

  testWidgets(
    'TrainingScreen muestra ORGANIZA TUS RUTINAS, RoutineCard hasta 2 enfoques y RoutineDetail etiqueta Iniciar entrenamiento sin drag handle engañoso',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const multiFocus = Routine(
        id: 'multi-1',
        name: 'Empuje Completo',
        focus: ['Pecho', 'Brazos', 'Hombros'],
        exercises: [
          RoutineExercise(
            exercise: Exercise(
              id: 'pectorals/barbell-bench-press',
              name: 'Press de banca con barra',
              muscle: 'pectorals',
              bodyPart: 'chest',
              equipment: 'barbell',
            ),
            sets: 4,
            reps: 8,
            weight: 60,
          ),
        ],
      );
      final store = RoutinesStore(initial: const [multiFocus]);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [routinesProvider.overrideWith((ref) => store)],
          child: MaterialApp(
            theme: GainsTheme.light,
            home: Builder(
              builder: (context) => Scaffold(
                body: TrainingScreen(
                  onOpenRoutine: (r) => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          RoutineDetailScreen(routineId: r.id, onStart: (_) {}),
                    ),
                  ),
                  onCreateRoutine: () {},
                  onStartRoutine: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ORGANIZA TUS RUTINAS'), findsOneWidget);
      expect(find.text('NO PAIN NO GAIN'), findsNothing);
      // RoutineCard muestra hasta 2 etiquetas de enfoque.
      expect(find.text('PECHO'), findsOneWidget);
      expect(find.text('BRAZOS'), findsOneWidget);
      expect(find.text('HOMBROS'), findsNothing);

      // Abrir detalle: botón Play etiquetado y chevron ArrowRight01 (no DragDropVertical).
      await tester.tap(find.text('Empuje Completo'));
      await tester.pumpAndSettle();
      expect(find.text('Iniciar entrenamiento'), findsOneWidget);
      final icons = tester
          .widgetList<HugeIcon>(find.byType(HugeIcon))
          .map((w) => w.icon)
          .toList();
      expect(icons, contains(HugeIcons.strokeRoundedArrowRight01));
      expect(icons, isNot(contains(HugeIcons.strokeRoundedDragDropVertical)));
    },
  );
}
