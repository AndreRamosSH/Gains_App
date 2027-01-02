import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../core/media/exercise_media_config.dart';
import '../../../design_system/exercise_media_view.dart';
import '../../../design_system/gains_coachmark.dart';
import '../../../design_system/gains_dialogs.dart';
import '../../../design_system/gains_theme.dart';
import '../../../design_system/load_graphic.dart';
import '../../history/data/history_store.dart';
import '../../profile/data/profile_store.dart';
import '../../profile/domain/user_profile.dart';
import '../data/workout_coachmark_provider.dart';
import '../domain/workout_session.dart';
import 'workout_coachmark_overlay.dart';

/// A session is owned by the caller and remains alive when this screen is
/// removed during minimization. The caller disposes it after save/discard.
class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({
    super.key,
    required this.controller,
    required this.onMinimize,
    required this.onSave,
    required this.onDiscard,
    this.femaleAvatar = false,
    this.showCoachmark,
    this.weightUnit,
  });

  final WorkoutSessionController controller;
  final VoidCallback onMinimize, onDiscard;
  final ValueChanged<WorkoutSummary> onSave;
  final bool femaleAvatar;

  /// Si es `null` y existe un `ProviderScope` ancestro, el coachmark se muestra
  /// automáticamente la primera vez que se abre una sesión activa (hasta que el
  /// usuario lo descarta en `workoutCoachmarkSeenProvider`). Sin `ProviderScope`
  /// permanece oculto salvo que se pase `showCoachmark: true`.
  final bool? showCoachmark;

  /// Unidad de visualización opcional; si es `null` lee `userSettingsProvider`
  /// cuando existe `ProviderScope` y usa `WeightUnit.kg` en caso contrario.
  final WeightUnit? weightUnit;

  @override
  Widget build(BuildContext context) {
    final hasProviderScope =
        context.findAncestorWidgetOfExactType<UncontrolledProviderScope>() !=
        null;

    Widget buildContent({
      required WeightUnit effectiveUnit,
      required bool autoStartRest,
      required bool hapticFeedback,
      required bool coachmarkEnabled,
      VoidCallback? onDismissCoachmark,
      int? streakWeeks,
    }) {
      return AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          if (controller.isFinished) {
            return _WorkoutSummaryScreen(
              summary: controller.summary,
              femaleAvatar: femaleAvatar,
              weightUnit: effectiveUnit,
              streakWeeks: streakWeeks,
              onSave: onSave,
              onDiscard: onDiscard,
            );
          }
          return _WorkoutActiveScreen(
            controller: controller,
            onMinimize: onMinimize,
            weightUnit: effectiveUnit,
            autoStartRest: autoStartRest,
            hapticFeedback: hapticFeedback,
            coachmarkEnabled: coachmarkEnabled,
            onDismissCoachmark: onDismissCoachmark,
          );
        },
      );
    }

    if (!hasProviderScope) {
      return buildContent(
        effectiveUnit: weightUnit ?? WeightUnit.kg,
        autoStartRest: true,
        hapticFeedback: true,
        coachmarkEnabled: showCoachmark ?? false,
      );
    }

    return Consumer(
      builder: (context, ref, _) {
        final settings = ref.watch(userSettingsProvider);
        final streakWeeks = settings.previewEmptyData
            ? null
            : ref.watch(
                workoutStatsProvider.select((s) => s.currentStreakWeeks),
              );
        final seen = showCoachmark == null
            ? ref.watch(workoutCoachmarkSeenProvider)
            : true;
        return buildContent(
          effectiveUnit: weightUnit ?? settings.weightUnit,
          autoStartRest: settings.autoStartRest,
          hapticFeedback: settings.hapticFeedback,
          coachmarkEnabled: showCoachmark ?? !seen,
          onDismissCoachmark: showCoachmark == null
              ? () =>
                    ref.read(workoutCoachmarkSeenProvider.notifier).state = true
              : null,
          streakWeeks: streakWeeks,
        );
      },
    );
  }
}

Color _mutedTextColor(BuildContext context) {
  final p = context.gains;
  return Theme.of(context).brightness == Brightness.dark
      ? p.secondary
      : p.muted;
}

String _duration(Duration value) {
  final total = math.max(0, value.inSeconds);
  return '${(total ~/ 60).toString().padLeft(2, '0')}:${(total % 60).toString().padLeft(2, '0')}';
}

String _summaryDurationLabel(Duration duration) {
  final minutes = duration.inMinutes;
  if (minutes < 1) return '<1 min';
  return '$minutes min';
}

String _shortSpanishDate(DateTime date) {
  const months = [
    'ENE',
    'FEB',
    'MAR',
    'ABR',
    'MAY',
    'JUN',
    'JUL',
    'AGO',
    'SEP',
    'OCT',
    'NOV',
    'DIC',
  ];
  return '${date.day} ${months[date.month - 1]}';
}

