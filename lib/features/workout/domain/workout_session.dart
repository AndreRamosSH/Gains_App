import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../profile/domain/user_profile.dart';

/// Exercise and planned sets supplied by the routine flow.
@immutable
class WorkoutExercise {
  const WorkoutExercise({
    required this.id,
    required this.name,
    required this.muscle,
    required this.equipment,
    required this.sets,
    required this.reps,
    required this.weight,
    this.restSeconds = 90,
    this.imageAsset,
    this.previousWeight,
  }) : assert(sets > 0),
       assert(reps > 0),
       assert(weight >= 0),
       assert(restSeconds >= 0);

  final String id, name, muscle, equipment;
  final int sets, reps, restSeconds;
  final double weight;
  final String? imageAsset;
  final double? previousWeight;
}

class WorkoutSet {
  static int _nextId = 0;

  WorkoutSet({
    required this.weight,
    required this.reps,
    this.completed = false,
    this.weightValid = true,
    this.repsValid = true,
    this.revision = 0,
    int? id,
  }) : id = id ?? ++_nextId;

  final int id;
  double weight;
  int reps;
  bool completed;
  bool weightValid;
  bool repsValid;
  int revision;
}

class WorkoutExerciseProgress {
  WorkoutExerciseProgress(this.exercise, {List<WorkoutSet>? sets})
    : sets =
          sets ??
          List.generate(
            exercise.sets,
            (_) => WorkoutSet(weight: exercise.weight, reps: exercise.reps),
          );
  final WorkoutExercise exercise;
  final List<WorkoutSet> sets;
}

@immutable
class WorkoutSummaryExercise {
  const WorkoutSummaryExercise({
    required this.id,
    required this.name,
    required this.completedSets,
    required this.volume,
  });
  final String id, name;
  final int completedSets;
  final double volume;
}

@immutable
class WorkoutSummary {
  const WorkoutSummary({
    required this.routineName,
    required this.duration,
    required this.completedSets,
    required this.volume,
    required this.exercises,
    this.id,
    this.personalRecord,
    this.personalRecordExerciseName,
    this.completedAt,
    this.routineId,
    this.totalSets,
    this.notes,
  });
  final String? id;
  final String routineName;
  final Duration duration;
  final int completedSets;
  final double volume;
  final List<WorkoutSummaryExercise> exercises;
  final double? personalRecord;
  final String? personalRecordExerciseName;
  final DateTime? completedAt;
  final String? routineId;
  final int? totalSets;
  final String? notes;
}

/// In-memory state; keep this object alive while the screen is minimized.
class WorkoutSessionController extends ChangeNotifier {
  WorkoutSessionController({
    required this.routineName,
    required List<WorkoutExercise> exercises,
    this.routineId,
    DateTime Function()? now,
  }) : assert(exercises.isNotEmpty),
       _now = now ?? DateTime.now,
       progress = exercises.map(WorkoutExerciseProgress.new).toList() {
    startedAt = _now();
    _startTicker();
  }

  /// Restaura una sesión activa a partir de su estado persistido.
  ///
  /// Conserva `restUntil` y `restBaseDuration` solo si el descanso sigue en el
  /// futuro respecto a `now`; si ya expiró, los descarta dejando ambos en `null`.
  WorkoutSessionController.restore({
    required this.routineName,
    required List<WorkoutExerciseProgress> progress,
    required this.startedAt,
    this.routineId,
    int exerciseIndex = 0,
    this.showLoad = false,
    DateTime? restUntil,
    Duration? restBaseDuration,
    DateTime Function()? now,
  }) : assert(progress.isNotEmpty),
       _now = now ?? DateTime.now,
       progress = [
         for (final entry in progress)
           WorkoutExerciseProgress(
             entry.exercise,
             sets: entry.sets.isEmpty
                 ? null
                 : [
                     for (final set in entry.sets)
                       WorkoutSet(
                         weight: set.weight,
                         reps: set.reps,
                         completed: set.completed,
                         weightValid: set.weightValid,
                         repsValid: set.repsValid,
                         revision: set.revision,
                       ),
                   ],
           ),
       ],
       exerciseIndex = exerciseIndex.clamp(0, progress.length - 1) {
    if (restUntil != null && _now().isBefore(restUntil)) {
      this.restUntil = restUntil;
      _restBaseDuration =
          restBaseDuration != null && restBaseDuration > Duration.zero
          ? restBaseDuration
          : null;
    } else {
      this.restUntil = null;
      _restBaseDuration = null;
    }
    _startTicker();
  }

