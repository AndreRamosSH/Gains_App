import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/database/gains_database.dart';
import '../domain/routine_models.dart';

final exerciseCatalogProvider = FutureProvider<List<Exercise>>((ref) async {
  final json = await rootBundle.loadString('assets/catalog/exercises_es.json');
  return (jsonDecode(json) as List<dynamic>)
      .map((item) => Exercise.fromJson(item as Map<String, dynamic>))
      .toList(growable: false);
});

/// Rutinas del usuario respaldadas por Drift (`RoutinesTable` + `RoutineExercisesTable`).
///
/// Inicia vacío (`const []`) para un arranque limpio hasta hidratar desde Drift
/// o cargar explícitamente los datos demo.
final routinesProvider = StateNotifierProvider<RoutinesStore, List<Routine>>(
  (ref) => RoutinesStore(database: ref.watch(gainsDatabaseProvider)),
);

/// Devuelve las 4 rutinas de demostración listas para carga bajo demanda.
List<Routine> buildDemoRoutines() => List<Routine>.unmodifiable(_demoRoutines);

class RoutinesStore extends StateNotifier<List<Routine>> {
  RoutinesStore({GainsDatabase? database, List<Routine>? initial})
    : _db = database,
      super(initial == null ? const [] : List<Routine>.unmodifiable(initial));

  final GainsDatabase? _db;
  Future<void> _writeQueue = Future<void>.value();

  /// Espera a que concluyan todas las escrituras pendientes en Drift.
  Future<void> flush() => _writeQueue;

  /// Hidrata rutinas y sus ejercicios ordenados por `sortOrder`. Es idempotente.
  Future<void> hydrate() async {
    final db = _db;
    if (db == null) return;
    await _writeQueue;
    if (!mounted) return;

    final routineRows =
        await (db.select(db.routinesTable)..orderBy([
              (t) => OrderingTerm.asc(t.sortOrder),
              (t) => OrderingTerm.desc(t.createdAt),
            ]))
            .get();
    final exerciseRows =
        await (db.select(db.routineExercisesTable)..orderBy([
              (t) => OrderingTerm.asc(t.sortOrder),
              (t) => OrderingTerm.asc(t.id),
            ]))
            .get();
    if (!mounted) return;

    final exercisesByRoutine = <String, List<RoutineExercise>>{};
    for (final row in exerciseRows) {
      exercisesByRoutine
          .putIfAbsent(row.routineId, () => <RoutineExercise>[])
          .add(
            RoutineExercise(
              exercise: Exercise(
                id: row.exerciseId,
                name: row.exerciseName,
                muscle: row.muscle,
                bodyPart: row.bodyPart,
                equipment: row.equipment,
              ),
              sets: row.setsCount,
              reps: row.reps,
              weight: row.weightKg,
              restSeconds: row.restSeconds,
              loadType: row.loadType,
            ),
          );
    }

    state = [
      for (final row in routineRows)
        Routine(
          id: row.id,
          name: row.name,
          focus: _decodeFocus(row.focusJson),
          exercises: List<RoutineExercise>.unmodifiable(
            exercisesByRoutine[row.id] ?? const <RoutineExercise>[],
          ),
        ),
    ];
  }

  /// Guarda o actualiza [routine] de forma optimista y atómica en Drift.
  Future<void> save(Routine routine) {
    final index = state.indexWhere((r) => r.id == routine.id);
    final bool isNew = index == -1;
    final List<Routine> nextState;
    if (isNew) {
      nextState = [routine, ...state];
    } else {
      nextState = [...state];
      nextState[index] = routine;
    }
    state = nextState;

    final orderSnapshot = [for (final r in nextState) r.id];
    final targetOrder = isNew ? 0 : index;
    return _enqueueWrite((db) async {
      await db.transaction(() async {
        final now = DateTime.now();
        await db
            .into(db.routinesTable)
            .insertOnConflictUpdate(
              RoutinesTableCompanion(
                id: Value(routine.id),
                name: Value(routine.name),
                focusJson: Value(jsonEncode(routine.focus)),
                sortOrder: Value(targetOrder),
                updatedAt: Value(now),
              ),
            );
        if (isNew && orderSnapshot.length > 1) {
          for (var i = 1; i < orderSnapshot.length; i++) {
            await (db.update(
              db.routinesTable,
            )..where((t) => t.id.equals(orderSnapshot[i]))).write(
              RoutinesTableCompanion(sortOrder: Value(i)),
            );
          }
        }
        await (db.delete(
          db.routineExercisesTable,
        )..where((t) => t.routineId.equals(routine.id))).go();
        if (routine.exercises.isNotEmpty) {
          await db.batch((batch) {
            batch.insertAll(db.routineExercisesTable, [
              for (var i = 0; i < routine.exercises.length; i++)
                _exerciseCompanion(
                  routineId: routine.id,
                  item: routine.exercises[i],
                  sortOrder: i,
                ),
            ]);
          });
        }
      });
    });
  }

