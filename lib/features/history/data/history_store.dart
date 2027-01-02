import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/database/gains_database.dart';
import '../../profile/data/profile_store.dart';
import '../../workout/domain/workout_session.dart';

/// Registro de peso corporal persistido localmente (siempre almacenado en kg).
@immutable
class BodyWeightEntry {
  const BodyWeightEntry({
    required this.id,
    required this.date,
    required this.weightKg,
    this.note,
  });

  final String id;
  final DateTime date;
  final double weightKg;
  final String? note;

  BodyWeightEntry copyWith({
    String? id,
    DateTime? date,
    double? weightKg,
    String? note,
  }) => BodyWeightEntry(
    id: id ?? this.id,
    date: date ?? this.date,
    weightKg: weightKg ?? this.weightKg,
    note: note ?? this.note,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BodyWeightEntry &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          date == other.date &&
          weightKg == other.weightKg &&
          note == other.note;

  @override
  int get hashCode => Object.hash(id, date, weightKg, note);
}

/// Punto individual en la evolución de un récord personal.
@immutable
class PersonalRecordPoint {
  const PersonalRecordPoint({
    required this.date,
    required this.weightKg,
    required this.routineName,
  });

  final DateTime date;
  final double weightKg;
  final String routineName;
}

/// Récord personal agrupado por ejercicio.
@immutable
class PersonalRecordEntry {
  const PersonalRecordEntry({
    required this.exerciseId,
    required this.exerciseName,
    required this.weightKg,
    required this.achievedAt,
    required this.routineName,
    this.previousWeightKg,
    this.history = const [],
  });

  final String exerciseId;
  final String exerciseName;
  final double weightKg;
  final DateTime achievedAt;
  final String routineName;
  final double? previousWeightKg;
  final List<PersonalRecordPoint> history;

  double? get improvementKg =>
      previousWeightKg == null ? null : weightKg - previousWeightKg!;
}

/// Resumen de volumen y sesiones para una semana calendario (lunes–domingo).
@immutable
class WeeklyVolumeBucket {
  const WeeklyVolumeBucket({
    required this.weekStart,
    required this.label,
    required this.volumeKg,
    required this.sessions,
  });

  final DateTime weekStart;
  final String label;
  final double volumeKg;
  final int sessions;
}

/// Estadísticas derivadas puras del historial visible de entrenamientos.
@immutable
class WorkoutStats {
  const WorkoutStats({
    required this.totalSessions,
    required this.weeklyAttendance,
    required this.weeklyGoal,
    required this.monthlyAttendance,
    required this.currentStreakWeeks,
    required this.bestStreakWeeks,
    required this.totalVolumeKg,
    required this.weeklyVolumeKg,
    required this.previousWeekVolumeKg,
    required this.totalSets,
    required this.totalDuration,
    required this.weeklyVolume,
    required this.trainedDays,
    required this.personalRecordsCount,
  });

  static const empty = WorkoutStats(
    totalSessions: 0,
    weeklyAttendance: 0,
    weeklyGoal: 4,
    monthlyAttendance: 0,
    currentStreakWeeks: 0,
    bestStreakWeeks: 0,
    totalVolumeKg: 0,
    weeklyVolumeKg: 0,
    previousWeekVolumeKg: 0,
    totalSets: 0,
    totalDuration: Duration.zero,
    weeklyVolume: [],
    trainedDays: {},
    personalRecordsCount: 0,
  );

  final int totalSessions;
  final int weeklyAttendance;
  final int weeklyGoal;
  final int monthlyAttendance;
  final int currentStreakWeeks;
  final int bestStreakWeeks;
  final double totalVolumeKg;
  final double weeklyVolumeKg;
  final double previousWeekVolumeKg;
  final int totalSets;
  final Duration totalDuration;
  final List<WeeklyVolumeBucket> weeklyVolume;
  final Set<DateTime> trainedDays;
  final int personalRecordsCount;