  /// Reconstruye un [WorkoutSessionController] desde el mapa generado por
  /// [toDraftPayload]. Devuelve `null` si el payload está incompleto o corrupto.
  static WorkoutSessionController? fromDraftPayload(
    Map<String, dynamic> payload, {
    DateTime Function()? now,
    String? routineIdOverride,
    String? routineNameOverride,
    DateTime? startedAtOverride,
    int? exerciseIndexOverride,
    bool? showLoadOverride,
    DateTime? restUntilOverride,
    bool hasRestUntilOverride = false,
    Duration? restBaseDurationOverride,
    bool hasRestBaseDurationOverride = false,
  }) {
    final routineName =
        routineNameOverride ??
        (payload['routineName'] is String
            ? payload['routineName'] as String
            : null);
    if (routineName == null || routineName.isEmpty) return null;

    final startedAt =
        startedAtOverride ??
        (payload['startedAt'] is String
            ? DateTime.tryParse(payload['startedAt'] as String)
            : null);
    if (startedAt == null) return null;

    final progress = parseDraftProgress(payload);
    if (progress == null || progress.isEmpty) return null;

    final routineId =
        routineIdOverride ??
        (payload['routineId'] is String
            ? payload['routineId'] as String
            : null);
    final rawExerciseIndex = exerciseIndexOverride ?? payload['exerciseIndex'];
    final exerciseIndex = rawExerciseIndex is num
        ? rawExerciseIndex.toInt()
        : 0;
    final rawShowLoad = showLoadOverride ?? payload['showLoad'];
    final showLoad = rawShowLoad is bool ? rawShowLoad : false;

    final DateTime? restUntil = hasRestUntilOverride
        ? restUntilOverride
        : (payload['restUntil'] is String
              ? DateTime.tryParse(payload['restUntil'] as String)
              : null);
    final Duration? restBaseDuration = hasRestBaseDurationOverride
        ? restBaseDurationOverride
        : (payload['restBaseSeconds'] is num
              ? Duration(seconds: (payload['restBaseSeconds'] as num).toInt())
              : null);

    return WorkoutSessionController.restore(
      routineId: routineId,
      routineName: routineName,
      startedAt: startedAt,
      exerciseIndex: exerciseIndex,
      showLoad: showLoad,
      restUntil: restUntil,
      restBaseDuration: restBaseDuration,
      progress: progress,
      now: now,
    );
  }

  /// Extrae y valida la lista de [WorkoutExerciseProgress] de un payload JSON.
  static List<WorkoutExerciseProgress>? parseDraftProgress(
    Map<String, dynamic> payload,
  ) {
    final rawExercises = payload['exercises'];
    if (rawExercises is! List || rawExercises.isEmpty) return null;

    final parsed = <WorkoutExerciseProgress>[];
    for (final rawEntry in rawExercises) {
      if (rawEntry is! Map) return null;
      final rawExercise = rawEntry['exercise'];
      if (rawExercise is! Map) return null;

      final id = rawExercise['id'];
      final name = rawExercise['name'];
      final muscle = rawExercise['muscle'];
      final equipment = rawExercise['equipment'];
      final setsCount = rawExercise['sets'];
      final reps = rawExercise['reps'];
      final weight = rawExercise['weight'];
      final restSeconds = rawExercise['restSeconds'];
      final imageAsset = rawExercise['imageAsset'];
      final previousWeight = rawExercise['previousWeight'];

      if (id is! String ||
          name is! String ||
          muscle is! String ||
          equipment is! String ||
          setsCount is! num ||
          reps is! num ||
          weight is! num) {
        return null;
      }
      final safeSets = setsCount.toInt();
      final safeReps = reps.toInt();
      final safeWeight = weight.toDouble();
      final safeRest = restSeconds is num ? restSeconds.toInt() : 90;
      if (safeSets <= 0 ||
          safeReps <= 0 ||
          !safeWeight.isFinite ||
          safeWeight < 0 ||
          safeRest < 0) {
        return null;
      }

      final exercise = WorkoutExercise(
        id: id,
        name: name,
        muscle: muscle,
        equipment: equipment,
        sets: safeSets,
        reps: safeReps,
        weight: safeWeight,
        restSeconds: safeRest,
        imageAsset: imageAsset is String ? imageAsset : null,
        previousWeight: previousWeight is num
            ? previousWeight.toDouble()
            : null,
      );

      final rawSets = rawEntry['sets'];
      final restoredSets = <WorkoutSet>[];
      if (rawSets is List) {
        for (final rawSet in rawSets) {
          if (rawSet is! Map) return null;
          final setWeight = rawSet['weight'];
          final setReps = rawSet['reps'];
          final completed = rawSet['completed'];
          final weightValid = rawSet['weightValid'];
          final repsValid = rawSet['repsValid'];
          if (setWeight is! num || setReps is! num) return null;
          final weightDouble = setWeight.toDouble();
          if (!weightDouble.isFinite || weightDouble < 0) return null;
          restoredSets.add(
            WorkoutSet(
              weight: weightDouble,
              reps: math.max(0, setReps.toInt()),
              completed: completed is bool ? completed : false,
              weightValid: weightValid is bool ? weightValid : true,
              repsValid: repsValid is bool ? repsValid : true,
            ),
          );
        }
      }
      parsed.add(
        WorkoutExerciseProgress(
          exercise,
          sets: restoredSets.isEmpty ? null : restoredSets,
        ),
      );
    }
    return parsed;
  }

