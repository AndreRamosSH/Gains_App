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
  WorkoutSet({
    required this.weight,
    required this.reps,
    this.completed = false,
  });
  double weight;
  int reps;
  bool completed;
  bool weightValid = true;
  bool repsValid = true;
  int revision = 0;
}

class WorkoutExerciseProgress {
  WorkoutExerciseProgress(this.exercise)
    : sets = List.generate(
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
    this.personalRecord,
    this.personalRecordExerciseName,
    this.completedAt,
    this.routineId,
    this.totalSets,
    this.notes,
  });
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
  Duration get restDuration =>
      _restBaseDuration ?? Duration(seconds: current.exercise.restSeconds);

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
  bool get hasRest => remainingRest > Duration.zero;
  bool get isFinished => finishedAt != null;

  void setMode(bool load) {
    showLoad = load;
    notifyListeners();
  }

  void selectExercise(int index) {
    if (index < 0 || index >= progress.length) return;
    exerciseIndex = index;
    notifyListeners();
  }

  void editSet(int index, {double? weight, int? reps}) {
    final set = current.sets[index];
    if (weight != null && weight.isFinite && weight >= 0) set.weight = weight;
    if (reps != null && reps >= 0) set.reps = reps;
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
    }
    notifyListeners();
  }

  void editRepsInput(int index, String input) {
    final set = current.sets[index];
    final value = int.tryParse(input);
    set.repsValid = value != null && value > 0;
    if (set.repsValid) set.reps = value!;
    notifyListeners();
  }

  void adjustWeight(double delta, {WeightUnit unit = WeightUnit.kg}) {
    final target = current.sets.indexWhere((s) => !s.completed);
    final set = current.sets[target < 0 ? current.sets.length - 1 : target];
    final nextWeight = math.max(0.0, set.weight + weightToKg(delta, unit));
    set.weight = nextWeight < 1e-9 ? 0.0 : nextWeight;
    set.weightValid = true;
    set.revision++;
    notifyListeners();
  }

  void addSet() {
    final previous = current.sets.last;
    current.sets.add(WorkoutSet(weight: previous.weight, reps: previous.reps));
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
    notifyListeners();
    return true;
  }

  void startRest() {
    _restBaseDuration = Duration(seconds: current.exercise.restSeconds);
    restUntil = _now().add(_restBaseDuration!);
    notifyListeners();
  }

  void adjustRest(int seconds) {
    if (restUntil == null) return;
    restUntil = restUntil!.add(Duration(seconds: seconds));
    if (!_now().isBefore(restUntil!)) {
      restUntil = null;
      _restBaseDuration = null;
    }
    notifyListeners();
  }

  void skipRest() {
    restUntil = null;
    _restBaseDuration = null;
    notifyListeners();
  }

  void finish() {
    finishedAt ??= _now();
    _ticker.cancel();
    restUntil = null;
    _restBaseDuration = null;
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
      if (previous == null) continue;
      for (final set in entry.sets) {
        if (set.completed &&
            set.weight >= previous &&
            (record == null || set.weight > record)) {
          record = set.weight;
          recordExerciseName = entry.exercise.name;
        }
      }
    }
    return WorkoutSummary(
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
