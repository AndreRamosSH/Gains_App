import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/workout_session.dart';

/// Sesión activa en memoria; el borrador se guarda por separado en Drift.
final activeWorkoutProvider = StateProvider<WorkoutSessionController?>(
  (ref) => null,
);
