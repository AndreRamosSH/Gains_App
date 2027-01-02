import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gains/core/database/database_provider.dart';
import 'package:gains/core/database/gains_database.dart';

void main() {
  group('GainsDatabase en memoria', () {
    late GainsDatabase db;

    setUp(() {
      db = GainsDatabase.inMemory();
    });

    tearDown(() async {
      await db.close();
    });

    group('Esquema y configuración SQLite', () {
      test(
        'expone schemaVersion 2, tablas esperadas, índices y PRAGMA foreign_keys = ON',
        () async {
          expect(db.schemaVersion, 2);

          final foreignKeysRow = await db
              .customSelect('PRAGMA foreign_keys')
              .getSingle();
          expect(foreignKeysRow.read<int>('foreign_keys'), 1);

          final userVersionRow = await db
              .customSelect('PRAGMA user_version')
              .getSingle();
          expect(userVersionRow.read<int>('user_version'), 2);

          final tables = await db
              .customSelect(
                "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
              )
              .get();
          final tableNames = tables.map((r) => r.read<String>('name')).toSet();

          expect(
            tableNames,
            equals({
              'user_profiles',
              'user_settings',
              'routines',
              'routine_exercises',
              'workout_sessions',
              'workout_session_exercises',
              'body_weight_entries',
              'active_workout_drafts',
            }),
          );

          final indexes = await db
              .customSelect(
                "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%'",
              )
              .get();
          final indexNames = indexes.map((r) => r.read<String>('name')).toSet();

          expect(
            indexNames,
            containsAll({
              'idx_routine_exercises_routine_order',
              'idx_workout_sessions_completed_at',
              'idx_workout_session_exercises_session_order',
              'idx_body_weight_entries_recorded_at',
            }),
          );
        },
      );
    });

    group('CRUD de perfil, ajustes y peso corporal', () {
      test(
        'UserProfiles soporta inserción singleton, actualización, lectura y borrado',
        () async {
          final now = DateTime(2026, 6, 15, 10, 30);

          await db
              .into(db.userProfiles)
              .insert(
                UserProfilesCompanion.insert(
                  name: 'André',
                  avatar: 'Masculino',
                  age: 23,
                  heightCm: 176,
                  weightKg: 78.0,
                  targetWeightKg: 70.0,
                  trainingDays: 4,
                  updatedAt: Value(now),
                ),
              );

          final inserted = await db.select(db.userProfiles).getSingle();
          expect(inserted.id, 1);
          expect(inserted.name, 'André');
          expect(inserted.membershipExpiry, '');
          expect(inserted.weightKg, 78.0);

          await (db.update(
            db.userProfiles,
          )..where((t) => t.id.equals(1))).write(
            const UserProfilesCompanion(
              weightKg: Value(76.5),
              membershipExpiry: Value('15 NOV'),
            ),
          );

          final updated = await db.select(db.userProfiles).getSingle();
          expect(updated.weightKg, 76.5);
          expect(updated.membershipExpiry, '15 NOV');

          await expectLater(
            () => db
                .into(db.userProfiles)
                .insert(
                  UserProfilesCompanion.insert(
                    id: const Value(2),
                    name: 'Otro',
                    avatar: 'Femenino',
                    age: 25,
                    heightCm: 165,
                    weightKg: 60.0,
                    targetWeightKg: 58.0,
                    trainingDays: 3,
                  ),
                ),
            throwsA(isA<Exception>()),
          );

          final deleted = await db.delete(db.userProfiles).go();
          expect(deleted, 1);
          expect(await db.select(db.userProfiles).get(), isEmpty);
        },
      );

      test(
        'UserSettingsTable aplica defaults válidos, permite upsert y rechaza valores inválidos',
        () async {
          await db
              .into(db.userSettingsTable)
              .insert(const UserSettingsTableCompanion());

          final defaults = await db.select(db.userSettingsTable).getSingle();
          expect(defaults.id, 1);
          expect(defaults.weightUnit, 'kg');
          expect(defaults.restTimerSeconds, 90);
          expect(defaults.autoStartRest, isTrue);
          expect(defaults.hapticFeedback, isTrue);
          expect(defaults.themeMode, 'light');
          expect(defaults.coachmarkSeen, isFalse);
          expect(defaults.homeCoachmarkSeen, isFalse);
          expect(defaults.progressCoachmarkSeen, isFalse);

          await db
              .into(db.userSettingsTable)
              .insertOnConflictUpdate(
                const UserSettingsTableCompanion(
                  id: Value(1),
                  weightUnit: Value('lb'),
                  restTimerSeconds: Value(120),
                  autoStartRest: Value(false),
                  hapticFeedback: Value(false),
                  themeMode: Value('dark'),
                  coachmarkSeen: Value(true),
                  homeCoachmarkSeen: Value(true),
                  progressCoachmarkSeen: Value(true),
                ),
              );

          final updated = await db.select(db.userSettingsTable).getSingle();
          expect(updated.weightUnit, 'lb');
          expect(updated.restTimerSeconds, 120);
          expect(updated.autoStartRest, isFalse);
          expect(updated.hapticFeedback, isFalse);
          expect(updated.themeMode, 'dark');
          expect(updated.coachmarkSeen, isTrue);
          expect(updated.homeCoachmarkSeen, isTrue);
          expect(updated.progressCoachmarkSeen, isTrue);

          await expectLater(
            () =>
                (db.update(
                  db.userSettingsTable,
                )..where((t) => t.id.equals(1))).write(
                  const UserSettingsTableCompanion(weightUnit: Value('oz')),
                ),
            throwsA(isA<Exception>()),
          );
          await expectLater(
            () =>
                (db.update(
                  db.userSettingsTable,
                )..where((t) => t.id.equals(1))).write(
                  const UserSettingsTableCompanion(themeMode: Value('sepia')),
                ),
            throwsA(isA<Exception>()),
          );
        },
      );

      test(
        'BodyWeightEntriesTable soporta CRUD completo con nota opcional',
        () async {
          final d1 = DateTime(2026, 6, 10, 8, 0);
          final d2 = DateTime(2026, 6, 14, 8, 0);

          await db
              .into(db.bodyWeightEntriesTable)
              .insert(
                BodyWeightEntriesTableCompanion.insert(
                  id: 'bw-1',
                  recordedAt: d1,
                  weightKg: 78.4,
                  note: const Value('En ayunas'),
                ),
              );
          await db
              .into(db.bodyWeightEntriesTable)
              .insert(
                BodyWeightEntriesTableCompanion.insert(
                  id: 'bw-2',
                  recordedAt: d2,
                  weightKg: 77.8,
                ),
              );

          final rows = await (db.select(
            db.bodyWeightEntriesTable,
          )..orderBy([(t) => OrderingTerm.desc(t.recordedAt)])).get();
          expect(rows, hasLength(2));
          expect(rows.first.id, 'bw-2');
          expect(rows.first.note, isNull);
          expect(rows.last.note, 'En ayunas');

          await (db.update(
            db.bodyWeightEntriesTable,
          )..where((t) => t.id.equals('bw-2'))).write(
            const BodyWeightEntriesTableCompanion(
              weightKg: Value(77.5),
              note: Value('Post-cardio'),
            ),
          );

          final updated = await (db.select(
            db.bodyWeightEntriesTable,
          )..where((t) => t.id.equals('bw-2'))).getSingle();
          expect(updated.weightKg, 77.5);
          expect(updated.note, 'Post-cardio');

          await (db.delete(
            db.bodyWeightEntriesTable,
          )..where((t) => t.id.equals('bw-1'))).go();
          expect(
            await db.select(db.bodyWeightEntriesTable).get(),
            hasLength(1),
          );
        },
      );
    });

    group('Relaciones con FK y ON DELETE CASCADE', () {
      test(
        'borrar una rutina elimina en cascada sus ejercicios y conserva otras rutinas e historial',
        () async {
          await db
              .into(db.routinesTable)
              .insert(
                RoutinesTableCompanion.insert(
                  id: 'r-push',
                  name: 'Empuje',
                  focusJson: Value(jsonEncode(['Pecho', 'Hombros'])),
                  sortOrder: const Value(0),
                ),
              );
          await db
              .into(db.routinesTable)
              .insert(
                RoutinesTableCompanion.insert(
                  id: 'r-pull',
                  name: 'Tirón',
                  focusJson: Value(jsonEncode(['Espalda', 'Bíceps'])),
                  sortOrder: const Value(1),
                ),
              );

          await db
              .into(db.routineExercisesTable)
              .insert(
                RoutineExercisesTableCompanion.insert(
                  routineId: 'r-push',
                  exerciseId: 'pectorals/barbell-bench-press',
                  exerciseName: 'Press de banca',
                  muscle: 'pectorals',
                  bodyPart: 'chest',
                  equipment: 'barbell',
                  loadType: const Value('Barra'),
                  setsCount: const Value(4),
                  reps: const Value(8),
                  weightKg: const Value(60.0),
                  restSeconds: const Value(120),
                  sortOrder: const Value(0),
                ),
              );
          await db
              .into(db.routineExercisesTable)
              .insert(
                RoutineExercisesTableCompanion.insert(
                  routineId: 'r-push',
                  exerciseId: 'delts/dumbbell-lateral-raise',
                  exerciseName: 'Elevaciones laterales',
                  muscle: 'delts',
                  bodyPart: 'shoulders',
                  equipment: 'dumbbell',
                  loadType: const Value('Mancuernas'),
                  setsCount: const Value(3),
                  reps: const Value(12),
                  weightKg: const Value(10.0),
                  restSeconds: const Value(60),
                  sortOrder: const Value(1),
                ),
              );
          await db
              .into(db.routineExercisesTable)
              .insert(
                RoutineExercisesTableCompanion.insert(
                  routineId: 'r-pull',
                  exerciseId: 'lats/cable-pulldown',
                  exerciseName: 'Jalón al pecho',
                  muscle: 'lats',
                  bodyPart: 'back',
                  equipment: 'cable',
                  sortOrder: const Value(0),
                ),
              );

          // Sesión histórica asociada lógicamente a r-push debe sobrevivir al borrar la rutina.
          await db
              .into(db.workoutSessionsTable)
              .insert(
                WorkoutSessionsTableCompanion.insert(
                  id: 'sess-1',
                  routineId: const Value('r-push'),
                  routineName: 'Empuje',
                  completedAt: DateTime(2026, 6, 15, 18, 0),
                  durationSeconds: 3000,
                  completedSets: 7,
                  totalSets: 7,
                  volumeKg: 2100.0,
                ),
              );

          // Insertar ejercicio huérfano debe fallar por PRAGMA foreign_keys = ON.
          await expectLater(
            () => db
                .into(db.routineExercisesTable)
                .insert(
                  RoutineExercisesTableCompanion.insert(
                    routineId: 'r-inexistente',
                    exerciseId: 'ex-1',
                    exerciseName: 'Huérfano',
                    muscle: 'pectorals',
                    bodyPart: 'chest',
                    equipment: 'barbell',
                  ),
                ),
            throwsA(isA<Exception>()),
          );

          await (db.delete(
            db.routinesTable,
          )..where((t) => t.id.equals('r-push'))).go();

          final pushExercises = await (db.select(
            db.routineExercisesTable,
          )..where((t) => t.routineId.equals('r-push'))).get();
          final pullExercises = await (db.select(
            db.routineExercisesTable,
          )..where((t) => t.routineId.equals('r-pull'))).get();
          final sessions = await db.select(db.workoutSessionsTable).get();

          expect(pushExercises, isEmpty);
          expect(pullExercises, hasLength(1));
          expect(sessions, hasLength(1));
          expect(sessions.single.routineId, 'r-push');
        },
      );

      test(
        'borrar una sesión elimina en cascada sus ejercicios registrados',
        () async {
          await db
              .into(db.workoutSessionsTable)
              .insert(
                WorkoutSessionsTableCompanion.insert(
                  id: 'sess-a',
                  routineId: const Value('r-legs'),
                  routineName: 'Piernas',
                  completedAt: DateTime(2026, 6, 12, 19, 0),
                  durationSeconds: 3360,
                  completedSets: 7,
                  totalSets: 8,
                  volumeKg: 4470.0,
                  personalRecordKg: const Value(80.0),
                  personalRecordExerciseName: const Value(
                    'Sentadilla con barra',
                  ),
                  notes: const Value('Excelente sesión'),
                ),
              );
          await db
              .into(db.workoutSessionsTable)
              .insert(
                WorkoutSessionsTableCompanion.insert(
                  id: 'sess-b',
                  routineName: 'Espalda',
                  completedAt: DateTime(2026, 6, 14, 19, 0),
                  durationSeconds: 2700,
                  completedSets: 4,
                  totalSets: 4,
                  volumeKg: 1800.0,
                ),
              );

          await db
              .into(db.workoutSessionExercisesTable)
              .insert(
                WorkoutSessionExercisesTableCompanion.insert(
                  sessionId: 'sess-a',
                  exerciseId: 'glutes/barbell-full-squat',
                  exerciseName: 'Sentadilla con barra',
                  completedSets: 4,
                  volumeKg: 1920.0,
                  sortOrder: const Value(0),
                ),
              );
          await db
              .into(db.workoutSessionExercisesTable)
              .insert(
                WorkoutSessionExercisesTableCompanion.insert(
                  sessionId: 'sess-a',
                  exerciseId: 'glutes/sled-45-leg-press',
                  exerciseName: 'Prensa de piernas',
                  completedSets: 3,
                  volumeKg: 2550.0,
                  sortOrder: const Value(1),
                ),
              );
          await db
              .into(db.workoutSessionExercisesTable)
              .insert(
                WorkoutSessionExercisesTableCompanion.insert(
                  sessionId: 'sess-b',
                  exerciseId: 'lats/cable-pulldown',
                  exerciseName: 'Jalón al pecho',
                  completedSets: 4,
                  volumeKg: 1800.0,
                  sortOrder: const Value(0),
                ),
              );

          // Insertar ejercicio de sesión inexistente debe fallar por FK.
          await expectLater(
            () => db
                .into(db.workoutSessionExercisesTable)
                .insert(
                  WorkoutSessionExercisesTableCompanion.insert(
                    sessionId: 'sess-inexistente',
                    exerciseId: 'ex-1',
                    exerciseName: 'Huérfano',
                    completedSets: 1,
                    volumeKg: 100.0,
                  ),
                ),
            throwsA(isA<Exception>()),
          );

          await (db.delete(
            db.workoutSessionsTable,
          )..where((t) => t.id.equals('sess-a'))).go();

          final sessAExercises = await (db.select(
            db.workoutSessionExercisesTable,
          )..where((t) => t.sessionId.equals('sess-a'))).get();
          final sessBExercises = await (db.select(
            db.workoutSessionExercisesTable,
          )..where((t) => t.sessionId.equals('sess-b'))).get();

          expect(sessAExercises, isEmpty);
          expect(sessBExercises, hasLength(1));
          expect(sessBExercises.single.exerciseName, 'Jalón al pecho');
        },
      );
    });

    group('ActiveWorkoutDraftsTable', () {
      test(
        'permite guardar, actualizar y borrar el borrador singleton de entrenamiento activo',
        () async {
          final startedAt = DateTime(2026, 6, 15, 17, 0);
          final restUntil = startedAt.add(
            const Duration(minutes: 10, seconds: 90),
          );
          final initialPayload = jsonEncode({
            'exercises': [
              {
                'id': 'pectorals/barbell-bench-press',
                'sets': [
                  {'weight': 60.0, 'reps': 10, 'completed': true},
                  {'weight': 60.0, 'reps': 10, 'completed': false},
                ],
              },
            ],
          });

          await db
              .into(db.activeWorkoutDraftsTable)
              .insert(
                ActiveWorkoutDraftsTableCompanion.insert(
                  routineId: const Value('r-push'),
                  routineName: 'Empuje',
                  startedAt: startedAt,
                  exerciseIndex: const Value(0),
                  restUntil: Value(restUntil),
                  restBaseSeconds: const Value(90),
                  showLoad: const Value(false),
                  payloadJson: initialPayload,
                ),
              );

          final saved = await db
              .select(db.activeWorkoutDraftsTable)
              .getSingle();
          expect(saved.id, 1);
          expect(saved.routineId, 'r-push');
          expect(saved.routineName, 'Empuje');
          expect(saved.exerciseIndex, 0);
          expect(saved.restBaseSeconds, 90);
          expect(saved.showLoad, isFalse);
          expect(saved.payloadJson, initialPayload);

          final updatedPayload = jsonEncode({
            'exercises': [
              {
                'id': 'pectorals/barbell-bench-press',
                'sets': [
                  {'weight': 62.5, 'reps': 10, 'completed': true},
                  {'weight': 62.5, 'reps': 10, 'completed': true},
                ],
              },
            ],
          });

          await db
              .into(db.activeWorkoutDraftsTable)
              .insertOnConflictUpdate(
                ActiveWorkoutDraftsTableCompanion(
                  id: const Value(1),
                  routineId: const Value('r-push'),
                  routineName: const Value('Empuje'),
                  startedAt: Value(startedAt),
                  exerciseIndex: const Value(1),
                  restUntil: const Value(null),
                  restBaseSeconds: const Value(null),
                  showLoad: const Value(true),
                  payloadJson: Value(updatedPayload),
                  updatedAt: Value(startedAt.add(const Duration(minutes: 15))),
                ),
              );

          final updated = await db
              .select(db.activeWorkoutDraftsTable)
              .getSingle();
          expect(updated.exerciseIndex, 1);
          expect(updated.restUntil, isNull);
          expect(updated.restBaseSeconds, isNull);
          expect(updated.showLoad, isTrue);
          expect(updated.payloadJson, updatedPayload);

          // Solo puede existir la fila singleton id = 1.
          await expectLater(
            () => db
                .into(db.activeWorkoutDraftsTable)
                .insert(
                  ActiveWorkoutDraftsTableCompanion.insert(
                    id: const Value(2),
                    routineName: 'Duplicado',
                    startedAt: startedAt,
                    payloadJson: '{}',
                  ),
                ),
            throwsA(isA<Exception>()),
          );

          await db.delete(db.activeWorkoutDraftsTable).go();
          expect(await db.select(db.activeWorkoutDraftsTable).get(), isEmpty);
        },
      );
    });

    group('clearAllData', () {
      test(
        'clearAllData vacía todas las tablas en una sola transacción',
        () async {
          final now = DateTime(2026, 6, 15, 12, 0);

          await db
              .into(db.userProfiles)
              .insert(
                UserProfilesCompanion.insert(
                  name: 'André',
                  avatar: 'Masculino',
                  age: 23,
                  heightCm: 176,
                  weightKg: 78.0,
                  targetWeightKg: 70.0,
                  trainingDays: 4,
                ),
              );
          await db
              .into(db.userSettingsTable)
              .insert(const UserSettingsTableCompanion());
          await db
              .into(db.routinesTable)
              .insert(
                RoutinesTableCompanion.insert(id: 'r-1', name: 'Full Body'),
              );
          await db
              .into(db.routineExercisesTable)
              .insert(
                RoutineExercisesTableCompanion.insert(
                  routineId: 'r-1',
                  exerciseId: 'ex-1',
                  exerciseName: 'Press de banca',
                  muscle: 'pectorals',
                  bodyPart: 'chest',
                  equipment: 'barbell',
                ),
              );
          await db
              .into(db.workoutSessionsTable)
              .insert(
                WorkoutSessionsTableCompanion.insert(
                  id: 's-1',
                  routineId: const Value('r-1'),
                  routineName: 'Full Body',
                  completedAt: now,
                  durationSeconds: 2400,
                  completedSets: 3,
                  totalSets: 3,
                  volumeKg: 1200.0,
                ),
              );
          await db
              .into(db.workoutSessionExercisesTable)
              .insert(
                WorkoutSessionExercisesTableCompanion.insert(
                  sessionId: 's-1',
                  exerciseId: 'ex-1',
                  exerciseName: 'Press de banca',
                  completedSets: 3,
                  volumeKg: 1200.0,
                ),
              );
          await db
              .into(db.bodyWeightEntriesTable)
              .insert(
                BodyWeightEntriesTableCompanion.insert(
                  id: 'bw-1',
                  recordedAt: now,
                  weightKg: 78.0,
                ),
              );
          await db
              .into(db.activeWorkoutDraftsTable)
              .insert(
                ActiveWorkoutDraftsTableCompanion.insert(
                  routineName: 'Full Body',
                  startedAt: now,
                  payloadJson: '{"exercises":[]}',
                ),
              );

          await db.clearAllData();

          expect(await db.select(db.userProfiles).get(), isEmpty);
          expect(await db.select(db.userSettingsTable).get(), isEmpty);
          expect(await db.select(db.routinesTable).get(), isEmpty);
          expect(await db.select(db.routineExercisesTable).get(), isEmpty);
          expect(await db.select(db.workoutSessionsTable).get(), isEmpty);
          expect(
            await db.select(db.workoutSessionExercisesTable).get(),
            isEmpty,
          );
          expect(await db.select(db.bodyWeightEntriesTable).get(), isEmpty);
          expect(await db.select(db.activeWorkoutDraftsTable).get(), isEmpty);
        },
      );
    });
  });

  group('gainsDatabaseProvider', () {
    test(
      'expone la base en memoria y cierra la conexión al hacer dispose',
      () async {
        Future<void>? closeFuture;

        final container = ProviderContainer(
          overrides: [
            gainsDatabaseProvider.overrideWith((ref) {
              final inMemory = GainsDatabase.inMemory();
              ref.onDispose(() {
                closeFuture = inMemory.close();
              });
              return inMemory;
            }),
          ],
        );

        final provided = container.read(gainsDatabaseProvider);

        await provided
            .into(provided.bodyWeightEntriesTable)
            .insert(
              BodyWeightEntriesTableCompanion.insert(
                id: 'bw-provider',
                recordedAt: DateTime(2026, 6, 15),
                weightKg: 77.0,
              ),
            );
        expect(
          await provided.select(provided.bodyWeightEntriesTable).get(),
          hasLength(1),
        );

        container.dispose();
        expect(closeFuture, isNotNull);
        await closeFuture;

        // Tras cerrar la BD, nuevas consultas deben fallar porque el executor está cerrado.
        await expectLater(
          () => provided.select(provided.bodyWeightEntriesTable).get(),
          throwsA(anything),
        );
      },
    );

    test(
      'por defecto abre GainsDatabase con driftDatabase y cierra al hacer dispose',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        final tempDir = await Directory.systemTemp.createTemp('gains_db_test_');
        const channel = MethodChannel('plugins.flutter.io/path_provider');

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (MethodCall call) async {
              return tempDir.path;
            });

        addTearDown(() async {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(channel, null);
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        });

        final container = ProviderContainer();
        final defaultDb = container.read(gainsDatabaseProvider);

        expect(defaultDb, isA<GainsDatabase>());
        expect(defaultDb.schemaVersion, 2);

        final fk = await defaultDb
            .customSelect('PRAGMA foreign_keys')
            .getSingle();
        expect(fk.read<int>('foreign_keys'), 1);

        container.dispose();
        await Future<void>.delayed(const Duration(milliseconds: 100));

        await expectLater(
          () => defaultDb.select(defaultDb.userSettingsTable).get(),
          throwsA(anything),
        );
      },
    );
  });

  group('Migración Drift v1 -> v2', () {
    test(
      'onUpgrade agrega home_coachmark_seen y progress_coachmark_seen preservando coachmark_seen y datos existentes',
      () async {
        final executor = NativeDatabase.memory(
          setup: (rawDb) {
            rawDb.execute('PRAGMA user_version = 1;');
            rawDb.execute('''
              CREATE TABLE user_profiles (
                id INTEGER NOT NULL DEFAULT 1,
                name TEXT NOT NULL,
                avatar TEXT NOT NULL,
                age INTEGER NOT NULL,
                height_cm INTEGER NOT NULL,
                weight_kg REAL NOT NULL,
                target_weight_kg REAL NOT NULL,
                training_days INTEGER NOT NULL,
                membership_expiry TEXT NOT NULL DEFAULT '28 OCT',
                updated_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
                PRIMARY KEY (id),
                CHECK (id = 1)
              );
            ''');
            rawDb.execute('''
              CREATE TABLE user_settings (
                id INTEGER NOT NULL DEFAULT 1,
                weight_unit TEXT NOT NULL DEFAULT 'kg',
                rest_timer_seconds INTEGER NOT NULL DEFAULT 90,
                auto_start_rest INTEGER NOT NULL DEFAULT 1 CHECK (auto_start_rest IN (0, 1)),
                haptic_feedback INTEGER NOT NULL DEFAULT 1 CHECK (haptic_feedback IN (0, 1)),
                theme_mode TEXT NOT NULL DEFAULT 'system',
                coachmark_seen INTEGER NOT NULL DEFAULT 0 CHECK (coachmark_seen IN (0, 1)),
                updated_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
                PRIMARY KEY (id),
                CHECK (id = 1),
                CHECK (weight_unit IN ('kg', 'lb')),
                CHECK (theme_mode IN ('light', 'dark', 'system'))
              );
            ''');
            rawDb.execute('''
              INSERT INTO user_profiles (
                id, name, avatar, age, height_cm, weight_kg, target_weight_kg, training_days, membership_expiry
              ) VALUES (1, 'Sofía', 'Femenino', 27, 165, 61.5, 58.0, 5, '15 NOV');
            ''');
            rawDb.execute('''
              INSERT INTO user_settings (
                id, weight_unit, rest_timer_seconds, auto_start_rest, haptic_feedback, theme_mode, coachmark_seen
              ) VALUES (1, 'lb', 120, 0, 1, 'dark', 1);
            ''');
          },
        );

        final migratedDb = GainsDatabase(executor);
        addTearDown(migratedDb.close);

        final versionRow = await migratedDb
            .customSelect('PRAGMA user_version')
            .getSingle();
        expect(versionRow.read<int>('user_version'), 2);

        final columns = await migratedDb
            .customSelect("PRAGMA table_info('user_settings')")
            .get();
        final columnNames = columns.map((r) => r.read<String>('name')).toSet();
        expect(
          columnNames,
          containsAll({
            'coachmark_seen',
            'home_coachmark_seen',
            'progress_coachmark_seen',
          }),
        );

        final settings = await migratedDb
            .select(migratedDb.userSettingsTable)
            .getSingle();
        expect(settings.weightUnit, 'lb');
        expect(settings.restTimerSeconds, 120);
        expect(settings.autoStartRest, isFalse);
        expect(settings.hapticFeedback, isTrue);
        expect(settings.themeMode, 'dark');
        expect(settings.coachmarkSeen, isTrue);
        expect(settings.homeCoachmarkSeen, isFalse);
        expect(settings.progressCoachmarkSeen, isFalse);

        final profile = await migratedDb
            .select(migratedDb.userProfiles)
            .getSingle();
        expect(profile.name, 'Sofía');
        expect(profile.membershipExpiry, '15 NOV');
        expect(profile.weightKg, 61.5);

        await (migratedDb.update(
          migratedDb.userSettingsTable,
        )..where((t) => t.id.equals(1))).write(
          const UserSettingsTableCompanion(
            homeCoachmarkSeen: Value(true),
            progressCoachmarkSeen: Value(true),
          ),
        );
        final updatedSettings = await migratedDb
            .select(migratedDb.userSettingsTable)
            .getSingle();
        expect(updatedSettings.homeCoachmarkSeen, isTrue);
        expect(updatedSettings.progressCoachmarkSeen, isTrue);
        expect(updatedSettings.coachmarkSeen, isTrue);
      },
    );
  });
}
