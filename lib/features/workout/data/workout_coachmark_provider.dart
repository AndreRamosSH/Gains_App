import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Indica si el coachmark del entrenamiento activo ya fue visto o descartado
/// en la sesión en memoria actual.
final workoutCoachmarkSeenProvider = StateProvider<bool>((ref) => false);
