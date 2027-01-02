import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gains/design_system/gains_theme.dart';
import 'package:gains/features/history/data/history_store.dart';
import 'package:gains/features/profile/data/profile_store.dart';
import 'package:gains/features/profile/domain/user_profile.dart';
import 'package:gains/features/progress/presentation/attendance_stats_screen.dart';
import 'package:gains/features/progress/presentation/body_weight_stats_screen.dart';
import 'package:gains/features/progress/presentation/progress_charts.dart';
import 'package:gains/features/progress/presentation/progress_helpers.dart';
import 'package:gains/features/progress/presentation/progress_screen.dart';
import 'package:gains/features/progress/presentation/records_stats_screen.dart';
import 'package:gains/features/progress/presentation/volume_stats_screen.dart';
import 'package:gains/features/workout/domain/workout_session.dart';
import 'package:hugeicons/hugeicons.dart';

bool _progressFontsLoaded = false;

Future<void> _loadProgressFonts() async {
  if (_progressFontsLoaded) return;
  final dmSans = FontLoader('DM Sans')
    ..addFont(rootBundle.load('assets/fonts/DMSans-Variable.ttf'));
  final spaceMono = FontLoader('Space Mono')
    ..addFont(rootBundle.load('assets/fonts/SpaceMono-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/SpaceMono-Bold.ttf'));
  await Future.wait([dmSans.load(), spaceMono.load()]);
  _progressFontsLoaded = true;
}

Widget _wrapProgress({
  ThemeMode themeMode = ThemeMode.light,
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: [
      profileProvider.overrideWith((_) => ProfileStore(UserProfile.demo)),
      workoutHistoryProvider.overrideWith(
        (_) => WorkoutHistoryStore(initial: buildDemoWorkoutHistory()),
      ),
      bodyWeightLogProvider.overrideWith(
        (_) => BodyWeightLogStore(initial: buildDemoBodyWeightLog()),
      ),
      ...overrides,
    ],
    child: MaterialApp(
      theme: GainsTheme.light,
      darkTheme: GainsTheme.dark,
      themeMode: themeMode,
      home: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 393),
            child: const ProgressScreen(),
          ),
        ),
      ),
    ),
  );
}