class _WorkoutActiveScreen extends StatefulWidget {
  const _WorkoutActiveScreen({
    required this.controller,
    required this.onMinimize,
    required this.weightUnit,
    required this.autoStartRest,
    required this.hapticFeedback,
    required this.coachmarkEnabled,
    this.onDismissCoachmark,
  });

  final WorkoutSessionController controller;
  final VoidCallback onMinimize;
  final WeightUnit weightUnit;
  final bool autoStartRest;
  final bool hapticFeedback;
  final bool coachmarkEnabled;
  final VoidCallback? onDismissCoachmark;

  @override
  State<_WorkoutActiveScreen> createState() => _WorkoutActiveScreenState();
}

class _WorkoutActiveScreenState extends State<_WorkoutActiveScreen>
    with WidgetsBindingObserver {
  final _stackKey = GlobalKey();
  final _segmentedKey = GlobalKey();
  Rect? _targetRect;
  bool _localDismissed = false;
  bool _measureScheduled = false;

  bool get _shouldShowCoachmark =>
      widget.coachmarkEnabled &&
      !_localDismissed &&
      !widget.controller.showLoad;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleTargetMeasurement();
  }

  @override
  void didUpdateWidget(covariant _WorkoutActiveScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.coachmarkEnabled != oldWidget.coachmarkEnabled &&
        widget.coachmarkEnabled) {
      _localDismissed = false;
    }
    if (_shouldShowCoachmark) {
      _scheduleTargetMeasurement();
    }
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    if (_shouldShowCoachmark) {
      _scheduleTargetMeasurement();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _scheduleTargetMeasurement() {
    if (_measureScheduled) return;
    _measureScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureScheduled = false;
      if (!mounted || !_shouldShowCoachmark) return;
      _measureTarget();
    });
  }

  void _measureTarget() {
    final nextRect = measureCoachmarkTarget(_segmentedKey, _stackKey);
    if (nextRect == null) return;
    if (coachmarkRectChanged(_targetRect, nextRect)) {
      setState(() => _targetRect = nextRect);
    }
  }

  void _dismissCoachmark() {
    if (!_localDismissed) {
      setState(() => _localDismissed = true);
    }
    widget.onDismissCoachmark?.call();
  }

  void _handleSelectMode(bool load) {
    final shouldDismiss = load && _shouldShowCoachmark;
    widget.controller.setMode(load);
    if (shouldDismiss) {
      _dismissCoachmark();
    }
  }

  Future<void> _finish(BuildContext context) async {
    final allCompleted = widget.controller.allCompleted;
    final confirmed = await showGainsConfirmDialog(
      context,
      dialogKey: const ValueKey('workout-finish-dialog'),
      title: allCompleted
          ? '¿Finalizar entrenamiento?'
          : '¿Terminar entrenamiento antes?',
      message: allCompleted
          ? 'Completaste todas las series. Revisa el resumen para guardarlo en tu historial.'
          : 'Tu progreso registrado hasta ahora se guardará en el resumen de la sesión.',
      confirmLabel: allCompleted ? 'Finalizar' : 'Terminar',
      cancelLabel: 'Cancelar',
      variant: allCompleted
          ? GainsConfirmVariant.primary
          : GainsConfirmVariant.danger,
      icon: allCompleted
          ? HugeIcons.strokeRoundedCheckmarkCircle02
          : HugeIcons.strokeRoundedAlert02,
    );
    if (confirmed) widget.controller.finish();
  }

  Future<void> _openRest(
    BuildContext context, {
    bool startIfNeeded = false,
  }) async {
    if (startIfNeeded && !widget.controller.hasRest) {
      widget.controller.startRest();
    }
    if (!widget.controller.hasRest || !context.mounted) return;
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Descanso',
      barrierColor: Colors.black.withValues(alpha: .36),
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (dialogContext, _, _) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: _RestOverlay(
              controller: widget.controller,
              weightUnit: widget.weightUnit,
              onClose: () => Navigator.pop(dialogContext),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final muted = _mutedTextColor(context);
    final controller = widget.controller;
    final current = controller.current;
    final next = controller.exerciseIndex + 1 < controller.progress.length
        ? controller.progress[controller.exerciseIndex + 1].exercise.name
        : null;

    if (_shouldShowCoachmark) {
      _scheduleTargetMeasurement();
    }

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, _) {
          if (_shouldShowCoachmark) {
            _scheduleTargetMeasurement();
          }
          return Stack(
            key: _stackKey,
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 393),
                  child: SafeArea(
                    child: Column(
                      children: [
                        Expanded(
                          child: NotificationListener<ScrollNotification>(
                            onNotification: (_) {
                              if (_shouldShowCoachmark) {
                                _scheduleTargetMeasurement();
                              }
                              return false;
                            },
                            child: ListView(
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                20,
                                20,
                                12,
                              ),
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    _IconButton(
                                      label: 'Minimizar entrenamiento',
                                      icon: HugeIcons.strokeRoundedArrowDown01,
                                      onTap: widget.onMinimize,
                                    ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              'TIEMPO TRANSCURRIDO',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 13,
                                                height: 18 / 13,
                                                color: muted,
                                              ),
                                            ),
                                            Text(
                                              _duration(controller.elapsed),
                                              style: TextStyle(
                                                fontFamily: 'Space Mono',
                                                fontSize: 22,
                                                height: 28 / 22,
                                                fontWeight: FontWeight.bold,
                                                color: p.text,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    _IconButton(
                                      label: 'Terminar entrenamiento',
                                      icon: HugeIcons.strokeRoundedStop,
                                      background: const Color(0xffdc2626),
                                      foreground: Colors.white,
                                      onTap: () => _finish(context),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  'EJERCICIO ${controller.exerciseIndex + 1} DE ${controller.progress.length}',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Space Mono',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    height: 14 / 12,
                                    color: muted,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                _ExercisePanel(
                                  controller: controller,
                                  weightUnit: widget.weightUnit,
                                  hapticFeedback: widget.hapticFeedback,
                                  segmentedKey: _segmentedKey,
                                  onSelectMode: _handleSelectMode,
                                  onRest: () =>
                                      _openRest(context, startIfNeeded: true),
                                ),
                                const SizedBox(height: 20),
                                _SetsPanel(
                                  controller: controller,
                                  weightUnit: widget.weightUnit,
                                  onRemove: (index) {
                                    final exIndex = controller.exerciseIndex;
                                    final removed = current.sets[index];
                                    if (!controller.removeSet(index)) return;
                                    final messenger = ScaffoldMessenger.of(
                                      context,
                                    );
                                    messenger.hideCurrentSnackBar();
                                    messenger.showSnackBar(
                                      SnackBar(
                                        duration: const Duration(seconds: 4),
                                        content: Text(
                                          'Serie ${index + 1} eliminada',
                                        ),
                                        action: SnackBarAction(
                                          label: 'Deshacer',
                                          onPressed: () {
                                            controller.insertSet(
                                              index,
                                              removed,
                                              exerciseIndex: exIndex,
                                            );
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                  onComplete: (index) {
                                    final wasCompleted =
                                        current.sets[index].completed;
                                    final changed = controller.toggleSet(
                                      index,
                                      autoStartRest: widget.autoStartRest,
                                    );
                                    if (!changed) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Ingresa un peso válido y al menos una repetición.',
                                          ),
                                        ),
                                      );
                                    } else if (!wasCompleted) {
                                      if (widget.hapticFeedback) {
                                        HapticFeedback.lightImpact();
                                      }
                                      if (widget.autoStartRest) {
                                        _openRest(context);
                                      }
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
                          child: Row(
                            children: [
                              _IconButton(
                                label: 'Ejercicio anterior',
                                icon: HugeIcons.strokeRoundedArrowLeft01,
                                size: 52,
                                radius: 16,
                                background: p.card,
                                onTap: controller.exerciseIndex > 0
                                    ? () => controller.selectExercise(
                                        controller.exerciseIndex - 1,
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _SmallButton(
                                  label: next == null
                                      ? 'Finalizar entrenamiento'
                                      : 'Siguiente: $next',
                                  icon: HugeIcons.strokeRoundedArrowRight01,
                                  height: 52,
                                  radius: 16,
                                  spread: true,
                                  onTap: next == null
                                      ? () => _finish(context)
                                      : () => controller.selectExercise(
                                          controller.exerciseIndex + 1,
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_shouldShowCoachmark &&
                  _targetRect != null &&
                  _targetRect!.bottom > 0 &&
                  _targetRect!.top < MediaQuery.sizeOf(context).height)
                Positioned.fill(
                  child: WorkoutCoachmarkOverlay(
                    targetRect: _targetRect!,
                    onSkip: _dismissCoachmark,
                    onNext: () => _handleSelectMode(true),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ExercisePanel extends StatelessWidget {
  const _ExercisePanel({
    required this.controller,
    required this.weightUnit,
    required this.hapticFeedback,
    required this.segmentedKey,
    required this.onSelectMode,
    required this.onRest,
  });

  final WorkoutSessionController controller;
  final WeightUnit weightUnit;
  final bool hapticFeedback;
  final GlobalKey segmentedKey;
  final ValueChanged<bool> onSelectMode;
  final VoidCallback onRest;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final exercise = controller.current.exercise;
    final pending =
        controller.current.sets.where((s) => !s.completed).firstOrNull ??
        controller.current.sets.last;
    final record = exercise.previousWeight;
    final isPr = record != null && pending.weight > record;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: onRest,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: p.elevated,
                    border: Border.all(color: p.border),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      HugeIcon(
                        icon: HugeIcons.strokeRoundedTimer02,
                        size: 16,
                        color: p.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _duration(
                          controller.hasRest
                              ? controller.remainingRest
                              : controller.restDuration,
                        ),
                        style: TextStyle(
                          color: p.primary,
                          fontFamily: 'Space Mono',
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (record != null) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: p.gold.withValues(alpha: .14),
                      border: Border.all(color: p.gold),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'PR ${formatWeight(record, weightUnit, decimals: 1, trimTrailingZero: false)}',
                        style: TextStyle(
                          fontFamily: 'Space Mono',
                          color: p.gold,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Container(
            key: segmentedKey,
            height: 38,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: p.elevated,
              border: Border.all(color: p.border),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _Segment(
                  label: 'Técnica',
                  selected: !controller.showLoad,
                  onTap: () => onSelectMode(false),
                ),
                _Segment(
                  label: 'Carga',
                  selected: controller.showLoad,
                  onTap: () => onSelectMode(true),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: controller.showLoad
                ? _LoadVisualizer(
                    key: const ValueKey('load'),
                    controller: controller,
                    weight: pending.weight,
                    weightUnit: weightUnit,
                    hapticFeedback: hapticFeedback,
                    isPr: isPr,
                  )
                : exercise.imageAsset == null
                ? ExerciseMediaView(
                    key: const ValueKey('technique'),
                    exerciseId: exercise.id,
                    kind: ExerciseMediaKind.animation,
                    equipment: exercise.equipment,
                    width: double.infinity,
                    height: 148,
                    borderRadius: 24,
                    fit: BoxFit.contain,
                    showOfflineHint: true,
                  )
                : Container(
                    key: const ValueKey('technique'),
                    width: double.infinity,
                    height: 148,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xffedf2f7) : Colors.white,
                      border: Border.all(color: p.border),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Center(
                      child: Image.asset(
                        exercise.imageAsset!,
                        width: 140,
                        height: 140,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 12),
          Text(
            exercise.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: p.elevated,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              exercise.muscle.toUpperCase(),
              style: TextStyle(
                fontSize: 12,
                height: 14 / 12,
                letterSpacing: .6,
                fontWeight: FontWeight.w600,
                color: p.secondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? p.card : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: isDark
                          ? Colors.black.withValues(alpha: .28)
                          : const Color(0x0F0F172A),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : const [],
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? p.text : p.secondary,
              fontSize: 12,
              height: 14 / 12,
              fontWeight: FontWeight.w600,
              letterSpacing: .6,
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadVisualizer extends StatelessWidget {
  const _LoadVisualizer({
    super.key,
    required this.controller,
    required this.weight,
    required this.weightUnit,
    required this.hapticFeedback,
    required this.isPr,
  });
  final WorkoutSessionController controller;
  final double weight;
  final WeightUnit weightUnit;
  final bool hapticFeedback;
  final bool isPr;
  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final equipment = controller.current.exercise.equipment;
    final amounts = weightUnit == WeightUnit.kg
        ? const [-5.0, -2.5, 2.5, 5.0]
        : const [-10.0, -5.0, 5.0, 10.0];
    return Column(
      children: [
        GainsLoadGraphic(
          equipment: equipment,
          weight: weight,
          isPersonalRecord: isPr,
          unit: weightUnit,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < amounts.length; i++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: i == amounts.length - 1 ? 0 : 8,
                  ),
                  child: InkWell(
                    onTap: () {
                      if (hapticFeedback) {
                        HapticFeedback.selectionClick();
                      }
                      controller.adjustWeight(amounts[i], unit: weightUnit);
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: amounts[i] > 0 ? p.elevated : p.card,
                        border: Border.all(color: p.border),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${amounts[i] > 0 ? '+' : ''}${amounts[i] % 1 == 0 ? amounts[i].toInt() : amounts[i]}',
                        style: TextStyle(
                          fontFamily: 'Space Mono',
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: p.text,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: context.gains.card,
        border: Border.all(color: context.gains.border),
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark
            ? const []
            : const [
                BoxShadow(
                  color: Color(0x0F0F172A),
                  offset: Offset(0, 4),
                  blurRadius: 16,
                ),
              ],
      ),
      child: child,
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({
    required this.label,
    required this.icon,
    this.onTap,
    this.size = 40,
    this.radius = 12,
    this.background,
    this.foreground,
  });
  final String label;
  final List<List<dynamic>> icon;
  final VoidCallback? onTap;
  final double size;
  final double radius;
  final Color? background, foreground;
  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        enabled: enabled,
        child: Opacity(
          opacity: enabled ? 1 : 0.45,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(radius),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: background ?? context.gains.elevated,
                border: Border.all(
                  color: background == null || background == context.gains.card
                      ? context.gains.border
                      : Colors.transparent,
                ),
                borderRadius: BorderRadius.circular(radius),
              ),
              child: Center(
                child: HugeIcon(
                  icon: icon,
                  color: foreground ?? context.gains.secondary,
                  size: 20,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SmallButton extends StatelessWidget {
  const _SmallButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.leadingIcon,
    this.color,
    this.foreground,
    this.height = 48,
    this.radius = 12,
    this.horizontalPadding = 14,
    this.spread = false,
    this.fitText = false,
  });
  final String label;
  final VoidCallback? onTap;
  final List<List<dynamic>>? icon;
  final List<List<dynamic>>? leadingIcon;
  final Color? color, foreground;
  final double height;
  final double radius;
  final double horizontalPadding;
  final bool spread;
  final bool fitText;
  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final enabled = onTap != null;
    final hasBorder = color == null || color == p.card || color == p.elevated;
    final textWidget = Text(
      label,
      maxLines: 1,
      overflow: fitText ? TextOverflow.visible : TextOverflow.ellipsis,
      textAlign: spread ? TextAlign.left : TextAlign.center,
      style: TextStyle(
        color: foreground ?? p.text,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: Container(
            height: height,
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            decoration: BoxDecoration(
              color: color ?? p.elevated,
              border: Border.all(
                color: hasBorder ? p.border : Colors.transparent,
              ),
              borderRadius: BorderRadius.circular(radius),
            ),
            child: Row(
              mainAxisSize: spread ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: spread
                  ? MainAxisAlignment.spaceBetween
                  : MainAxisAlignment.center,
              children: [
                if (leadingIcon != null) ...[
                  HugeIcon(
                    icon: leadingIcon!,
                    color: foreground ?? p.text,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: fitText
                      ? FittedBox(fit: BoxFit.scaleDown, child: textWidget)
                      : textWidget,
                ),
                if (icon != null) ...[
                  const SizedBox(width: 6),
                  HugeIcon(
                    icon: icon!,
                    color: foreground ?? p.secondary,
                    size: 20,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SetsPanel extends StatelessWidget {
  const _SetsPanel({
    required this.controller,
    required this.weightUnit,
    required this.onComplete,
    required this.onRemove,
  });
  final WorkoutSessionController controller;
  final WeightUnit weightUnit;
  final ValueChanged<int> onComplete;
  final ValueChanged<int> onRemove;
  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final muted = _mutedTextColor(context);
    final sets = controller.current.sets;
    final canRemove = sets.length > 1;
    return _Card(
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 28,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'SERIE',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: p.secondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: .4,
                    ),
                  ),
                ),
              ),
              const _Header('PREVIO', flex: 2),
              _Header(weightUnit.label.toUpperCase(), flex: 2),
              const _Header('REPS', flex: 2),
              const SizedBox(width: 36),
              if (canRemove) const SizedBox(width: 32),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < sets.length; i++) ...[
            Builder(
              builder: (context) {
                final set = sets[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 28,
                        child: Text(
                          '${i + 1}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Space Mono',
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: p.secondary,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          controller.current.exercise.previousWeight == null
                              ? '—'
                              : '${formatWeight(controller.current.exercise.previousWeight!, weightUnit, decimals: 0)} × ${controller.current.exercise.reps}',
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: muted,
                            fontSize: 12,
                            decoration: set.completed
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: AnimatedOpacity(
                            opacity: set.completed ? 0.55 : 1,
                            duration: const Duration(milliseconds: 180),
                            child: _SetInput(
                              key: ValueKey(
                                'weight-${controller.exerciseIndex}-${set.id}-${set.revision}-${weightUnit.name}',
                              ),
                              value: formatWeightValue(
                                set.weight,
                                weightUnit,
                                decimals: 1,
                                trimTrailingZero: false,
                              ),
                              label:
                                  'Peso serie ${i + 1} (${weightUnit.label})',
                              isValid: set.weightValid,
                              onChanged: (value) => controller.editWeightInput(
                                i,
                                value,
                                unit: weightUnit,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: AnimatedOpacity(
                            opacity: set.completed ? 0.55 : 1,
                            duration: const Duration(milliseconds: 180),
                            child: _SetInput(
                              key: ValueKey(
                                'reps-${controller.exerciseIndex}-${set.id}-${set.revision}',
                              ),
                              value: '${set.reps}',
                              label: 'Repeticiones serie ${i + 1}',
                              isValid: set.repsValid,
                              allowDecimal: false,
                              onChanged: (value) =>
                                  controller.editRepsInput(i, value),
                            ),
                          ),
                        ),
                      ),
                      Tooltip(
                        message: set.completed
                            ? 'Desmarcar serie ${i + 1}'
                            : 'Completar serie ${i + 1}',
                        child: InkWell(
                          onTap: () => onComplete(i),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: set.completed ? p.success : p.elevated,
                              border: Border.all(
                                color: set.completed ? p.success : p.border,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: HugeIcon(
                                icon: HugeIcons.strokeRoundedCheck,
                                color: set.completed ? Colors.white : muted,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (canRemove) ...[
                        const SizedBox(width: 4),
                        Tooltip(
                          message: 'Eliminar serie',
                          child: Semantics(
                            button: true,
                            label: 'Eliminar serie ${i + 1}',
                            child: InkWell(
                              key: ValueKey('remove-set-$i'),
                              onTap: () => onRemove(i),
                              borderRadius: BorderRadius.circular(8),
                              child: SizedBox(
                                width: 28,
                                height: 36,
                                child: Center(
                                  child: HugeIcon(
                                    icon: HugeIcons.strokeRoundedCancel01,
                                    color: muted,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ],
          const SizedBox(height: 6),
          _DashedAddSetButton(onTap: controller.addSet),
        ],
      ),
    );
  }
}

class _DashedAddSetButton extends StatelessWidget {
  const _DashedAddSetButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: CustomPaint(
          painter: _DashedBorderPainter(color: p.border, radius: 8),
          child: SizedBox(
            width: double.infinity,
            height: 40,
            child: Center(
              child: Text(
                '+ Añadir Serie',
                style: TextStyle(
                  fontSize: 14,
                  height: 18 / 14,
                  color: p.secondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});
  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect.deflate(0.5));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const dash = 5.0;
    const gap = 4.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

class _Header extends StatelessWidget {
  const _Header(this.text, {required this.flex});
  final String text;
  final int flex;
  @override
  Widget build(BuildContext context) => Expanded(
    flex: flex,
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: context.gains.secondary,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: .4,
      ),
    ),
  );
}

class _SetInput extends StatelessWidget {
  const _SetInput({
    super.key,
    required this.value,
    required this.label,
    required this.onChanged,
    this.isValid = true,
    this.allowDecimal = true,
  });
  final String value, label;
  final ValueChanged<String> onChanged;
  final bool isValid;
  final bool allowDecimal;
  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final borderColor = isValid ? p.border : const Color(0xffdc2626);
    return Semantics(
      label: label,
      textField: true,
      child: SizedBox(
        height: 40,
        child: TextFormField(
          initialValue: value,
          onChanged: onChanged,
          textAlign: TextAlign.center,
          keyboardType: allowDecimal
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.allow(
              allowDecimal ? RegExp(r'[0-9.,]') : RegExp(r'[0-9]'),
            ),
          ],
          style: TextStyle(
            fontFamily: 'Space Mono',
            color: p.text,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
          decoration: InputDecoration(
            labelText: null,
            hintText: '0',
            hintStyle: TextStyle(
              fontFamily: 'Space Mono',
              fontSize: 13,
              color: _mutedTextColor(context),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 3),
            filled: true,
            fillColor: p.input,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: isValid ? p.primary : const Color(0xffdc2626),
                width: 1.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RestOverlay extends StatefulWidget {
  const _RestOverlay({
    required this.controller,
    required this.weightUnit,
    required this.onClose,
  });
  final WorkoutSessionController controller;
  final WeightUnit weightUnit;
  final VoidCallback onClose;
  @override
  State<_RestOverlay> createState() => _RestOverlayState();
}

class _RestOverlayState extends State<_RestOverlay> {
  bool closed = false;
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTick);
  }

  void _onTick() {
    if (!widget.controller.hasRest && !closed) {
      closed = true;
      widget.onClose();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTick);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final muted = _mutedTextColor(context);
    final completed = widget.controller.current.sets
        .where((s) => s.completed)
        .length;
    final next = widget.controller.current.sets
        .where((s) => !s.completed)
        .firstOrNull;
    return Material(
      color: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Container(
          key: const ValueKey('workout-rest-dialog'),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: p.card,
            border: Border.all(color: p.border),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .22),
                blurRadius: 32,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: AnimatedBuilder(
            animation: widget.controller,
            builder: (context, _) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: p.primary.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'DESCANSO · SERIE $completed COMPLETADA',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: p.primary,
                      fontSize: 12,
                      letterSpacing: .4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  next == null
                      ? '¡Series completadas!'
                      : 'Siguiente: Serie ${completed + 1} · ${formatWeight(next.weight, widget.weightUnit, decimals: 1, trimTrailingZero: false)} × ${next.reps}',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.secondary, fontSize: 14),
                ),
                const SizedBox(height: 20),
                Container(
                  width: 168,
                  height: 168,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: p.background,
                    border: Border.all(color: p.primary, width: 5),
                    borderRadius: BorderRadius.circular(36),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _duration(widget.controller.remainingRest),
                        style: TextStyle(
                          fontFamily: 'Space Mono',
                          fontWeight: FontWeight.bold,
                          fontSize: 36,
                          color: p.text,
                        ),
                      ),
                      Text(
                        'de ${_duration(widget.controller.restDuration)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [-15, 15, 30]
                      .map(
                        (seconds) => Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: seconds == 30 ? 0 : 8,
                            ),
                            child: _SmallButton(
                              label: '${seconds > 0 ? '+' : ''}${seconds}s',
                              onTap: () =>
                                  widget.controller.adjustRest(seconds),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: _SmallButton(
                        label: 'Minimizar',
                        horizontalPadding: 10,
                        fitText: true,
                        onTap: () {
                          closed = true;
                          widget.onClose();
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 5,
                      child: _SmallButton(
                        label: 'Omitir descanso',
                        horizontalPadding: 10,
                        fitText: true,
                        color: p.primary,
                        foreground: Colors.white,
                        onTap: widget.controller.skipRest,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WorkoutSummaryScreen extends StatefulWidget {
  const _WorkoutSummaryScreen({
    required this.summary,
    required this.femaleAvatar,
    required this.weightUnit,
    required this.streakWeeks,
    required this.onSave,
    required this.onDiscard,
  });
  final WorkoutSummary summary;
  final bool femaleAvatar;
  final WeightUnit weightUnit;
  final int? streakWeeks;
  final ValueChanged<WorkoutSummary> onSave;
  final VoidCallback onDiscard;
  @override
  State<_WorkoutSummaryScreen> createState() => _WorkoutSummaryScreenState();
}

class _WorkoutSummaryScreenState extends State<_WorkoutSummaryScreen> {
  bool expanded = false;
  bool _discardDialogOpen = false;

  String get volumeLabel =>
      formatVolume(widget.summary.volume, widget.weightUnit);

  Future<void> _confirmDiscard() async {
    if (_discardDialogOpen || !mounted) return;
    _discardDialogOpen = true;
    try {
      final discard = await showGainsConfirmDialog(
        context,
        dialogKey: const ValueKey('workout-discard-dialog'),
        title: '¿Descartar entrenamiento?',
        message: 'Se perderá el progreso de esta sesión.',
        confirmLabel: 'Descartar',
        cancelLabel: 'Cancelar',
        variant: GainsConfirmVariant.danger,
        icon: HugeIcons.strokeRoundedDelete01,
      );
      if (discard && mounted) widget.onDiscard();
    } finally {
      _discardDialogOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final muted = _mutedTextColor(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final summary = widget.summary;
    final hasCompletedSets = summary.completedSets > 0;
    final effectiveStreak = widget.streakWeeks == null
        ? null
        : (hasCompletedSets
              ? math.max(1, widget.streakWeeks!)
              : widget.streakWeeks!);
    final done = summary.exercises.where((e) => e.completedSets > 0).toList();
    final completedAt = summary.completedAt;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _confirmDiscard();
        }
      },
      child: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 393),
            child: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '¡Entreno Finalizado!',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                            const SizedBox(width: 12),
                            _IconButton(
                              label: 'Descartar entrenamiento',
                              icon: HugeIcons.strokeRoundedDelete01,
                              foreground: const Color(0xffdc2626),
                              background: const Color(0x1fdc2626),
                              onTap: _confirmDiscard,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _Card(
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: p.gold.withValues(alpha: .12),
                                        border: Border.all(color: p.gold),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          HugeIcon(
                                            icon: HugeIcons.strokeRoundedFire02,
                                            size: 13,
                                            color: p.gold,
                                          ),
                                          const SizedBox(width: 4),
                                          Flexible(
                                            child: Text(
                                              'ENTRENAMIENTO COMPLETADO',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: p.gold,
                                                fontSize: 10,
                                                fontFamily: 'Space Mono',
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (completedAt != null) ...[
                                    const SizedBox(width: 8),
                                    Text(
                                      '${_shortSpanishDate(completedAt)} · GAINS',
                                      style: TextStyle(
                                        color: muted,
                                        fontSize: 10,
                                        fontFamily: 'Space Mono',
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              SizedBox(
                                height: 180,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Container(
                                      width: 145,
                                      height: 145,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: p.primary.withValues(alpha: .08),
                                        boxShadow: [
                                          BoxShadow(
                                            color: p.primary.withValues(
                                              alpha: .12,
                                            ),
                                            blurRadius: 35,
                                            spreadRadius: 10,
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (widget.femaleAvatar)
                                      Image.asset(
                                        'assets/figma/cat_female_victory.png',
                                        height: 180,
                                        width: 180,
                                        fit: BoxFit.contain,
                                      )
                                    else ...[
                                      Image.asset(
                                        'assets/figma/cat_male_victory_base.png',
                                        height: 180,
                                        width: 180,
                                        fit: BoxFit.contain,
                                      ),
                                      Image.asset(
                                        'assets/figma/cat_male_victory_overlay.png',
                                        height: 180,
                                        width: 180,
                                        fit: BoxFit.contain,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              Text(
                                summary.routineName.toUpperCase(),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Space Mono',
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                  color: p.primary,
                                  letterSpacing: .6,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  volumeLabel,
                                  style: TextStyle(
                                    fontFamily: 'Space Mono',
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: p.text,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: _SummaryMetric(
                                      value: _summaryDurationLabel(
                                        summary.duration,
                                      ),
                                      label: 'DURACIÓN',
                                    ),
                                  ),
                                  Expanded(
                                    child: _SummaryMetric(
                                      value: '${summary.completedSets}',
                                      label: 'SERIES',
                                    ),
                                  ),
                                  Expanded(
                                    child: _SummaryMetric(
                                      value: '${done.length}',
                                      label: 'EJERCICIOS',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _Card(
                          child: Row(
                            children: [
                              HugeIcon(
                                icon: HugeIcons.strokeRoundedFire02,
                                color: p.gold,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Racha',
                                  style: TextStyle(
                                    color: p.text,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                effectiveStreak != null && effectiveStreak > 0
                                    ? '$effectiveStreak sem'
                                    : '—',
                                style: TextStyle(
                                  color:
                                      effectiveStreak != null &&
                                          effectiveStreak > 0
                                      ? p.text
                                      : p.secondary,
                                  fontFamily: 'Space Mono',
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (summary.personalRecord != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? p.gold.withValues(alpha: .11)
                                  : p.card,
                              border: Border.all(color: p.gold),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: p.gold.withValues(alpha: .16),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Center(
                                    child: HugeIcon(
                                      icon: HugeIcons.strokeRoundedAward01,
                                      color: p.gold,
                                      size: 22,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'NUEVO RÉCORD (PR)',
                                        style: TextStyle(
                                          color: p.gold,
                                          fontSize: 10,
                                          letterSpacing: .4,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        summary.personalRecordExerciseName ??
                                            '',
                                        style: TextStyle(
                                          color: p.text,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  formatWeight(
                                    summary.personalRecord!,
                                    widget.weightUnit,
                                    decimals: 1,
                                    trimTrailingZero: false,
                                  ),
                                  style: TextStyle(
                                    fontFamily: 'Space Mono',
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: p.text,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        _Card(
                          padding: EdgeInsets.zero,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => setState(() => expanded = !expanded),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${done.length} ${done.length == 1 ? 'ejercicio completado' : 'ejercicios completados'}',
                                          style: TextStyle(
                                            color: p.text,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      HugeIcon(
                                        icon: expanded
                                            ? HugeIcons.strokeRoundedArrowUp01
                                            : HugeIcons
                                                  .strokeRoundedArrowDown01,
                                        size: 20,
                                        color: p.secondary,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    done.isEmpty
                                        ? 'Aún no hay series registradas.'
                                        : done.map((e) => e.name).join(' · '),
                                    maxLines: expanded ? 4 : 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: p.secondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                  if (expanded) ...[
                                    const SizedBox(height: 10),
                                    for (final entry in done)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                entry.name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: p.text,
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              '${entry.completedSets} ${entry.completedSets == 1 ? 'serie' : 'series'}',
                                              style: TextStyle(
                                                fontFamily: 'Space Mono',
                                                color: p.secondary,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!hasCompletedSets) ...[
                          Text(
                            'Completa al menos una serie para guardar',
                            key: const ValueKey('workout-empty-save-hint'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: muted,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        Row(
                          children: [
                            _SmallButton(
                              label: 'Compartir',
                              leadingIcon: HugeIcons.strokeRoundedShare08,
                              color: p.card,
                              foreground: p.text,
                              height: 52,
                              radius: 14,
                              onTap: () async {
                                await Clipboard.setData(
                                  ClipboardData(
                                    text:
                                        'Entrené ${summary.routineName}: $volumeLabel en ${summary.completedSets} ${summary.completedSets == 1 ? 'serie' : 'series'}.',
                                  ),
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Resumen copiado al portapapeles',
                                      ),
                                    ),
                                  );
                                }
                              },
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _SmallButton(
                                key: const ValueKey('workout-save-history-btn'),
                                label: 'Guardar en Historial',
                                color: p.primary,
                                foreground: Colors.white,
                                height: 52,
                                radius: 14,
                                onTap: hasCompletedSets
                                    ? () => widget.onSave(summary)
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.value, required this.label});
  final String value, label;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          value,
          style: TextStyle(
            fontFamily: 'Space Mono',
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: context.gains.text,
          ),
        ),
      ),
      const SizedBox(height: 2),
      Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 10,
          letterSpacing: .4,
          color: _mutedTextColor(context),
        ),
      ),
    ],
  );
}