  /// Elimina una rutina por [id] en memoria y en Drift (en cascada sus ejercicios).
  Future<void> remove(String id) {
    final nextState = state
        .where((routine) => routine.id != id)
        .toList(growable: false);
    state = nextState;

    final orderSnapshot = [for (final r in nextState) r.id];
    return _enqueueWrite((db) async {
      await db.transaction(() async {
        await (db.delete(
          db.routinesTable,
        )..where((t) => t.id.equals(id))).go();
        for (var i = 0; i < orderSnapshot.length; i++) {
          await (db.update(
            db.routinesTable,
          )..where((t) => t.id.equals(orderSnapshot[i]))).write(
            RoutinesTableCompanion(sortOrder: Value(i)),
          );
        }
      });
    });
  }

  /// Inserta y refleja las 4 rutinas de demostración (idempotente por ID).
  Future<void> loadDemoRoutines() {
    final demoIds = _demoRoutines.map((r) => r.id).toSet();
    final customRoutines = state
        .where((routine) => !demoIds.contains(routine.id))
        .toList(growable: false);
    final nextState = <Routine>[...customRoutines, ..._demoRoutines];
    state = nextState;

    final customCount = customRoutines.length;
    return _enqueueWrite((db) async {
      await db.transaction(() async {
        final now = DateTime.now();
        for (var i = 0; i < customRoutines.length; i++) {
          await (db.update(
            db.routinesTable,
          )..where((t) => t.id.equals(customRoutines[i].id))).write(
            RoutinesTableCompanion(sortOrder: Value(i)),
          );
        }
        for (var i = 0; i < _demoRoutines.length; i++) {
          final routine = _demoRoutines[i];
          await db
              .into(db.routinesTable)
              .insertOnConflictUpdate(
                RoutinesTableCompanion(
                  id: Value(routine.id),
                  name: Value(routine.name),
                  focusJson: Value(jsonEncode(routine.focus)),
                  sortOrder: Value(customCount + i),
                  updatedAt: Value(now),
                ),
              );
          await (db.delete(
            db.routineExercisesTable,
          )..where((t) => t.routineId.equals(routine.id))).go();
          if (routine.exercises.isNotEmpty) {
            await db.batch((batch) {
              batch.insertAll(db.routineExercisesTable, [
                for (var j = 0; j < routine.exercises.length; j++)
                  _exerciseCompanion(
                    routineId: routine.id,
                    item: routine.exercises[j],
                    sortOrder: j,
                  ),
              ]);
            });
          }
        }
      });
    });
  }

  /// Elimina todas las rutinas en memoria y en Drift.
  Future<void> clearAll() {
    state = const [];
    return _enqueueWrite((db) async {
      await db.transaction(() async {
        await db.delete(db.routineExercisesTable).go();
        await db.delete(db.routinesTable).go();
      });
    });
  }

  RoutineExercisesTableCompanion _exerciseCompanion({
    required String routineId,
    required RoutineExercise item,
    required int sortOrder,
  }) => RoutineExercisesTableCompanion.insert(
    routineId: routineId,
    exerciseId: item.exercise.id,
    exerciseName: item.exercise.name,
    muscle: item.exercise.muscle,
    bodyPart: item.exercise.bodyPart,
    equipment: item.exercise.equipment,
    loadType: Value(item.loadType),
    setsCount: Value(item.sets),
    reps: Value(item.reps),
    weightKg: Value(item.weight),
    restSeconds: Value(item.restSeconds),
    sortOrder: Value(sortOrder),
  );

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

List<String> _decodeFocus(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is List) {
      return decoded.whereType<String>().toList(growable: false);
    }
  } catch (_) {
    // JSON malformado: devolver lista vacía segura.
  }
  return const [];
}

