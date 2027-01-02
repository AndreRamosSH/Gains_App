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

/// Historial completo de sesiones respaldado por Drift
/// (`WorkoutSessionsTable` + `WorkoutSessionExercisesTable`).
///
/// Inicia vacío (`const []`) para un arranque limpio hasta hidratar desde Drift
/// o cargar explícitamente los datos demo vía `WorkoutHistoryStore.loadDemoData()`.
final workoutHistoryProvider =
    StateNotifierProvider<WorkoutHistoryStore, List<WorkoutSummary>>(
      (ref) => WorkoutHistoryStore(database: ref.watch(gainsDatabaseProvider)),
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
  return computeWorkoutStats(history, weeklyGoal: weeklyGoal);
});

class WorkoutHistoryStore extends StateNotifier<List<WorkoutSummary>> {
  WorkoutHistoryStore({
    List<WorkoutSummary>? initial,
    DateTime Function()? now,
    GainsDatabase? database,
  }) : _now = now ?? DateTime.now,
       _db = database,
       super(_sortSessions(initial ?? const []));

  final DateTime Function() _now;
  final GainsDatabase? _db;
  Future<void> _writeQueue = Future<void>.value();
  int _counter = 0;

  /// Espera a que concluyan todas las escrituras pendientes en Drift.
  Future<void> flush() => _writeQueue;

  /// Hidrata sesiones y sus ejercicios ordenados desde Drift. Es idempotente.
  Future<void> hydrate() async {
    final db = _db;
    if (db == null) return;
    await _writeQueue;
    if (!mounted) return;

    final sessionRows = await (db.select(
      db.workoutSessionsTable,
    )..orderBy([(t) => OrderingTerm.desc(t.completedAt)])).get();
    final exerciseRows =
        await (db.select(db.workoutSessionExercisesTable)..orderBy([
              (t) => OrderingTerm.asc(t.sortOrder),
              (t) => OrderingTerm.asc(t.id),
            ]))
            .get();
    if (!mounted) return;

    final exercisesBySession = <String, List<WorkoutSummaryExercise>>{};
    for (final row in exerciseRows) {
      exercisesBySession
          .putIfAbsent(row.sessionId, () => <WorkoutSummaryExercise>[])
          .add(
            WorkoutSummaryExercise(
              id: row.exerciseId,
              name: row.exerciseName,
              completedSets: row.completedSets,
              volume: row.volumeKg,
            ),
          );
    }

    state = _sortSessions([
      for (final row in sessionRows)
        WorkoutSummary(
          id: row.id,
          routineId: row.routineId,
          routineName: row.routineName,
          duration: Duration(seconds: row.durationSeconds),
          completedSets: row.completedSets,
          totalSets: row.totalSets,
          volume: row.volumeKg,
          exercises: List<WorkoutSummaryExercise>.unmodifiable(
            exercisesBySession[row.id] ?? const <WorkoutSummaryExercise>[],
          ),
          personalRecord: row.personalRecordKg,
          personalRecordExerciseName: row.personalRecordExerciseName,
          completedAt: row.completedAt,
          notes: row.notes,
        ),
    ]);
  }

  /// Agrega [summary] en memoria y lo persiste atómicamente en Drift.
  Future<void> addSession(WorkoutSummary summary) {
    final completedAt = summary.completedAt ?? _now();
    final trimmedId = summary.id?.trim();
    final sessionId = (trimmedId == null || trimmedId.isEmpty)
        ? _nextSessionId(completedAt)
        : trimmedId;
    final normalized = WorkoutSummary(
      id: sessionId,
      routineName: summary.routineName,
      duration: summary.duration,
      completedSets: summary.completedSets,
      volume: summary.volume,
      exercises: List<WorkoutSummaryExercise>.unmodifiable(summary.exercises),
      personalRecord: summary.personalRecord,
      personalRecordExerciseName: summary.personalRecordExerciseName,
      completedAt: completedAt,
      routineId: summary.routineId,
      totalSets: summary.totalSets ?? summary.completedSets,
      notes: summary.notes,
    );
    final existingIndex = state.indexWhere((item) => item.id == sessionId);
    final List<WorkoutSummary> nextState;
    if (existingIndex != -1) {
      nextState = [...state];
      nextState[existingIndex] = normalized;
    } else {
      nextState = [normalized, ...state];
    }
    state = _sortSessions(nextState);

    return _enqueueWrite((db) async {
      await db.transaction(() async {
        await _persistSession(db, normalized);
      });
    });
  }

  /// Elimina [target] en memoria y en Drift (borrando en cascada sus ejercicios).
  Future<void> removeSession(WorkoutSummary target) {
    if (target.id != null) {
      final idIndex = state.indexWhere((item) => item.id == target.id);
      if (idIndex != -1) {
        return removeSessionAt(idIndex);
      }
    }
    final index = state.indexWhere((item) => identical(item, target));
    if (index != -1) {
      return removeSessionAt(index);
    }
    final fallbackIndex = state.indexWhere(
      (item) =>
          item.routineName == target.routineName &&
          item.completedAt == target.completedAt &&
          item.completedSets == target.completedSets &&
          item.volume == target.volume,
    );
    if (fallbackIndex != -1) {
      return removeSessionAt(fallbackIndex);
    }
    final targetId = target.id;
    if (targetId != null) {
      return _enqueueWrite((db) async {
        await (db.delete(
          db.workoutSessionsTable,
        )..where((t) => t.id.equals(targetId))).go();
      });
    }
    return Future<void>.value();
  }

