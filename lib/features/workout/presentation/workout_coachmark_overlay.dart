import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design_system/gains_coachmark.dart';
import '../../profile/data/profile_store.dart';

/// Posición de la flecha del tooltip contextual (`Pointer=Top | Bottom`).
enum CoachmarkPointerPosition { top, bottom }

/// Tooltip contextual del entrenamiento activo, delegado a
/// [GainsCoachmarkTooltip] conservando las keys existentes.
class CoachmarkTooltip extends StatelessWidget {
  const CoachmarkTooltip({
    super.key,
    required this.stepLabel,
    required this.title,
    required this.description,
    required this.onSkip,
    required this.onNext,
    this.skipLabel = 'Omitir',
    this.nextLabel = 'Siguiente',
    this.pointerPosition = CoachmarkPointerPosition.top,
    this.pointerHorizontalOffset,
    this.width = 300,
  });

  final String stepLabel;
  final String title;
  final String description;
  final VoidCallback onSkip;
  final VoidCallback onNext;
  final String skipLabel;
  final String nextLabel;
  final CoachmarkPointerPosition pointerPosition;
  final double? pointerHorizontalOffset;
  final double width;

  @override
  Widget build(BuildContext context) {
    return GainsCoachmarkTooltip(
      stepLabel: stepLabel,
      title: title,
      description: description,
      onSkip: onSkip,
      onNext: onNext,
      skipLabel: skipLabel,
      nextLabel: nextLabel,
      pointerPosition: pointerPosition == CoachmarkPointerPosition.top
          ? GainsCoachmarkPointerPosition.top
          : GainsCoachmarkPointerPosition.bottom,
      pointerHorizontalOffset: pointerHorizontalOffset,
      width: width,
      skipKey: const ValueKey('workout-coachmark-skip'),
      nextKey: const ValueKey('workout-coachmark-next'),
    );
  }
}

/// Overlay contextual de `Screen / ActiveWorkout · Coachmark (325:1680)`.
///
/// Delega el renderizado del spotlight y las bandas bloqueadoras a
/// [GainsCoachmarkOverlay] conservando el paso `'2 DE 3'` y todas las keys
/// `workout-coachmark-*`. Al pulsar `'Omitir'`, marca toda la guía como vista
/// en `userSettingsProvider` si existe un `ProviderScope`.
class WorkoutCoachmarkOverlay extends StatelessWidget {
  const WorkoutCoachmarkOverlay({
    super.key,
    required this.targetRect,
    required this.onSkip,
    required this.onNext,
    this.stepLabel = '2 DE 3',
    this.title = 'Visualiza tu carga en vivo',
    this.description =
        'Cambia a Carga para armar tu barra o polea sincronizada con cada serie.',
    this.skipLabel = 'Omitir',
    this.nextLabel = 'Siguiente',
  });

  final Rect targetRect;
  final VoidCallback onSkip;
  final VoidCallback onNext;
  final String stepLabel;
  final String title;
  final String description;
  final String skipLabel;
  final String nextLabel;

  void _handleSkip(BuildContext context) {
    final hasProviderScope =
        context.findAncestorWidgetOfExactType<UncontrolledProviderScope>() !=
        null;
    if (hasProviderScope) {
      ProviderScope.containerOf(
        context,
        listen: false,
      ).read(userSettingsProvider.notifier).markAllCoachmarksSeen();
    }
    onSkip();
  }

  @override
  Widget build(BuildContext context) {
    return GainsCoachmarkOverlay(
      targetRect: targetRect,
      stepLabel: stepLabel,
      title: title,
      description: description,
      skipLabel: skipLabel,
      nextLabel: nextLabel,
      overlayKey: const ValueKey('workout-coachmark-overlay'),
      spotlightKey: const ValueKey('workout-coachmark-spotlight'),
      tooltipKey: const ValueKey('workout-coachmark-tooltip'),
      skipKey: const ValueKey('workout-coachmark-skip'),
      nextKey: const ValueKey('workout-coachmark-next'),
      onSkip: () => _handleSkip(context),
      onNext: onNext,
    );
  }
}