const _back = Exercise(
  id: 'lats/cable-pulldown',
  name: 'Jalón al pecho en polea',
  muscle: 'lats',
  bodyPart: 'back',
  equipment: 'cable',
);
const _row = Exercise(
  id: 'upper-back/barbell-bent-over-row',
  name: 'Remo con barra',
  muscle: 'upper-back',
  bodyPart: 'back',
  equipment: 'barbell',
);
const _curl = Exercise(
  id: 'biceps/dumbbell-alternate-biceps-curl',
  name: 'Curl de bíceps con mancuernas',
  muscle: 'biceps',
  bodyPart: 'arms',
  equipment: 'dumbbell',
);
const _face = Exercise(
  id: 'delts/cable-rear-delt-row-with-rope',
  name: 'Face pull en polea',
  muscle: 'delts',
  bodyPart: 'shoulders',
  equipment: 'cable',
);
const _press = Exercise(
  id: 'pectorals/barbell-bench-press',
  name: 'Press de banca con barra',
  muscle: 'pectorals',
  bodyPart: 'chest',
  equipment: 'barbell',
);
const _squat = Exercise(
  id: 'glutes/barbell-full-squat',
  name: 'Sentadilla con barra',
  muscle: 'glutes',
  bodyPart: 'legs',
  equipment: 'barbell',
);
const _legPress = Exercise(
  id: 'glutes/sled-45-leg-press',
  name: 'Prensa de piernas',
  muscle: 'glutes',
  bodyPart: 'legs',
  equipment: 'lever',
);
const _legExtension = Exercise(
  id: 'quads/lever-leg-extension',
  name: 'Extensión de cuádriceps',
  muscle: 'quads',
  bodyPart: 'legs',
  equipment: 'lever',
);
const _hack = Exercise(
  id: 'glutes/sled-hack-squat',
  name: 'Sentadilla Hack',
  muscle: 'glutes',
  bodyPart: 'legs',
  equipment: 'lever',
);

final _demoRoutines = <Routine>[
  Routine(
    id: 'demo-full',
    name: 'Rutina de Cuerpo Completo',
    focus: const ['Full Body'],
    exercises: const [
      RoutineExercise(exercise: _press, weight: 40),
      RoutineExercise(exercise: _squat, weight: 50),
      RoutineExercise(exercise: _back, weight: 40, loadType: 'Polea'),
      RoutineExercise(exercise: _curl, weight: 12, loadType: 'Mancuernas'),
    ],
  ),
  Routine(
    id: 'demo-legs',
    name: 'Rutina de Cuádriceps',
    focus: const ['Piernas'],
    exercises: const [
      RoutineExercise(exercise: _squat, weight: 50),
      RoutineExercise(exercise: _legPress, weight: 80, loadType: 'Máquina'),
      RoutineExercise(exercise: _legExtension, weight: 30, loadType: 'Máquina'),
      RoutineExercise(exercise: _hack, weight: 40, loadType: 'Máquina'),
    ],
  ),
  Routine(
    id: 'demo-back',
    name: 'Rutina de Espalda y Bíceps',
    focus: const ['Espalda', 'Bíceps'],
    exercises: const [
      RoutineExercise(exercise: _back, weight: 40, loadType: 'Polea'),
      RoutineExercise(exercise: _row, reps: 8, weight: 50),
      RoutineExercise(
        exercise: _curl,
        reps: 12,
        weight: 12,
        loadType: 'Mancuernas',
      ),
      RoutineExercise(exercise: _face, reps: 15, weight: 20, loadType: 'Polea'),
    ],
  ),
  Routine(
    id: 'demo-cardio',
    name: 'Rutina de Cardio',
    focus: const ['Cardio'],
    exercises: const [
      RoutineExercise(exercise: _squat),
      RoutineExercise(exercise: _back, loadType: 'Polea'),
    ],
  ),
];