  double get weeklyGoalProgress =>
      weeklyGoal <= 0 ? 0 : (weeklyAttendance / weeklyGoal).clamp(0.0, 1.0);
}

/// Historial completo en memoria; inicia vacío para un arranque limpio.
///
/// Las sesiones de demostración pueden cargarse explícitamente vía
/// `WorkoutHistoryStore.loadDemoData()`. (Su persistencia Drift va en Parte 7C.)
final workoutHistoryProvider =
    StateNotifierProvider<WorkoutHistoryStore, List<WorkoutSummary>>(
      (ref) => WorkoutHistoryStore(),
    );

/// Historial visible en UI; devuelve lista vacía si `previewEmptyData` está activo.
final visibleWorkoutHistoryProvider = Provider<List<WorkoutSummary>>((ref) {
  final previewEmpty = ref.watch(
    userSettingsProvider.select((s) => s.previewEmptyData),
  );
  if (previewEmpty) return const [];
  return ref.watch(workoutHistoryProvider);
});

/// Bitácora de peso corporal respaldada por Drift (`BodyWeightEntriesTable`).
///
/// Inicia vacío (`const []`) hasta hidratar desde Drift o cargar datos demo.
final bodyWeightLogProvider =
    StateNotifierProvider<BodyWeightLogStore, List<BodyWeightEntry>>(
      (ref) => BodyWeightLogStore(database: ref.watch(gainsDatabaseProvider)),
    );

/// Bitácora visible de peso corporal; respeta `previewEmptyData`.
final visibleBodyWeightLogProvider = Provider<List<BodyWeightEntry>>((ref) {
  final previewEmpty = ref.watch(
    userSettingsProvider.select((s) => s.previewEmptyData),
  );
  if (previewEmpty) return const [];
  return ref.watch(bodyWeightLogProvider);
});

/// Récords personales agrupados por ejercicio a partir del historial visible.
final personalRecordsProvider = Provider<List<PersonalRecordEntry>>((ref) {
  final history = ref.watch(visibleWorkoutHistoryProvider);
  return computePersonalRecords(history);
});

/// Estadísticas derivadas (asistencia, racha, volumen y PRs) respetando `previewEmptyData`.
final workoutStatsProvider = Provider<WorkoutStats>((ref) {
  final history = ref.watch(visibleWorkoutHistoryProvider);
  final weeklyGoal = ref.watch(
    profileProvider.select((profile) => profile?.trainingDays ?? 4),
  );
  final previewEmpty = ref.watch(
    userSettingsProvider.select((s) => s.previewEmptyData),
  );
  if (previewEmpty) {
    return WorkoutStats(
      totalSessions: 0,
      weeklyAttendance: 0,
      weeklyGoal: weeklyGoal,
      monthlyAttendance: 0,
      currentStreakWeeks: 0,
      bestStreakWeeks: 0,
      totalVolumeKg: 0,
      weeklyVolumeKg: 0,
      previousWeekVolumeKg: 0,
      totalSets: 0,
      totalDuration: Duration.zero,
      weeklyVolume: const [],
      trainedDays: const {},
      personalRecordsCount: 0,
    );
  }
  return computeWorkoutStats(
    history,
    weeklyGoal: weeklyGoal,
  );
});

class WorkoutHistoryStore extends StateNotifier<List<WorkoutSummary>> {
  WorkoutHistoryStore({
    List<WorkoutSummary>? initial,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(_sortSessions(initial ?? const []));

  final DateTime Function() _now;

  void addSession(WorkoutSummary summary) {
    final normalized = summary.completedAt == null
        ? WorkoutSummary(
            routineName: summary.routineName,
            duration: summary.duration,
            completedSets: summary.completedSets,
            volume: summary.volume,
            exercises: summary.exercises,
            personalRecord: summary.personalRecord,
            personalRecordExerciseName: summary.personalRecordExerciseName,
            completedAt: _now(),
            routineId: summary.routineId,
            totalSets: summary.totalSets,
            notes: summary.notes,
          )
        : summary;
    state = _sortSessions([normalized, ...state]);
  }

  void removeSession(WorkoutSummary target) {
    final index = state.indexWhere((item) => identical(item, target));
    if (index != -1) {
      removeSessionAt(index);
      return;
    }
    final fallbackIndex = state.indexWhere(
      (item) =>
          item.routineName == target.routineName &&
          item.completedAt == target.completedAt &&
          item.completedSets == target.completedSets &&
          item.volume == target.volume,
    );
    if (fallbackIndex != -1) {
      removeSessionAt(fallbackIndex);
    }
  }

  void removeSessionAt(int index) {
    if (index < 0 || index >= state.length) return;
    final updated = [...state]..removeAt(index);
    state = updated;
  }

  void clearHistory() {
    state = const [];
  }

  void loadDemoData() {
    state = _sortSessions(buildDemoWorkoutHistory(now: _now()));
  }

  void resetDemoData() => loadDemoData();
}

class BodyWeightLogStore extends StateNotifier<List<BodyWeightEntry>> {
  BodyWeightLogStore({
    List<BodyWeightEntry>? initial,
    DateTime Function()? now,
    GainsDatabase? database,
  }) : _now = now ?? DateTime.now,
       _db = database,
       super(_sortWeights(initial ?? const []));

  final DateTime Function() _now;
  final GainsDatabase? _db;
  Future<void> _writeQueue = Future<void>.value();
  int _counter = 0;

  /// Espera a que concluyan todas las escrituras pendientes en Drift.
  Future<void> flush() => _writeQueue;

  /// Hidrata los registros de peso corporal desde `BodyWeightEntriesTable`.
  Future<void> hydrate() async {
    final db = _db;
    if (db == null) return;
    await _writeQueue;
    if (!mounted) return;
    final rows =
        await (db.select(db.bodyWeightEntriesTable)
              ..orderBy([(t) => OrderingTerm.desc(t.recordedAt)]))
            .get();
    if (!mounted) return;
    state = _sortWeights([
      for (final row in rows)
        BodyWeightEntry(
          id: row.id,
          date: row.recordedAt,
          weightKg: row.weightKg,
          note: row.note,
        ),
    ]);
  }

  Future<void> addEntry({
    required double weightKg,
    DateTime? date,
    String? note,
  }) {
    final entryDate = date ?? _now();
    final day = _dateOnly(entryDate);
    final rounded = double.parse(weightKg.toStringAsFixed(1));
    final existingIndex = state.indexWhere((e) => _dateOnly(e.date) == day);
    late final BodyWeightEntry persisted;
    if (existingIndex != -1) {
      final updated = [...state];
      persisted = updated[existingIndex].copyWith(
        date: entryDate,
        weightKg: rounded,
        note: note,
      );
      updated[existingIndex] = persisted;
      state = _sortWeights(updated);
    } else {
      _counter++;
      persisted = BodyWeightEntry(
        id: 'bw-${entryDate.millisecondsSinceEpoch}-$_counter',
        date: entryDate,
        weightKg: rounded,
        note: note,
      );
      state = _sortWeights([persisted, ...state]);
    }
    return _enqueueWrite((db) async {
      await db
          .into(db.bodyWeightEntriesTable)
          .insertOnConflictUpdate(
            BodyWeightEntriesTableCompanion(
              id: Value(persisted.id),
              recordedAt: Value(persisted.date),
              weightKg: Value(persisted.weightKg),
              note: Value(persisted.note),
            ),
          );
    });
  }

  Future<void> removeEntry(String id) {
    state = state.where((entry) => entry.id != id).toList(growable: false);
    return _enqueueWrite((db) async {
      await (db.delete(
        db.bodyWeightEntriesTable,
      )..where((t) => t.id.equals(id))).go();
    });
  }

  Future<void> clear() {
    state = const [];
    return _enqueueWrite((db) async {
      await db.delete(db.bodyWeightEntriesTable).go();
    });
  }

  Future<void> loadDemoData() {
    final demoEntries = _sortWeights(buildDemoBodyWeightLog(now: _now()));
    state = demoEntries;
    return _enqueueWrite((db) async {
      await db.transaction(() async {
        await db.delete(db.bodyWeightEntriesTable).go();
        await db.batch((batch) {
          batch.insertAllOnConflictUpdate(db.bodyWeightEntriesTable, [
            for (final entry in demoEntries)
              BodyWeightEntriesTableCompanion.insert(
                id: entry.id,
                recordedAt: entry.date,
                weightKg: entry.weightKg,
                note: Value(entry.note),
              ),
          ]);
        });
      });
    });
  }

  Future<void> resetDemoData() => loadDemoData();

  Future<void> _enqueueWrite(Future<void> Function(GainsDatabase db) action) {
    final db = _db;
    if (db == null) return Future<void>.value();
    final next = _writeQueue.then((_) async {
      if (!mounted) return;
      try {
        await action(db);
      } catch (_) {
        if (!mounted) return;
        rethrow;
      }
    });
    _writeQueue = next.catchError((Object _) {});
    return next;
  }
}

/// Agrupa y ordena los récords personales presentes en [sessions].
List<PersonalRecordEntry> computePersonalRecords(
  List<WorkoutSummary> sessions,
) {
  if (sessions.isEmpty) return const [];
  final ordered = _sortSessions(sessions).reversed.toList(growable: false);
  final pointsByExercise = <String, List<PersonalRecordPoint>>{};
  final idByName = <String, String>{};

  for (final session in ordered) {
    final name = session.personalRecordExerciseName;
    final weight = session.personalRecord;
    if (name == null || weight == null || weight <= 0) continue;
    final date = session.completedAt ?? DateTime.now();
    final matchedExercise = session.exercises.where((e) => e.name == name);
    if (matchedExercise.isNotEmpty) {
      idByName[name] = matchedExercise.first.id;
    } else {
      idByName.putIfAbsent(name, () => name.toLowerCase().replaceAll(' ', '-'));
    }
    pointsByExercise
        .putIfAbsent(name, () => [])
        .add(
          PersonalRecordPoint(
            date: date,
            weightKg: weight,
            routineName: session.routineName,
          ),
        );
  }

  final records = <PersonalRecordEntry>[];
  for (final entry in pointsByExercise.entries) {
    final name = entry.key;
    final points = [...entry.value]..sort((a, b) => a.date.compareTo(b.date));
    PersonalRecordPoint best = points.first;
    for (final point in points) {
      if (point.weightKg >= best.weightKg) {
        best = point;
      }
    }
    double? previousBest;
    for (final point in points) {
      if (point.weightKg < best.weightKg &&
          (previousBest == null || point.weightKg > previousBest)) {
        previousBest = point.weightKg;
      }
    }
    records.add(
      PersonalRecordEntry(
        exerciseId: idByName[name]!,
        exerciseName: name,
        weightKg: best.weightKg,
        achievedAt: best.date,
        routineName: best.routineName,
        previousWeightKg: previousBest,
        history: points,
      ),
    );
  }

  records.sort((a, b) => b.achievedAt.compareTo(a.achievedAt));
  return records;
}

/// Calcula métricas puras de asistencia, racha, volumen y series semanales.
WorkoutStats computeWorkoutStats(
  List<WorkoutSummary> sessions, {
  int weeklyGoal = 4,
  DateTime? now,
  int weeksCount = 4,
}) {
  if (sessions.isEmpty) {
    return WorkoutStats(
      totalSessions: 0,
      weeklyAttendance: 0,
      weeklyGoal: weeklyGoal,
      monthlyAttendance: 0,
      currentStreakWeeks: 0,
      bestStreakWeeks: 0,
      totalVolumeKg: 0,
      weeklyVolumeKg: 0,
      previousWeekVolumeKg: 0,
      totalSets: 0,
      totalDuration: Duration.zero,
      weeklyVolume: const [],
      trainedDays: const {},
      personalRecordsCount: 0,
    );
  }

  final reference = now ?? DateTime.now();
  final today = _dateOnly(reference);
  final currentWeekStart = _startOfIsoWeek(today);
  final previousWeekStart = currentWeekStart.subtract(const Duration(days: 7));
  final currentMonthStart = DateTime(today.year, today.month);
  final nextMonthStart = DateTime(today.year, today.month + 1);

  final trainedDays = <DateTime>{};
  final sessionsByWeek = <DateTime, int>{};
  final volumeByWeek = <DateTime, double>{};

  var weeklyAttendance = 0;
  var monthlyAttendance = 0;
  var totalVolumeKg = 0.0;
  var weeklyVolumeKg = 0.0;
  var previousWeekVolumeKg = 0.0;
  var totalSets = 0;
  var totalDuration = Duration.zero;

  for (final session in sessions) {
    final completedAt = session.completedAt ?? reference;
    final day = _dateOnly(completedAt);
    final weekStart = _startOfIsoWeek(day);

    trainedDays.add(day);
    sessionsByWeek[weekStart] = (sessionsByWeek[weekStart] ?? 0) + 1;
    volumeByWeek[weekStart] = (volumeByWeek[weekStart] ?? 0) + session.volume;

    totalVolumeKg += session.volume;
    totalSets += session.completedSets;
    totalDuration += session.duration;

    if (weekStart == currentWeekStart) {
      weeklyAttendance++;
      weeklyVolumeKg += session.volume;
    } else if (weekStart == previousWeekStart) {
      previousWeekVolumeKg += session.volume;
    }
    if (!day.isBefore(currentMonthStart) && day.isBefore(nextMonthStart)) {
      monthlyAttendance++;
    }
  }

  // Racha actual en semanas consecutivas con al menos una sesión.
  var currentStreakWeeks = 0;
  var cursor = sessionsByWeek.containsKey(currentWeekStart)
      ? currentWeekStart
      : previousWeekStart;
  while ((sessionsByWeek[cursor] ?? 0) > 0) {
    currentStreakWeeks++;
    cursor = cursor.subtract(const Duration(days: 7));
  }

  // Mejor racha histórica en semanas consecutivas.
  final activeWeeks = sessionsByWeek.keys.toList()..sort();
  var bestStreakWeeks = 0;
  var runningStreak = 0;
  DateTime? prevWeek;
  for (final week in activeWeeks) {
    if (prevWeek != null && week.difference(prevWeek).inDays == 7) {
      runningStreak++;
    } else {
      runningStreak = 1;
    }
    bestStreakWeeks = math.max(bestStreakWeeks, runningStreak);
    prevWeek = week;
  }

  final buckets = <WeeklyVolumeBucket>[];
  for (var i = weeksCount - 1; i >= 0; i--) {
    final weekStart = currentWeekStart.subtract(Duration(days: i * 7));
    buckets.add(
      WeeklyVolumeBucket(
        weekStart: weekStart,
        label: _formatShortDayMonth(weekStart),
        volumeKg: volumeByWeek[weekStart] ?? 0,
        sessions: sessionsByWeek[weekStart] ?? 0,
      ),
    );
  }

  final records = computePersonalRecords(sessions);

  return WorkoutStats(
    totalSessions: sessions.length,
    weeklyAttendance: weeklyAttendance,
    weeklyGoal: weeklyGoal,
    monthlyAttendance: monthlyAttendance,
    currentStreakWeeks: currentStreakWeeks,
    bestStreakWeeks: bestStreakWeeks,
    totalVolumeKg: totalVolumeKg,
    weeklyVolumeKg: weeklyVolumeKg,
    previousWeekVolumeKg: previousWeekVolumeKg,
    totalSets: totalSets,
    totalDuration: totalDuration,
    weeklyVolume: buckets,
    trainedDays: trainedDays,
    personalRecordsCount: records.length,
  );
}

/// Genera sesiones de demostración realistas en español relativas a [now].
List<WorkoutSummary> buildDemoWorkoutHistory({DateTime? now}) {
  final ref = now ?? DateTime.now();
  final baseDay = DateTime(ref.year, ref.month, ref.day, 18, 30);

  DateTime daysAgo(int days, {int hour = 18, int minute = 30}) {
    final d = baseDay.subtract(Duration(days: days));
    return DateTime(d.year, d.month, d.day, hour, minute);
  }

  WorkoutSummary buildSession({
    required String routineId,
    required String routineName,
    required DateTime completedAt,
    required Duration duration,
    required List<WorkoutSummaryExercise> exercises,
    int? totalSets,
    double? personalRecord,
    String? personalRecordExerciseName,
    String? notes,
  }) {
    final completedSets = exercises.fold<int>(
      0,
      (sum, e) => sum + e.completedSets,
    );
    final volume = exercises.fold<double>(0, (sum, e) => sum + e.volume);
    return WorkoutSummary(
      routineId: routineId,
      routineName: routineName,
      duration: duration,
      completedSets: completedSets,
      totalSets: totalSets ?? completedSets,
      volume: volume,
      exercises: exercises,
      completedAt: completedAt,
      personalRecord: personalRecord,
      personalRecordExerciseName: personalRecordExerciseName,
      notes: notes,
    );
  }

  return _sortSessions([
    buildSession(
      routineId: 'demo-legs',
      routineName: 'Rutina de Cuádriceps',
      completedAt: daysAgo(0, hour: 9, minute: 15),
      duration: const Duration(minutes: 56),
      exercises: const [
        WorkoutSummaryExercise(
          id: 'glutes/barbell-full-squat',
          name: 'Sentadilla con barra',
          completedSets: 4,
          volume: 1920,
        ),
        WorkoutSummaryExercise(
          id: 'glutes/sled-45-leg-press',
          name: 'Prensa de piernas',
          completedSets: 3,
          volume: 2550,
        ),
        WorkoutSummaryExercise(
          id: 'quads/lever-leg-extension',
          name: 'Extensión de cuádriceps',
          completedSets: 3,
          volume: 1080,
        ),
        WorkoutSummaryExercise(
          id: 'glutes/sled-hack-squat',
          name: 'Sentadilla Hack',
          completedSets: 3,
          volume: 1200,
        ),
      ],
      personalRecord: 40.0,
      personalRecordExerciseName: 'Sentadilla Hack',
      notes: 'Buen control excéntrico en Sentadilla Hack.',
    ),
    buildSession(
      routineId: 'demo-back',
      routineName: 'Rutina de Espalda y Bíceps',
      completedAt: daysAgo(2, hour: 19, minute: 5),
      duration: const Duration(minutes: 49),
      exercises: const [
        WorkoutSummaryExercise(
          id: 'lats/cable-pulldown',
          name: 'Jalón al pecho en polea',
          completedSets: 4,
          volume: 1800,
        ),
        WorkoutSummaryExercise(
          id: 'upper-back/barbell-bent-over-row',
          name: 'Remo con barra',
          completedSets: 3,
          volume: 1320,
        ),
        WorkoutSummaryExercise(
          id: 'biceps/dumbbell-alternate-biceps-curl',
          name: 'Curl de bíceps con mancuernas',
          completedSets: 3,
          volume: 864,
        ),
        WorkoutSummaryExercise(
          id: 'delts/cable-rear-delt-row-with-rope',
          name: 'Face pull en polea',
          completedSets: 3,
          volume: 900,
        ),
      ],
      personalRecord: 45.0,
      personalRecordExerciseName: 'Jalón al pecho en polea',
    ),
    buildSession(
      routineId: 'demo-full',
      routineName: 'Rutina de Cuerpo Completo',
      completedAt: daysAgo(4, hour: 18, minute: 40),
      duration: const Duration(minutes: 52),
      exercises: const [
        WorkoutSummaryExercise(
          id: 'pectorals/barbell-bench-press',
          name: 'Press de banca con barra',
          completedSets: 4,
          volume: 1520,
        ),
        WorkoutSummaryExercise(
          id: 'glutes/barbell-full-squat',
          name: 'Sentadilla con barra',
          completedSets: 3,
          volume: 1650,
        ),
        WorkoutSummaryExercise(
          id: 'lats/cable-pulldown',
          name: 'Jalón al pecho en polea',
          completedSets: 3,
          volume: 1260,
        ),
        WorkoutSummaryExercise(
          id: 'biceps/dumbbell-alternate-biceps-curl',
          name: 'Curl de bíceps con mancuernas',
          completedSets: 3,
          volume: 792,
        ),
      ],
      personalRecord: 47.5,
      personalRecordExerciseName: 'Press de banca con barra',
      notes: 'Subida limpia en press de banca.',
    ),
    buildSession(
      routineId: 'demo-legs',
      routineName: 'Rutina de Cuádriceps',
      completedAt: daysAgo(7, hour: 17, minute: 50),
      duration: const Duration(minutes: 54),
      exercises: const [
        WorkoutSummaryExercise(
          id: 'glutes/barbell-full-squat',
          name: 'Sentadilla con barra',
          completedSets: 4,
          volume: 1800,
        ),
        WorkoutSummaryExercise(
          id: 'glutes/sled-45-leg-press',
          name: 'Prensa de piernas',
          completedSets: 3,
          volume: 2400,
        ),
        WorkoutSummaryExercise(
          id: 'quads/lever-leg-extension',
          name: 'Extensión de cuádriceps',
          completedSets: 3,
          volume: 990,
        ),
        WorkoutSummaryExercise(
          id: 'glutes/sled-hack-squat',
          name: 'Sentadilla Hack',
          completedSets: 3,
          volume: 1125,
        ),
      ],
      personalRecord: 60.0,
      personalRecordExerciseName: 'Sentadilla con barra',
    ),
    buildSession(
      routineId: 'demo-back',
      routineName: 'Rutina de Espalda y Bíceps',
      completedAt: daysAgo(9, hour: 19, minute: 10),
      duration: const Duration(minutes: 47),
      exercises: const [
        WorkoutSummaryExercise(
          id: 'lats/cable-pulldown',
          name: 'Jalón al pecho en polea',
          completedSets: 3,
          volume: 1275,
        ),
        WorkoutSummaryExercise(
          id: 'upper-back/barbell-bent-over-row',
          name: 'Remo con barra',
          completedSets: 3,
          volume: 1260,
        ),
        WorkoutSummaryExercise(
          id: 'biceps/dumbbell-alternate-biceps-curl',
          name: 'Curl de bíceps con mancuernas',
          completedSets: 3,
          volume: 864,
        ),
        WorkoutSummaryExercise(
          id: 'delts/cable-rear-delt-row-with-rope',
          name: 'Face pull en polea',
          completedSets: 3,
          volume: 840,
        ),
      ],
      personalRecord: 52.5,
      personalRecordExerciseName: 'Remo con barra',
    ),
    buildSession(
      routineId: 'demo-full',
      routineName: 'Rutina de Cuerpo Completo',
      completedAt: daysAgo(11, hour: 18, minute: 20),
      duration: const Duration(minutes: 50),
      exercises: const [
        WorkoutSummaryExercise(
          id: 'pectorals/barbell-bench-press',
          name: 'Press de banca con barra',
          completedSets: 3,
          volume: 1350,
        ),
        WorkoutSummaryExercise(
          id: 'glutes/barbell-full-squat',
          name: 'Sentadilla con barra',
          completedSets: 3,
          volume: 1575,
        ),
        WorkoutSummaryExercise(
          id: 'lats/cable-pulldown',
          name: 'Jalón al pecho en polea',
          completedSets: 3,
          volume: 1200,
        ),
        WorkoutSummaryExercise(
          id: 'biceps/dumbbell-alternate-biceps-curl',
          name: 'Curl de bíceps con mancuernas',
          completedSets: 3,
          volume: 720,
        ),
      ],
    ),
    buildSession(
      routineId: 'demo-legs',
      routineName: 'Rutina de Cuádriceps',
      completedAt: daysAgo(14, hour: 18, minute: 0),
      duration: const Duration(minutes: 55),
      exercises: const [
        WorkoutSummaryExercise(
          id: 'glutes/barbell-full-squat',
          name: 'Sentadilla con barra',
          completedSets: 4,
          volume: 1760,
        ),
        WorkoutSummaryExercise(
          id: 'glutes/sled-45-leg-press',
          name: 'Prensa de piernas',
          completedSets: 3,
          volume: 2340,
        ),
        WorkoutSummaryExercise(
          id: 'quads/lever-leg-extension',
          name: 'Extensión de cuádriceps',
          completedSets: 3,
          volume: 945,
        ),
        WorkoutSummaryExercise(
          id: 'glutes/sled-hack-squat',
          name: 'Sentadilla Hack',
          completedSets: 3,
          volume: 1050,
        ),
      ],
      personalRecord: 55.0,
      personalRecordExerciseName: 'Sentadilla con barra',
    ),
    buildSession(
      routineId: 'demo-back',
      routineName: 'Rutina de Espalda y Bíceps',
      completedAt: daysAgo(16, hour: 19, minute: 0),
      duration: const Duration(minutes: 45),
      exercises: const [
        WorkoutSummaryExercise(
          id: 'lats/cable-pulldown',
          name: 'Jalón al pecho en polea',
          completedSets: 3,
          volume: 1200,
        ),
        WorkoutSummaryExercise(
          id: 'upper-back/barbell-bent-over-row',
          name: 'Remo con barra',
          completedSets: 3,
          volume: 1200,
        ),
        WorkoutSummaryExercise(
          id: 'biceps/dumbbell-alternate-biceps-curl',
          name: 'Curl de bíceps con mancuernas',
          completedSets: 3,
          volume: 792,
        ),
        WorkoutSummaryExercise(
          id: 'delts/cable-rear-delt-row-with-rope',
          name: 'Face pull en polea',
          completedSets: 3,
          volume: 810,
        ),
      ],
    ),
    buildSession(
      routineId: 'demo-full',
      routineName: 'Rutina de Cuerpo Completo',
      completedAt: daysAgo(19, hour: 18, minute: 15),
      duration: const Duration(minutes: 48),
      exercises: const [
        WorkoutSummaryExercise(
          id: 'pectorals/barbell-bench-press',
          name: 'Press de banca con barra',
          completedSets: 3,
          volume: 1200,
        ),
        WorkoutSummaryExercise(
          id: 'glutes/barbell-full-squat',
          name: 'Sentadilla con barra',
          completedSets: 3,
          volume: 1500,
        ),
        WorkoutSummaryExercise(
          id: 'lats/cable-pulldown',
          name: 'Jalón al pecho en polea',
          completedSets: 3,
          volume: 1200,
        ),
        WorkoutSummaryExercise(
          id: 'biceps/dumbbell-alternate-biceps-curl',
          name: 'Curl de bíceps con mancuernas',
          completedSets: 3,
          volume: 720,
        ),
      ],
      personalRecord: 45.0,
      personalRecordExerciseName: 'Press de banca con barra',
    ),
    buildSession(
      routineId: 'demo-legs',
      routineName: 'Rutina de Cuádriceps',
      completedAt: daysAgo(21, hour: 17, minute: 45),
      duration: const Duration(minutes: 51),
      exercises: const [
        WorkoutSummaryExercise(
          id: 'glutes/barbell-full-squat',
          name: 'Sentadilla con barra',
          completedSets: 3,
          volume: 1500,
        ),
        WorkoutSummaryExercise(
          id: 'glutes/sled-45-leg-press',
          name: 'Prensa de piernas',
          completedSets: 3,
          volume: 2160,
        ),
        WorkoutSummaryExercise(
          id: 'quads/lever-leg-extension',
          name: 'Extensión de cuádriceps',
          completedSets: 3,
          volume: 900,
        ),
        WorkoutSummaryExercise(
          id: 'glutes/sled-hack-squat',
          name: 'Sentadilla Hack',
          completedSets: 3,
          volume: 1020,
        ),
      ],
      personalRecord: 35.0,
      personalRecordExerciseName: 'Sentadilla Hack',
    ),
    buildSession(
      routineId: 'demo-back',
      routineName: 'Rutina de Espalda y Bíceps',
      completedAt: daysAgo(24, hour: 19, minute: 20),
      duration: const Duration(minutes: 44),
      exercises: const [
        WorkoutSummaryExercise(
          id: 'lats/cable-pulldown',
          name: 'Jalón al pecho en polea',
          completedSets: 3,
          volume: 1140,
        ),
        WorkoutSummaryExercise(
          id: 'upper-back/barbell-bent-over-row',
          name: 'Remo con barra',
          completedSets: 3,
          volume: 1152,
        ),
        WorkoutSummaryExercise(
          id: 'biceps/dumbbell-alternate-biceps-curl',
          name: 'Curl de bíceps con mancuernas',
          completedSets: 3,
          volume: 720,
        ),
        WorkoutSummaryExercise(
          id: 'delts/cable-rear-delt-row-with-rope',
          name: 'Face pull en polea',
          completedSets: 3,
          volume: 750,
        ),
      ],
      personalRecord: 40.0,
      personalRecordExerciseName: 'Jalón al pecho en polea',
    ),
  ]);
}

/// Genera pesajes demo coherentes con un perfil actual de 78.0 kg y meta de 70.0 kg.
List<BodyWeightEntry> buildDemoBodyWeightLog({DateTime? now}) {
  final ref = now ?? DateTime.now();
  final base = DateTime(ref.year, ref.month, ref.day, 7, 30);
  const samples = <(int daysAgo, double weight, String? note)>[
    (0, 78.0, 'En ayunas'),
    (6, 78.4, null),
    (12, 78.9, 'Post-descarga'),
    (19, 79.3, null),
    (26, 79.8, null),
    (33, 80.2, null),
    (40, 80.7, null),
    (47, 81.2, 'Inicio del ciclo'),
  ];
  return [
    for (final (daysAgo, weight, note) in samples)
      BodyWeightEntry(
        id: 'demo-bw-$daysAgo',
        date: base.subtract(Duration(days: daysAgo)),
        weightKg: weight,
        note: note,
      ),
  ];
}

List<WorkoutSummary> _sortSessions(List<WorkoutSummary> items) {
  final copy = [...items];
  copy.sort((a, b) {
    final aTime = a.completedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    final bTime = b.completedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    return bTime.compareTo(aTime);
  });
  return copy;
}

List<BodyWeightEntry> _sortWeights(List<BodyWeightEntry> items) {
  final copy = [...items]..sort((a, b) => b.date.compareTo(a.date));
  return copy;
}

DateTime _dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime _startOfIsoWeek(DateTime value) {
  final day = _dateOnly(value);
  return day.subtract(Duration(days: day.weekday - DateTime.monday));
}

const _shortMonths = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

String _formatShortDayMonth(DateTime date) =>
    '${date.day} ${_shortMonths[date.month - 1]}';
