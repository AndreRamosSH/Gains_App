import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
      for (final r in [...store.state]) {
        store.remove(r.id);
      }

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
      expect(limpiarHeight, closeTo(verHeight, 0.5));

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

      final store = RoutinesStore();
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
}