  void _startTicker() {
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (restUntil != null && !_now().isBefore(restUntil!)) {
        restUntil = null;
        _restBaseDuration = null;
      }
      notifyListeners();
    });
  }

  final String routineName;
  final String? routineId;
  final DateTime Function() _now;
  final List<WorkoutExerciseProgress> progress;
  late final DateTime startedAt;
  late final Timer _ticker;
  DateTime? restUntil;
  DateTime? finishedAt;
  int exerciseIndex = 0;
  bool showLoad = false;
  Duration? _restBaseDuration;
  int _stateRevision = 0;

  /// Contador de versión que solo incrementa ante mutaciones persistibles del
  /// usuario (nunca en los ticks de 1 segundo del cronómetro).
  int get stateRevision => _stateRevision;

  /// Duración base explícita del descanso activo, si se inició uno.
  Duration? get restBaseDuration => _restBaseDuration;

  Duration get restDuration =>
      _restBaseDuration ?? Duration(seconds: current.exercise.restSeconds);

  /// Serializa el estado completo de la sesión activa a un mapa JSON puro.
  Map<String, dynamic> toDraftPayload() => <String, dynamic>{
    'version': 1,
    'routineId': routineId,
    'routineName': routineName,
    'startedAt': startedAt.toIso8601String(),
    'exerciseIndex': exerciseIndex,
    'showLoad': showLoad,
    'restUntil': restUntil?.toIso8601String(),
    'restBaseSeconds': _restBaseDuration?.inSeconds,
    'exercises': [
      for (final entry in progress)
        <String, dynamic>{
          'exercise': <String, dynamic>{
            'id': entry.exercise.id,
            'name': entry.exercise.name,
            'muscle': entry.exercise.muscle,
            'equipment': entry.exercise.equipment,
            'sets': entry.exercise.sets,
            'reps': entry.exercise.reps,
            'weight': entry.exercise.weight,
            'restSeconds': entry.exercise.restSeconds,
            'imageAsset': entry.exercise.imageAsset,
            'previousWeight': entry.exercise.previousWeight,
          },
          'sets': [
            for (final set in entry.sets)
              <String, dynamic>{
                'weight': set.weight,
                'reps': set.reps,
                'completed': set.completed,
                'weightValid': set.weightValid,
                'repsValid': set.repsValid,
              },
          ],
        },
    ],
  };

  WorkoutExerciseProgress get current => progress[exerciseIndex];
  Duration get elapsed => (finishedAt ?? _now()).difference(startedAt);
  Duration get remainingRest => restUntil == null
      ? Duration.zero
      : Duration(
          seconds: math.max(
            0,
            (restUntil!.difference(_now()).inMilliseconds + 999) ~/ 1000,
          ),
        );
  int get completedSets => progress.fold(
    0,
    (sum, e) => sum + e.sets.where((s) => s.completed).length,
  );
  bool get allCompleted => progress.every(
    (e) => e.sets.isNotEmpty && e.sets.every((s) => s.completed),
  );
  bool get hasRest => remainingRest > Duration.zero;
  bool get isFinished => finishedAt != null;

  void setMode(bool load) {
    showLoad = load;
    _stateRevision++;
    notifyListeners();
  }

  void selectExercise(int index) {
    if (index < 0 || index >= progress.length) return;
    exerciseIndex = index;
    _stateRevision++;
    notifyListeners();
  }

  void editSet(int index, {double? weight, int? reps}) {
    final set = current.sets[index];
    if (weight != null && weight.isFinite && weight >= 0) set.weight = weight;
    if (reps != null && reps >= 0) set.reps = reps;
    _stateRevision++;
    notifyListeners();
  }

  void editWeightInput(
    int index,
    String input, {
    WeightUnit unit = WeightUnit.kg,
  }) {
    final set = current.sets[index];
    final value = double.tryParse(input.replaceAll(',', '.'));
    set.weightValid = value != null && value.isFinite && value >= 0;
    if (set.weightValid) {
      set.weight = weightToKg(value!, unit);
    } else if (set.completed) {
      set.completed = false;
    }
    _stateRevision++;
    notifyListeners();
  }

  void editRepsInput(int index, String input) {
    final set = current.sets[index];
    final value = int.tryParse(input);
    set.repsValid = value != null && value > 0;
    if (set.repsValid) {
      set.reps = value!;
    } else if (set.completed) {
      set.completed = false;
    }
    _stateRevision++;
    notifyListeners();
  }

  void adjustWeight(double delta, {WeightUnit unit = WeightUnit.kg}) {
    final target = current.sets.indexWhere((s) => !s.completed);
    final set = current.sets[target < 0 ? current.sets.length - 1 : target];
    final nextWeight = math.max(0.0, set.weight + weightToKg(delta, unit));
    set.weight = nextWeight < 1e-9 ? 0.0 : nextWeight;
    set.weightValid = true;
    set.revision++;
    _stateRevision++;
    notifyListeners();
  }

  void addSet() {
    final previous = current.sets.last;
    current.sets.add(WorkoutSet(weight: previous.weight, reps: previous.reps));
    _stateRevision++;
    notifyListeners();
  }

  bool removeSet(int index) {
    if (current.sets.length <= 1 || index < 0 || index >= current.sets.length) {
      return false;
    }
    current.sets.removeAt(index);
    _stateRevision++;
    notifyListeners();
    return true;
  }

  void insertSet(int index, WorkoutSet set, {int? exerciseIndex}) {
    final targetIndex = exerciseIndex ?? this.exerciseIndex;
    if (targetIndex < 0 || targetIndex >= progress.length) return;
    final sets = progress[targetIndex].sets;
    if (sets.any((existing) => existing.id == set.id)) return;
    final insertAt = index.clamp(0, sets.length);
    sets.insert(insertAt, set);
    _stateRevision++;
    notifyListeners();
  }

  bool toggleSet(int index, {bool autoStartRest = true}) {
    final set = current.sets[index];
    if (!set.completed &&
        (!set.weightValid || !set.repsValid || set.reps <= 0)) {
      return false;
    }
    set.completed = !set.completed;
    if (set.completed && autoStartRest) {
      _restBaseDuration = Duration(seconds: current.exercise.restSeconds);
      restUntil = _now().add(_restBaseDuration!);
    }
    _stateRevision++;
    notifyListeners();
    return true;
  }

  void startRest() {
    _restBaseDuration = Duration(seconds: current.exercise.restSeconds);
    restUntil = _now().add(_restBaseDuration!);
    _stateRevision++;
    notifyListeners();
  }

  void adjustRest(int seconds) {
    if (restUntil == null) return;
    restUntil = restUntil!.add(Duration(seconds: seconds));
    if (!_now().isBefore(restUntil!)) {
      restUntil = null;
      _restBaseDuration = null;
    }
    _stateRevision++;
    notifyListeners();
  }

  void skipRest() {
    restUntil = null;
    _restBaseDuration = null;
    _stateRevision++;
    notifyListeners();
  }

  void finish() {
    finishedAt ??= _now();
    _ticker.cancel();
    restUntil = null;
    _restBaseDuration = null;
    _stateRevision++;
    notifyListeners();
  }

  WorkoutSummary get summary {
    final items = progress
        .map((entry) {
          final completed = entry.sets.where((set) => set.completed).toList();
          return WorkoutSummaryExercise(
            id: entry.exercise.id,
            name: entry.exercise.name,
            completedSets: completed.length,
            volume: completed.fold<double>(
              0,
              (sum, set) =>
                  sum +
                  set.weight *
                      set.reps *
                      (entry.exercise.equipment == 'Mancuernas' ? 2 : 1),
            ),
          );
        })
        .toList(growable: false);
    double? record;
    String? recordExerciseName;
    for (final entry in progress) {
      final previous = entry.exercise.previousWeight;
      for (final set in entry.sets) {
        if (!set.completed) continue;
        final qualifies = previous != null
            ? set.weight > previous
            : set.weight > 0;
        if (qualifies && (record == null || set.weight > record)) {
          record = set.weight;
          recordExerciseName = entry.exercise.name;
        }
      }
    }
    return WorkoutSummary(
      // El mismo entrenamiento conserva su ID al reintentar el guardado o
      // recuperarse desde el borrador tras un cierre inesperado.
      id: 'ws-${startedAt.microsecondsSinceEpoch}',
      routineName: routineName,
      duration: elapsed,
      completedSets: completedSets,
      volume: items.fold<double>(0, (sum, item) => sum + item.volume),
      exercises: items,
      personalRecord: record,
      personalRecordExerciseName: recordExerciseName,
      completedAt: finishedAt ?? _now(),
      routineId: routineId,
      totalSets: progress.fold<int>(0, (sum, entry) => sum + entry.sets.length),
    );
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }
}
