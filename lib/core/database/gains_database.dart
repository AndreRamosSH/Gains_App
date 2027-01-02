import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'in_memory_executor.dart';
import 'tables.dart';

export 'tables.dart';

part 'gains_database.g.dart';

/// Base de datos SQLite local de Gains gestionada con Drift.
///
/// En dispositivos móviles/escritorio persiste en el directorio de documentos
/// de la app y en Flutter Web utiliza WASM (`sqlite3.wasm` + `drift_worker.js`).
@DriftDatabase(
  tables: [
    UserProfiles,
    UserSettingsTable,
    RoutinesTable,
    RoutineExercisesTable,
    WorkoutSessionsTable,
    WorkoutSessionExercisesTable,
    BodyWeightEntriesTable,
    ActiveWorkoutDraftsTable,
  ],
)
class GainsDatabase extends _$GainsDatabase {
  GainsDatabase([QueryExecutor? executor])
    : super(executor ?? _openDefaultConnection());

  /// Constructor en memoria para pruebas unitarias y de integración.
  factory GainsDatabase.inMemory() => GainsDatabase(openInMemoryExecutor());

  static QueryExecutor _openDefaultConnection() => driftDatabase(
    name: 'gains_db',
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  );

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.addColumn(
          userSettingsTable,
          userSettingsTable.homeCoachmarkSeen,
        );
        await m.addColumn(
          userSettingsTable,
          userSettingsTable.progressCoachmarkSeen,
        );
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Elimina todos los datos persistidos en una única transacción atómica.
  Future<void> clearAllData() => transaction(() async {
    await delete(activeWorkoutDraftsTable).go();
    await delete(workoutSessionExercisesTable).go();
    await delete(workoutSessionsTable).go();
    await delete(routineExercisesTable).go();
    await delete(routinesTable).go();
    await delete(bodyWeightEntriesTable).go();
    await delete(userSettingsTable).go();
    await delete(userProfiles).go();
  });
}
