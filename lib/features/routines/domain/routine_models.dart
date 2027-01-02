/// Modelos de dominio para ejercicios y rutinas de entrenamiento.
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.muscle,
    required this.bodyPart,
    required this.equipment,
    this.instructions = const [],
  });
  final String id, name, muscle, bodyPart, equipment;
  final List<String> instructions;

  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(
    id: json['id'] as String,
    name: json['name'] as String,
    muscle: json['muscle'] as String,
    bodyPart: json['bodyPart'] as String,
    equipment: json['equipment'] as String,
    instructions: (json['instructions'] as List<dynamic>? ?? []).cast<String>(),
  );

  String get muscleLabel => switch (muscle) {
    'pectorals' => 'Pecho',
    'lats' || 'upper-back' || 'traps' || 'spine' => 'Espalda',
    'biceps' || 'triceps' || 'forearms' => 'Brazos',
    'delts' => 'Hombros',
    'abs' || 'serratus-anterior' => 'Core',
    'cardio' => 'Cardio',
    _ => 'Piernas',
  };
  String get equipmentLabel => switch (equipment) {
    'cable' => 'Polea',
    'machine' || 'lever' || 'smith' => 'Máquina',
    'barbell' || 'dumbbell' || 'ez-bar' || 'kettlebell' => 'Pesas',
    'bodyweight' => 'Peso libre',
    'band' => 'Banda',
    _ => 'Otro',
  };
}

class RoutineExercise {
  const RoutineExercise({
    required this.exercise,
    this.sets = 3,
    this.reps = 10,
    this.weight = 0,
    this.restSeconds = 90,
    this.loadType = 'Barra',
  });
  final Exercise exercise;
  final int sets, reps, restSeconds;
  final double weight;
  final String loadType;

  RoutineExercise copyWith({
    int? sets,
    int? reps,
    double? weight,
    int? restSeconds,
    String? loadType,
  }) => RoutineExercise(
    exercise: exercise,
    sets: sets ?? this.sets,
    reps: reps ?? this.reps,
    weight: weight ?? this.weight,
    restSeconds: restSeconds ?? this.restSeconds,
    loadType: loadType ?? this.loadType,
  );
}

class Routine {
  const Routine({
    required this.id,
    required this.name,
    required this.focus,
    required this.exercises,
  });
  final String id, name;
  final List<String> focus;
  final List<RoutineExercise> exercises;
  int get totalSets =>
      exercises.fold(0, (total, exercise) => total + exercise.sets);

  Routine copyWith({
    String? name,
    List<String>? focus,
    List<RoutineExercise>? exercises,
  }) => Routine(
    id: id,
    name: name ?? this.name,
    focus: focus ?? this.focus,
    exercises: exercises ?? this.exercises,
  );
}
