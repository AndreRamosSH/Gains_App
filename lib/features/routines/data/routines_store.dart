import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/routine_models.dart';

final exerciseCatalogProvider = FutureProvider<List<Exercise>>((ref) async {
  final json = await rootBundle.loadString('assets/catalog/exercises_es.json');
  return (jsonDecode(json) as List<dynamic>)
      .map((item) => Exercise.fromJson(item as Map<String, dynamic>))
      .toList(growable: false);
});

final routinesProvider = StateNotifierProvider<RoutinesStore, List<Routine>>(
  (ref) => RoutinesStore(),
);

class RoutinesStore extends StateNotifier<List<Routine>> {
  RoutinesStore() : super(_demoRoutines);

  void save(Routine routine) {
    final index = state.indexWhere((r) => r.id == routine.id);
    if (index == -1) {
      state = [routine, ...state];
    } else {
      final updated = [...state];
      updated[index] = routine;
      state = updated;
    }
  }

  void remove(String id) =>
      state = state.where((routine) => routine.id != id).toList();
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
