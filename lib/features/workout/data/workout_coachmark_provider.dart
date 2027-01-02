import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../profile/data/profile_store.dart';

/// Indica si el coachmark del entrenamiento activo ya fue visto o descartado.
///
/// Se sincroniza bidireccionalmente con `userSettingsProvider.coachmarkSeen`
/// para persistirlo en `UserSettingsTable.coachmarkSeen`, manteniendo total
/// compatibilidad con `ref.read(workoutCoachmarkSeenProvider)` y
/// `ref.read(workoutCoachmarkSeenProvider.notifier).state = true`.
final workoutCoachmarkSeenProvider =
    StateNotifierProvider<WorkoutCoachmarkNotifier, bool>((ref) {
      final initial = ref.read(
        userSettingsProvider.select((s) => s.coachmarkSeen),
      );
      final notifier = WorkoutCoachmarkNotifier(
        initial,
        (seen) =>
            ref.read(userSettingsProvider.notifier).setCoachmarkSeen(seen),
      );
      ref.listen<bool>(
        userSettingsProvider.select((s) => s.coachmarkSeen),
        (_, next) => notifier.syncFromSettings(next),
      );
      return notifier;
    });

class WorkoutCoachmarkNotifier extends StateController<bool> {
  WorkoutCoachmarkNotifier(super.state, this._onPersist);

  final Future<void> Function(bool seen) _onPersist;

  @override
  set state(bool value) {
    if (super.state == value) return;
    super.state = value;
    _onPersist(value);
  }

  /// Sincroniza el estado local cuando `userSettingsProvider` cambia (p. ej.
  /// tras `hydrate()` desde Drift o `reset()`), sin reescribir la BD.
  void syncFromSettings(bool value) {
    if (super.state == value) return;
    super.state = value;
  }

  /// Marca el coachmark como visto y devuelve el [Future] de persistencia.
  Future<void> markSeen() {
    super.state = true;
    return _onPersist(true);
  }
}
