import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/database/gains_database.dart';
import '../domain/workout_session.dart';

/// Borrador persistido de un entrenamiento en curso (`ActiveWorkoutDraftsTable`,
/// fila singleton `id = 1`).
@immutable
class ActiveWorkoutDraft {
  const ActiveWorkoutDraft({
    required this.routineName,
    required this.startedAt,
    required this.exerciseIndex,
    required this.showLoad,
    required this.payloadJson,
    required this.updatedAt,
    this.routineId,
    this.restUntil,
    this.restBaseSeconds,
  });

  final String? routineId;
  final String routineName;
  final DateTime startedAt;
  final int exerciseIndex;
  final DateTime? restUntil;
  final int? restBaseSeconds;
  final bool showLoad;
  final String payloadJson;
  final DateTime updatedAt;

  /// Reconstruye un [WorkoutSessionController] activo a partir del borrador.
  ///
  /// Conserva el descanso vigente respecto a [now] o lo descarta si ya expiró.
  /// Devuelve `null` si [payloadJson] está malformado o no contiene ejercicios.
  WorkoutSessionController? restoreController({DateTime Function()? now}) {
    try {
      final decoded = jsonDecode(payloadJson);
      if (decoded is! Map<String, dynamic>) return null;
      return WorkoutSessionController.fromDraftPayload(
        decoded,
        now: now,
        routineIdOverride: routineId,
        routineNameOverride: routineName,
        startedAtOverride: startedAt,
        exerciseIndexOverride: exerciseIndex,
        showLoadOverride: showLoad,
        restUntilOverride: restUntil,
        hasRestUntilOverride: true,
        restBaseDurationOverride: restBaseSeconds == null
            ? null
            : Duration(seconds: restBaseSeconds!),
        hasRestBaseDurationOverride: true,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ActiveWorkoutDraft &&
          runtimeType == other.runtimeType &&
          routineId == other.routineId &&
          routineName == other.routineName &&
          startedAt == other.startedAt &&
          exerciseIndex == other.exerciseIndex &&
          restUntil == other.restUntil &&
          restBaseSeconds == other.restBaseSeconds &&
          showLoad == other.showLoad &&
          payloadJson == other.payloadJson &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
    routineId,
    routineName,
    startedAt,
    exerciseIndex,
    restUntil,
    restBaseSeconds,
    showLoad,
    payloadJson,
    updatedAt,
  );
}

/// Repositorio Drift para el borrador único de sesión activa (`id = 1`).
final activeWorkoutDraftStoreProvider = Provider<ActiveWorkoutDraftStore>(
  (ref) => ActiveWorkoutDraftStore(ref.watch(gainsDatabaseProvider)),
);

/// Gestiona la persistencia y recuperación del entrenamiento en curso en
/// `ActiveWorkoutDraftsTable` (`id = 1`) mediante una cola serializada.
class ActiveWorkoutDraftStore {
  ActiveWorkoutDraftStore(GainsDatabase? database, {DateTime Function()? now})
    : _db = database,
      _now = now ?? DateTime.now;

  final GainsDatabase? _db;
  final DateTime Function() _now;
  Future<void> _writeQueue = Future<void>.value();

  /// Espera a que concluyan todas las escrituras pendientes en Drift.
  Future<void> flush() => _writeQueue;

  /// Carga el borrador activo persistido, o `null` si no existe ninguno.
  Future<ActiveWorkoutDraft?> loadDraft() async {
    final db = _db;
    if (db == null) return null;
    await _writeQueue;
    final row = await (db.select(
      db.activeWorkoutDraftsTable,
    )..where((t) => t.id.equals(1))).getSingleOrNull();
    if (row == null) return null;
    return ActiveWorkoutDraft(
      routineId: row.routineId,
      routineName: row.routineName,
      startedAt: row.startedAt,
      exerciseIndex: row.exerciseIndex,
      restUntil: row.restUntil,
      restBaseSeconds: row.restBaseSeconds,
      showLoad: row.showLoad,
      payloadJson: row.payloadJson,
      updatedAt: row.updatedAt,
    );
  }

  /// Guarda (upsert sobre `id = 1`) el estado actual del [controller].
  ///
  /// No realiza ninguna escritura si [controller.isFinished] es `true`.
  Future<void> saveDraft(WorkoutSessionController controller) {
    if (controller.isFinished) return Future<void>.value();
    final routineId = controller.routineId;
    final routineName = controller.routineName;
    final startedAt = controller.startedAt;
    final exerciseIndex = controller.exerciseIndex;
    final restUntil = controller.restUntil;
    final restBaseSeconds = controller.restBaseDuration?.inSeconds;
    final showLoad = controller.showLoad;
    final payloadJson = jsonEncode(controller.toDraftPayload());
    final updatedAt = _now();

    return _enqueueWrite((db) async {
      await db
          .into(db.activeWorkoutDraftsTable)
          .insertOnConflictUpdate(
            ActiveWorkoutDraftsTableCompanion(
              id: const Value(1),
              routineId: Value(routineId),
              routineName: Value(routineName),
              startedAt: Value(startedAt),
              exerciseIndex: Value(exerciseIndex),
              restUntil: Value(restUntil),
              restBaseSeconds: Value(restBaseSeconds),
              showLoad: Value(showLoad),
              payloadJson: Value(payloadJson),
              updatedAt: Value(updatedAt),
            ),
          );
    });
  }

  /// Elimina el borrador activo persistido en Drift.
  Future<void> clearDraft() => _enqueueWrite((db) async {
    await db.delete(db.activeWorkoutDraftsTable).go();
  });

  Future<void> _enqueueWrite(Future<void> Function(GainsDatabase db) action) {
    final db = _db;
    if (db == null) return Future<void>.value();
    final next = _writeQueue.then((_) => action(db));
    _writeQueue = next.catchError((Object _) {});
    return next;
  }
}