Future<void> _scrollAndTap(
  WidgetTester tester,
  Finder finder, {
  double delta = 250,
}) async {
  await tester.scrollUntilVisible(
    finder,
    delta,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('muestra el tab Progreso lleno y permite alternar Semana/Mes', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapProgress());
    await tester.pumpAndSettle();

    expect(find.text('Progreso'), findsOneWidget);
    expect(find.text('MÉTRICAS Y RENDIMIENTO'), findsOneWidget);
    expect(find.text('Volumen de Entrenamiento'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Peso Promedio'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Peso Promedio'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.textContaining('Récords (PR)'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Récords (PR)'), findsOneWidget);

    await _scrollAndTap(tester, find.text('Mes'), delta: -250);
    expect(find.text('Sem 1'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('muestra el estado vacío cuando previewEmptyData está activo', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapProgress(
        overrides: [
          userSettingsProvider.overrideWith(
            (_) => UserSettingsStore(
              const UserSettings(previewEmptyData: true),
            ),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('0 DÍAS'), findsOneWidget);
    expect(find.text('Volumen Semanal'), findsOneWidget);
    expect(find.text('0 kg'), findsOneWidget);
    expect(find.text('Peso Inicial (Onboarding)'), findsOneWidget);
    expect(find.text('78.0 kg'), findsOneWidget);
    expect(
      find.text('Tus días entrenados se iluminarán aquí.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('navega a las 4 pantallas de detalle y permite registrar peso', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapProgress());
    await tester.pumpAndSettle();

    // 1. Asistencia
    await _scrollAndTap(
      tester,
      find.byKey(const Key('progress_attendance_card')),
    );
    expect(find.byType(AttendanceStatsScreen), findsOneWidget);
    expect(find.text('RACHA ACTUAL'), findsOneWidget);
    expect(find.text('MEJOR RACHA'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Consistencia por día'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Consistencia por día'), findsOneWidget);
    await _scrollAndTap(tester, find.byTooltip('Mes anterior'), delta: -250);
    await _scrollAndTap(tester, find.byTooltip('Volver'), delta: -250);

    // 2. Volumen (toca el título de la tarjeta para abrir el detalle)
    await _scrollAndTap(
      tester,
      find.text('Volumen de Entrenamiento'),
    );
    expect(find.byType(VolumeStatsScreen), findsOneWidget);
    expect(find.text('Balance muscular (series/semana)'), findsOneWidget);
    await tester.tap(find.text('3M'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Año'));
    await tester.pumpAndSettle();
    await _scrollAndTap(tester, find.byTooltip('Volver'), delta: -250);

    // 3. Peso Corporal + registro rápido en memoria
    await _scrollAndTap(
      tester,
      find.byKey(const Key('progress_bodyweight_card')),
    );
    expect(find.byType(BodyWeightStatsScreen), findsOneWidget);
    expect(find.text('ACTUAL'), findsOneWidget);
    expect(find.text('META'), findsOneWidget);
    expect(find.text('RITMO'), findsOneWidget);

    await _scrollAndTap(tester, find.text('Registrar peso hoy'));
    await tester.enterText(
      find.byKey(const Key('body_weight_input')),
      '77.4',
    );
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('77.4 kg'), findsWidgets);

    await _scrollAndTap(tester, find.byTooltip('Volver'), delta: -250);

    // 4. Récords (PR)
    await _scrollAndTap(
      tester,
      find.byKey(const Key('progress_records_card')),
    );
    expect(find.byType(RecordsStatsScreen), findsOneWidget);
    expect(find.text('Todos'), findsOneWidget);
    await tester.tap(find.text('Espalda'));
    await tester.pumpAndSettle();
    expect(find.textContaining('ESPALDA'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renderiza correctamente en modo oscuro y unidades en lb', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapProgress(
        themeMode: ThemeMode.dark,
        overrides: [
          userSettingsProvider.overrideWith(
            (_) => UserSettingsStore(
              const UserSettings(weightUnit: WeightUnit.lb),
            ),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('lb'), findsWidgets);
    expect(tester.takeException(), isNull);

    await _scrollAndTap(
      tester,
      find.byKey(const Key('progress_records_card')),
    );
    expect(find.textContaining('lb'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('soporta viewport escritorio web de 1280 px sin overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_wrapProgress());
    await tester.pumpAndSettle();
    expect(find.text('Progreso'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('progress_bodyweight_card')));
    await tester.pumpAndSettle();
    expect(find.byType(BodyWeightStatsScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'alinea badge de racha al borde derecho y no trunca título de volumen en 393 px',
    (tester) async {
      await _loadProgressFonts();
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrapProgress());
      await tester.pumpAndSettle();

      // 1. Card Asistencia: el chevron se alinea al borde derecho junto al badge de racha.
      final attendanceCardRect = tester.getRect(
        find.byKey(const Key('progress_attendance_card')),
      );
      final attendanceChevronRect = tester.getRect(
        find.byKey(const Key('progress_attendance_chevron')),
      );
      final streakBadgeRect = tester.getRect(
        find.byKey(const Key('progress_streak_badge')),
      );
      expect(
        attendanceChevronRect.right,
        closeTo(attendanceCardRect.right - 17.0, 1.0),
      );
      expect(streakBadgeRect.right, lessThanOrEqualTo(attendanceChevronRect.left));
      expect(streakBadgeRect.left, greaterThan(attendanceCardRect.center.dx));

      // 2. Card Volumen: el título cabe completo en 1 línea junto al toggle y tiene chevron.
      final volumeTitleFinder = find.text('Volumen de Entrenamiento');
      await tester.scrollUntilVisible(
        volumeTitleFinder,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      final volumeCardRect = tester.getRect(
        find.byKey(const Key('progress_volume_card')),
      );
      final titleParagraph = tester.renderObject<RenderParagraph>(
        volumeTitleFinder,
      );
      expect(titleParagraph.didExceedMaxLines, isFalse);

      final titleRect = tester.getRect(volumeTitleFinder);
      final toggleRect = tester.getRect(find.byType(SegmentedPeriodToggle));
      final volumeChevronRect = tester.getRect(
        find.byKey(const Key('progress_volume_chevron')),
      );
      expect(titleRect.height, inInclusiveRange(19.0, 24.0));
      expect(titleRect.right, lessThanOrEqualTo(toggleRect.left));
      expect(toggleRect.right, closeTo(volumeCardRect.right - 17.0, 1.0));
      expect(
        volumeChevronRect.right,
        closeTo(volumeCardRect.right - 17.0, 1.0),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'coloca el día 1 del heatmap mensual en su columna real de la semana',
    (tester) async {
      await tester.pumpWidget(_wrapProgress());
      await tester.pumpAndSettle();

      final now = DateTime.now();
      var targetMonth = DateTime(now.year, now.month);
      var expectedOffset =
          DateTime(targetMonth.year, targetMonth.month, 1).weekday - 1;

      // Garantiza validar un mes cuyo día 1 no caiga en lunes (offset > 0).
      if (expectedOffset == 0) {
        for (var i = 1; i < 6; i++) {
          final candidate = DateTime(now.year, now.month - i);
          final candidateOffset =
              DateTime(candidate.year, candidate.month, 1).weekday - 1;
          if (candidateOffset > 0) {
            await tester.tap(find.text(formatMonthYear(targetMonth)));
            await tester.pumpAndSettle();
            await tester.tap(find.text(formatMonthYear(candidate)));
            await tester.pumpAndSettle();
            targetMonth = candidate;
            expectedOffset = candidateOffset;
            break;
          }
        }
      }

      expect(expectedOffset, greaterThan(0));
      final day1Center = tester.getCenter(find.byKey(const Key('heatmap_day_1')));
      final expectedWeekdayCenter = tester.getCenter(
        find.byKey(Key('heatmap_weekday_$expectedOffset')),
      );
      final mondayCenter = tester.getCenter(
        find.byKey(const Key('heatmap_weekday_0')),
      );

      expect(day1Center.dx, closeTo(expectedWeekdayCenter.dx, 0.5));
      expect(day1Center.dx, greaterThan(mondayCenter.dx));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'usa icono de trofeo con alto contraste en modo oscuro y eleva textos atenuados',
    (tester) async {
      final semanticsHandle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(_wrapProgress(themeMode: ThemeMode.dark));
        await tester.pumpAndSettle();

        // Opción inactiva 'Mes' en SegmentedPeriodToggle usa p.secondary en oscuro.
        final mesText = tester.widget<Text>(find.text('Mes'));
        expect(mesText.style?.color, GainsPalette.dark.secondary);

        // Trofeo en _RecordsEntryCard usa color oscuro sobre fondo p.gold (#ffd700).
        await tester.scrollUntilVisible(
          find.byKey(const Key('progress_records_card')),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        final progressTrophyIcon = tester.widget<HugeIcon>(
          find.descendant(
            of: find.byKey(const Key('progress_records_trophy_badge')),
            matching: find.byType(HugeIcon),
          ),
        );
        expect(progressTrophyIcon.color, const Color(0xff0f172a));

        // Navega a RecordsStatsScreen y verifica trofeo, '1RM est.' y Semantics de Volver.
        await tester.tap(find.byKey(const Key('progress_records_card')));
        await tester.pumpAndSettle();
        expect(find.byType(RecordsStatsScreen), findsOneWidget);

        final recordsTrophyIcon = tester.widget<HugeIcon>(
          find.descendant(
            of: find.byKey(const Key('records_trophy_badge')),
            matching: find.byType(HugeIcon),
          ),
        );
        expect(recordsTrophyIcon.color, const Color(0xff0f172a));

        final oneRmText = tester.widget<Text>(
          find.textContaining('1RM est.').first,
        );
        expect(oneRmText.style?.color, GainsPalette.dark.secondary);

        final backSemantics = tester.getSemantics(find.byTooltip('Volver'));
        expect(backSemantics.label, 'Volver');
        expect(find.bySemanticsLabel('Volver'), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        semanticsHandle.dispose();
      }
    },
  );

  testWidgets(
    'abre el modal HistoryDetail al tocar _SelectedDayPreview cuando hay sesión',
    (tester) async {
      final now = DateTime.now();
      final sessionDate = DateTime(now.year, now.month, now.day, 10, 30);
      final summary = WorkoutSummary(
        routineName: 'Empuje Hipertrofia',
        duration: const Duration(minutes: 45),
        completedSets: 9,
        volume: 3200,
        completedAt: sessionDate,
        exercises: const [
          WorkoutSummaryExercise(
            id: 'pectorals/press-banca',
            name: 'Press de Banca',
            completedSets: 3,
            volume: 1800,
          ),
        ],
      );

      await tester.pumpWidget(
        _wrapProgress(
          overrides: [
            workoutHistoryProvider.overrideWith(
              (_) => WorkoutHistoryStore(initial: [summary]),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await _scrollAndTap(
        tester,
        find.byKey(const Key('progress_attendance_card')),
      );
      expect(find.byType(AttendanceStatsScreen), findsOneWidget);

      final previewFinder = find.byKey(
        const Key('attendance_selected_day_preview'),
      );
      await _scrollAndTap(tester, previewFinder);

      // El modal de detalle de historial se muestra con los datos de la sesión.
      expect(find.text('Empuje Hipertrofia'), findsOneWidget);
      expect(find.text('TIEMPO'), findsOneWidget);
      expect(find.text('Press de Banca'), findsOneWidget);
      expect(find.byTooltip('Cerrar'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'permite borrar pesaje corporal y reemplaza nota de onboarding el mismo día',
    (tester) async {
      final today = DateTime.now();
      final initialEntry = BodyWeightEntry(
        id: 'bw-onboarding',
        date: DateTime(today.year, today.month, today.day, 8, 0),
        weightKg: 78.0,
        note: 'Peso inicial (Onboarding)',
      );
      final olderEntry = BodyWeightEntry(
        id: 'bw-prev',
        date: today.subtract(const Duration(days: 7)),
        weightKg: 79.0,
      );

      final container = ProviderContainer(
        overrides: [
          profileProvider.overrideWith((_) => ProfileStore(UserProfile.demo)),
          bodyWeightLogProvider.overrideWith(
            (_) => BodyWeightLogStore(initial: [initialEntry, olderEntry]),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: GainsTheme.light,
            home: const BodyWeightStatsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Registrar peso hoy reemplaza el registro del día SIN conservar la nota de onboarding.
      await _scrollAndTap(tester, find.text('Registrar peso hoy'));
      expect(
        find.text('Se guardará en tu dispositivo y actualizará tu tendencia.'),
        findsOneWidget,
      );
      await tester.enterText(find.byKey(const Key('body_weight_input')), '77.2');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(find.text('Peso inicial (Onboarding)'), findsNothing);
      expect(find.text('77.2 kg'), findsWidgets);
      expect(container.read(bodyWeightLogProvider).first.note, isNull);

      // Borrar pesaje con confirmación danger.
      final deleteButton = find.byKey(const Key('delete_weight_bw-prev'));
      await _scrollAndTap(tester, deleteButton);
      expect(
        find.byKey(const ValueKey('delete-weight-confirm-dialog')),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(container.read(bodyWeightLogProvider), hasLength(2));

      await _scrollAndTap(tester, deleteButton);
      await tester.tap(find.text('Eliminar'));
      await tester.pumpAndSettle();
      expect(container.read(bodyWeightLogProvider), hasLength(1));
      expect(
        container.read(bodyWeightLogProvider).any((e) => e.id == 'bw-prev'),
        isFalse,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'muestra tendencia en verde cuando la meta es subir peso (volumen muscular)',
    (tester) async {
      final now = DateTime.now();
      const bulkProfile = UserProfile(
        name: 'Camila',
        avatar: 'Femenino',
        age: 25,
        heightCm: 168,
        weightKg: 67.0,
        targetWeightKg: 72.0,
        trainingDays: 4,
      );
      final log = [
        BodyWeightEntry(
          id: 'bw-2',
          date: now,
          weightKg: 67.0,
        ),
        BodyWeightEntry(
          id: 'bw-1',
          date: now.subtract(const Duration(days: 14)),
          weightKg: 65.0,
        ),
      ];

      await tester.pumpWidget(
        _wrapProgress(
          overrides: [
            profileProvider.overrideWith((_) => ProfileStore(bulkProfile)),
            bodyWeightLogProvider.overrideWith(
              (_) => BodyWeightLogStore(initial: log),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const Key('progress_weight_trend_badge')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      final badgeText = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const Key('progress_weight_trend_badge')),
          matching: find.byType(Text),
        ),
      );
      expect(badgeText.style?.color, GainsPalette.light.success);

      // Eje X usa fechas reales (formatShortDayMonth) y no 'Sem 1..4' falsos.
      expect(find.text(formatShortDayMonth(now)), findsOneWidget);

      // En BodyWeightStatsScreen el delta +2 kg también se pinta en verde.
      await tester.tap(find.byKey(const Key('progress_bodyweight_card')));
      await tester.pumpAndSettle();
      final rowDeltaText = tester.widget<Text>(find.text('+2 kg'));
      expect(rowDeltaText.style?.color, GainsPalette.light.success);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'AttendanceStatsScreen muestra todas las sesiones del mismo día y abre el detalle de cada una',
    (tester) async {
      final now = DateTime.now();
      final morning = WorkoutSummary(
        id: 'ws-morning',
        routineName: 'Cardio Matutino',
        duration: const Duration(minutes: 25),
        completedSets: 4,
        volume: 0,
        completedAt: DateTime(now.year, now.month, now.day, 8, 0),
        exercises: const [
          WorkoutSummaryExercise(
            id: 'cardio/run',
            name: 'Carrera en cinta',
            completedSets: 4,
            volume: 0,
          ),
        ],
      );
      final evening = WorkoutSummary(
        id: 'ws-evening',
        routineName: 'Fuerza Vespertina',
        duration: const Duration(minutes: 50),
        completedSets: 10,
        volume: 4200,
        completedAt: DateTime(now.year, now.month, now.day, 19, 0),
        exercises: const [
          WorkoutSummaryExercise(
            id: 'pectorals/barbell-bench-press',
            name: 'Press de banca con barra',
            completedSets: 4,
            volume: 2400,
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            workoutHistoryProvider.overrideWith(
              (_) => WorkoutHistoryStore(initial: [evening, morning]),
            ),
          ],
          child: MaterialApp(
            theme: GainsTheme.light,
            home: const AttendanceStatsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.textContaining('Cardio Matutino'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Fuerza Vespertina'), findsOneWidget);
      expect(find.textContaining('Cardio Matutino'), findsOneWidget);

      await tester.tap(find.textContaining('Cardio Matutino'));
      await tester.pumpAndSettle();
      expect(find.text('Carrera en cinta'), findsOneWidget);
      await tester.tap(find.byTooltip('Cerrar'));
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Fuerza Vespertina'));
      await tester.pumpAndSettle();
      expect(find.text('Press de banca con barra'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'buildVolumeRangeData ubica el día 2 de enero en Sem 1 y no en Sem 4',
    () {
      final jan2 = DateTime(2027, 1, 2, 11, 0);
      final session = WorkoutSummary(
        id: 'ws-jan2',
        routineName: 'Empuje Enero',
        duration: const Duration(minutes: 40),
        completedSets: 6,
        volume: 2400,
        completedAt: jan2,
        exercises: const [],
      );

      final result = buildVolumeRangeData(
        [session],
        VolumeRange.month,
        now: jan2,
      );

      expect(result.heading, 'VOLUMEN TOTAL (ENERO)');
      expect(result.bars, hasLength(4));
      expect(result.bars[0].label, 'Sem 1');
      expect(result.bars[0].value, 2400);
      expect(result.bars[0].isHighlighted, isTrue);
      expect(result.bars[1].value, 0);
      expect(result.bars[2].value, 0);
      expect(result.bars[3].label, 'Sem 4');
      expect(result.bars[3].value, 0);
    },
  );
}
