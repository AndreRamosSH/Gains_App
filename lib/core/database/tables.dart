import 'package:drift/drift.dart';

/// Perfil único del usuario activo (fila singleton `id = 1`).
@DataClassName('UserProfileRow')
class UserProfiles extends Table {
  @override
  String get tableName => 'user_profiles';

  IntColumn get id => integer().withDefault(const Constant(1))();

  TextColumn get name => text()();

  TextColumn get avatar => text()();

  IntColumn get age => integer()();

  IntColumn get heightCm => integer()();

  RealColumn get weightKg => real()();

  RealColumn get targetWeightKg => real()();

  IntColumn get trainingDays => integer()();

  TextColumn get membershipExpiry =>
      text().withDefault(const Constant(''))();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => const ['CHECK (id = 1)'];
}

/// Preferencias globales de la aplicación (fila singleton `id = 1`).
@DataClassName('UserSettingsRow')
class UserSettingsTable extends Table {
  @override
  String get tableName => 'user_settings';

  IntColumn get id => integer().withDefault(const Constant(1))();

  /// Unidad de carga preferida: `'kg'` o `'lb'`.
  TextColumn get weightUnit => text().withDefault(const Constant('kg'))();

  IntColumn get restTimerSeconds => integer().withDefault(const Constant(90))();

  BoolColumn get autoStartRest => boolean().withDefault(const Constant(true))();

  BoolColumn get hapticFeedback =>
      boolean().withDefault(const Constant(true))();

  /// Tema visual: `'light'`, `'dark'` o `'system'`.
  TextColumn get themeMode => text().withDefault(const Constant('light'))();

  BoolColumn get coachmarkSeen =>
      boolean().withDefault(const Constant(false))();

  BoolColumn get homeCoachmarkSeen =>
      boolean().withDefault(const Constant(false))();

  BoolColumn get progressCoachmarkSeen =>
      boolean().withDefault(const Constant(false))();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => const [
    'CHECK (id = 1)',
    "CHECK (weight_unit IN ('kg', 'lb'))",
    "CHECK (theme_mode IN ('light', 'dark', 'system'))",
  ];
}

/// Rutinas creadas o personalizadas por el usuario.
@DataClassName('RoutineRow')
class RoutinesTable extends Table {
  @override
  String get tableName => 'routines';

  TextColumn get id => text()();

  TextColumn get name => text()();

  /// Lista de grupos musculares objetivo serializada como JSON (`["Pecho", ...]`).
  TextColumn get focusJson => text().withDefault(const Constant('[]'))();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Ejercicios configurados dentro de una rutina; se eliminan en cascada con su rutina.
@DataClassName('RoutineExerciseRow')
@TableIndex(
  name: 'idx_routine_exercises_routine_order',
  columns: {#routineId, #sortOrder},
)
class RoutineExercisesTable extends Table {
  @override
  String get tableName => 'routine_exercises';

  IntColumn get id => integer().autoIncrement()();

  TextColumn get routineId =>
      text().references(RoutinesTable, #id, onDelete: KeyAction.cascade)();

  TextColumn get exerciseId => text()();

  TextColumn get exerciseName => text()();

  TextColumn get muscle => text()();

  TextColumn get bodyPart => text()();

  TextColumn get equipment => text()();

  TextColumn get loadType => text().withDefault(const Constant('Barra'))();

  IntColumn get setsCount => integer().withDefault(const Constant(3))();

  IntColumn get reps => integer().withDefault(const Constant(10))();

  RealColumn get weightKg => real().withDefault(const Constant(0.0))();

  IntColumn get restSeconds => integer().withDefault(const Constant(90))();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

/// Sesiones de entrenamiento completadas registradas en el historial.
@DataClassName('WorkoutSessionRow')
@TableIndex(name: 'idx_workout_sessions_completed_at', columns: {#completedAt})
class WorkoutSessionsTable extends Table {
  @override
  String get tableName => 'workout_sessions';

  TextColumn get id => text()();

  /// Referencia lógica opcional a la rutina origen (sin cascada para preservar historial).
  TextColumn get routineId => text().nullable()();

  TextColumn get routineName => text()();

  DateTimeColumn get completedAt => dateTime()();

  IntColumn get durationSeconds => integer()();

  IntColumn get completedSets => integer()();

  IntColumn get totalSets => integer()();

  RealColumn get volumeKg => real()();

  RealColumn get personalRecordKg => real().nullable()();

  TextColumn get personalRecordExerciseName => text().nullable()();

  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Desglose por ejercicio de una sesión completada; se elimina en cascada con su sesión.
@DataClassName('WorkoutSessionExerciseRow')
@TableIndex(
  name: 'idx_workout_session_exercises_session_order',
  columns: {#sessionId, #sortOrder},
)
class WorkoutSessionExercisesTable extends Table {
  @override
  String get tableName => 'workout_session_exercises';

  IntColumn get id => integer().autoIncrement()();

  TextColumn get sessionId => text().references(
    WorkoutSessionsTable,
    #id,
    onDelete: KeyAction.cascade,
  )();

  TextColumn get exerciseId => text()();

  TextColumn get exerciseName => text()();

  IntColumn get completedSets => integer()();

  RealColumn get volumeKg => real()();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

/// Registros históricos de peso corporal (almacenados siempre en kg).
@DataClassName('BodyWeightEntryRow')
@TableIndex(name: 'idx_body_weight_entries_recorded_at', columns: {#recordedAt})
class BodyWeightEntriesTable extends Table {
  @override
  String get tableName => 'body_weight_entries';

  TextColumn get id => text()();

  DateTimeColumn get recordedAt => dateTime()();

  RealColumn get weightKg => real()();

  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Borrador único de entrenamiento activo para recuperación tras cierre (fila singleton `id = 1`).
@DataClassName('ActiveWorkoutDraftRow')
class ActiveWorkoutDraftsTable extends Table {
  @override
  String get tableName => 'active_workout_drafts';

  IntColumn get id => integer().withDefault(const Constant(1))();

  TextColumn get routineId => text().nullable()();

  TextColumn get routineName => text()();

  DateTimeColumn get startedAt => dateTime()();

  IntColumn get exerciseIndex => integer().withDefault(const Constant(0))();

  DateTimeColumn get restUntil => dateTime().nullable()();

  IntColumn get restBaseSeconds => integer().nullable()();

  BoolColumn get showLoad => boolean().withDefault(const Constant(false))();

  /// Estado serializado en JSON con los ejercicios y series del entrenamiento en curso.
  TextColumn get payloadJson => text()();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => const ['CHECK (id = 1)'];
}