  /// Elimina la sesión en [index] en memoria y en Drift (en cascada sus ejercicios).
  Future<void> removeSessionAt(int index) {
    if (index < 0 || index >= state.length) return Future<void>.value();
    final removed = state[index];
    final updated = [...state]..removeAt(index);
    state = updated;
    final removedId = removed.id;
    if (removedId == null) return Future<void>.value();
    return _enqueueWrite((db) async {
      await (db.delete(
        db.workoutSessionsTable,
      )..where((t) => t.id.equals(removedId))).go();
    });
  }

  /// Limpia todo el historial en memoria y en Drift.
  Future<void> clearHistory() {
    state = const [];
    return _enqueueWrite((db) async {
      await db.transaction(() async {
        await db.delete(db.workoutSessionExercisesTable).go();
        await db.delete(db.workoutSessionsTable).go();
      });
    });
  }

  /// Añade las sesiones demo que falten, sin reemplazar sesiones del usuario.
  Future<void> loadDemoData() {
    final demoSessions = _sortSessions(buildDemoWorkoutHistory(now: _now()));
    final existingIds = state.map((session) => session.id).toSet();
    final missing = demoSessions
        .where((session) => !existingIds.contains(session.id))
        .toList(growable: false);
    if (missing.isEmpty) return Future<void>.value();
    state = _sortSessions([...state, ...missing]);
    return _enqueueWrite((db) async {
      await db.transaction(() async {
        for (final session in missing) {
          await _persistSession(db, session);
        }
      });
    });
  }

  Future<void> resetDemoData() => loadDemoData();

  String _nextSessionId(DateTime timestamp) {
    final existingIds = state.map((s) => s.id).whereType<String>().toSet();
    String candidate;
    do {
      _counter++;
      candidate = 'ws-${timestamp.millisecondsSinceEpoch}-$_counter';
    } while (existingIds.contains(candidate));
    return candidate;
  }

  Future<void> _persistSession(GainsDatabase db, WorkoutSummary session) async {
    final sessionId = session.id!;
    await db
        .into(db.workoutSessionsTable)
        .insertOnConflictUpdate(
          WorkoutSessionsTableCompanion.insert(
            id: sessionId,
            routineId: Value(session.routineId),
            routineName: session.routineName,
            completedAt: session.completedAt!,
            durationSeconds: session.duration.inSeconds,
            completedSets: session.completedSets,
            totalSets: session.totalSets ?? session.completedSets,
            volumeKg: session.volume,
            personalRecordKg: Value(session.personalRecord),
            personalRecordExerciseName: Value(
              session.personalRecordExerciseName,
            ),
            notes: Value(session.notes),
          ),
        );
    await (db.delete(
      db.workoutSessionExercisesTable,
    )..where((t) => t.sessionId.equals(sessionId))).go();
    if (session.exercises.isNotEmpty) {
      await db.batch((batch) {
        batch.insertAll(db.workoutSessionExercisesTable, [
          for (var i = 0; i < session.exercises.length; i++)
            WorkoutSessionExercisesTableCompanion.insert(
              sessionId: sessionId,
              exerciseId: session.exercises[i].id,
              exerciseName: session.exercises[i].name,
              completedSets: session.exercises[i].completedSets,
              volumeKg: session.exercises[i].volume,
              sortOrder: Value(i),
            ),
        ]);
      });
    }
  }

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
    final rows = await (db.select(
      db.bodyWeightEntriesTable,
    )..orderBy([(t) => OrderingTerm.desc(t.recordedAt)])).get();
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
    final trimmedNote = note?.trim();
    final normalizedNote = (trimmedNote == null || trimmedNote.isEmpty)
        ? null
        : trimmedNote;
    final existingIndex = state.indexWhere((e) => _dateOnly(e.date) == day);
    late final BodyWeightEntry persisted;
    if (existingIndex != -1) {
      final updated = [...state];
      persisted = BodyWeightEntry(
        id: updated[existingIndex].id,
        date: entryDate,
        weightKg: rounded,
        note: normalizedNote,
      );
      updated[existingIndex] = persisted;
      state = _sortWeights(updated);
    } else {
      _counter++;
      persisted = BodyWeightEntry(
        id: 'bw-${entryDate.millisecondsSinceEpoch}-$_counter',
        date: entryDate,
        weightKg: rounded,
        note: normalizedNote,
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
    final existingDays = state.map((entry) => _dateOnly(entry.date)).toSet();
    final existingIds = state.map((entry) => entry.id).toSet();
    final missing = demoEntries
        .where(
          (entry) =>
              !existingIds.contains(entry.id) &&
              !existingDays.contains(_dateOnly(entry.date)),
        )
        .toList(growable: false);
    if (missing.isEmpty) return Future<void>.value();
    state = _sortWeights([...state, ...missing]);
    return _enqueueWrite((db) async {
      await db.transaction(() async {
        await db.batch((batch) {
          batch.insertAll(db.bodyWeightEntriesTable, [
            for (final entry in missing)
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

  var demoIndex = 0;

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
    demoIndex++;
    final completedSets = exercises.fold<int>(
      0,
      (sum, e) => sum + e.completedSets,
    );
    final volume = exercises.fold<double>(0, (sum, e) => sum + e.volume);
    return WorkoutSummary(
      id: 'demo-session-$demoIndex',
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
