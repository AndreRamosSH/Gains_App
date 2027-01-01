import 'dart:ui';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../design_system/gains_theme.dart';
import '../domain/workout_session.dart';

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
  });
  final WorkoutSessionController controller;
  final VoidCallback onMinimize, onDiscard;
  final ValueChanged<WorkoutSummary> onSave;
  final bool femaleAvatar;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) => controller.isFinished
        ? _WorkoutSummaryScreen(
            summary: controller.summary,
            femaleAvatar: femaleAvatar,
            onSave: onSave,
            onDiscard: onDiscard,
          )
        : _WorkoutActiveScreen(controller: controller, onMinimize: onMinimize),
  );
}

String _duration(Duration value) {
  final total = math.max(0, value.inSeconds);
  return '${(total ~/ 60).toString().padLeft(2, '0')}:${(total % 60).toString().padLeft(2, '0')}';
}

class _WorkoutActiveScreen extends StatelessWidget {
  const _WorkoutActiveScreen({
    required this.controller,
    required this.onMinimize,
  });
  final WorkoutSessionController controller;
  final VoidCallback onMinimize;

  Future<void> _finish(BuildContext context) async {
    final p = context.gains;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: p.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: ConstrainedBox(
          key: const ValueKey('workout-finish-dialog'),
          constraints: const BoxConstraints(maxWidth: 340),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0x1fdc2626),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: HugeIcon(
                      icon: HugeIcons.strokeRoundedAlert02,
                      color: Color(0xffdc2626),
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '¿Terminar entrenamiento antes?',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Tu progreso registrado hasta ahora se guardará en el resumen de la sesión.',
                  style: TextStyle(
                    fontSize: 15,
                    height: 20 / 15,
                    color: p.secondary,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _SmallButton(
                        label: 'Cancelar',
                        onTap: () => Navigator.pop(dialogContext, false),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SmallButton(
                        label: 'Terminar',
                        color: const Color(0xffdc2626),
                        foreground: Colors.white,
                        onTap: () => Navigator.pop(dialogContext, true),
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
    if (confirmed == true) controller.finish();
  }

  Future<void> _openRest(
    BuildContext context, {
    bool startIfNeeded = false,
  }) async {
    if (startIfNeeded && !controller.hasRest) controller.startRest();
    if (!controller.hasRest || !context.mounted) return;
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
              controller: controller,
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
    final current = controller.current;
    final next = controller.exerciseIndex + 1 < controller.progress.length
        ? controller.progress[controller.exerciseIndex + 1].exercise.name
        : null;
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 393),
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _IconButton(
                            label: 'Minimizar entrenamiento',
                            icon: HugeIcons.strokeRoundedArrowDown01,
                            onTap: onMinimize,
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  'TIEMPO TRANSCURRIDO',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: p.muted,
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
                          _IconButton(
                            label: 'Terminar entrenamiento',
                            icon: HugeIcons.strokeRoundedStop,
                            background: const Color(0xffdc2626),
                            foreground: Colors.white,
                            onTap: () => _finish(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'EJERCICIO ${controller.exerciseIndex + 1} DE ${controller.progress.length}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Space Mono',
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: p.muted,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _ExercisePanel(
                        controller: controller,
                        onRest: () => _openRest(context, startIfNeeded: true),
                      ),
                      const SizedBox(height: 20),
                      _SetsPanel(
                        controller: controller,
                        onComplete: (index) {
                          final wasCompleted = current.sets[index].completed;
                          final changed = controller.toggleSet(index);
                          if (!changed) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Ingresa un peso válido y al menos una repetición.',
                                ),
                              ),
                            );
                          } else if (!wasCompleted) {
                            _openRest(context);
                          }
                        },
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _IconButton(
                        label: 'Ejercicio anterior',
                        icon: HugeIcons.strokeRoundedArrowLeft01,
                        size: 52,
                        onTap: controller.exerciseIndex > 0
                            ? () => controller.selectExercise(
                                controller.exerciseIndex - 1,
                              )
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: _SmallButton(
                          label: next == null
                              ? 'Finalizar entrenamiento'
                              : 'Siguiente: $next',
                          icon: HugeIcons.strokeRoundedArrowRight01,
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
    );
  }
}

class _ExercisePanel extends StatelessWidget {
  const _ExercisePanel({required this.controller, required this.onRest});
  final WorkoutSessionController controller;
  final VoidCallback onRest;
  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final exercise = controller.current.exercise;
    final pending =
        controller.current.sets.where((s) => !s.completed).firstOrNull ??
        controller.current.sets.last;
    final record = exercise.previousWeight;
    final isPr = record != null && pending.weight >= record;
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
              if (record != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: p.gold.withValues(alpha: .12),
                    border: Border.all(color: p.gold),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'PR ${record.toStringAsFixed(1)} kg',
                    style: TextStyle(
                      fontFamily: 'Space Mono',
                      color: p.gold,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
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
                  onTap: () => controller.setMode(false),
                ),
                _Segment(
                  label: 'Carga',
                  selected: controller.showLoad,
                  onTap: () => controller.setMode(true),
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
                    isPr: isPr,
                  )
                : Container(
                    key: const ValueKey('technique'),
                    width: double.infinity,
                    height: 148,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: p.border),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: exercise.imageAsset == null
                        ? Center(
                            child: Text(
                              'Material visual pendiente para ${exercise.name}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: p.secondary,
                                fontSize: 14,
                              ),
                            ),
                          )
                        : Center(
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
          Text(exercise.name, style: Theme.of(context).textTheme.titleLarge),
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
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? context.gains.card : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? context.gains.text : context.gains.secondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: .6,
          ),
        ),
      ),
    ),
  );
}

class _LoadVisualizer extends StatelessWidget {
  const _LoadVisualizer({
    super.key,
    required this.controller,
    required this.weight,
    required this.isPr,
  });
  final WorkoutSessionController controller;
  final double weight;
  final bool isPr;
  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final color = isPr ? p.gold : p.primary;
    final count = (weight / 5).floor().clamp(0, 10);
    final equipment = controller.current.exercise.equipment;
    return Column(
      children: [
        Container(
          height: 152,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isPr ? color.withValues(alpha: .11) : p.background,
            border: Border.all(color: isPr ? color : p.border),
            borderRadius: BorderRadius.circular(10),
          ),
          child: equipment == 'Polea'
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 124,
                      height: 130,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned(
                            left: 32,
                            top: 2,
                            bottom: 2,
                            child: Container(width: 2, color: p.border),
                          ),
                          Positioned(
                            right: 40,
                            top: 2,
                            bottom: 2,
                            child: Container(width: 2, color: p.border),
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              10,
                              (i) => AnimatedContainer(
                                duration: Duration(milliseconds: 220 + 25 * i),
                                width: 92,
                                height: 8,
                                margin: const EdgeInsets.only(bottom: 3),
                                decoration: BoxDecoration(
                                  color: i < count ? color : p.border,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (isPr)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                '¡NUEVO PR!',
                                style: TextStyle(
                                  fontFamily: 'Space Mono',
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          const SizedBox(height: 6),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${weight.toStringAsFixed(1)} kg',
                              style: TextStyle(
                                fontFamily: 'Space Mono',
                                color: color,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            '${(weight / 5).floor()} placas × 5 kg${weight % 5 == 2.5 ? ' + 2.5 kg' : ''}',
                            style: TextStyle(color: p.secondary, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : _HorizontalLoadGraphic(
                  equipment: equipment,
                  weight: weight,
                  color: color,
                  isPr: isPr,
                ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [-5.0, -2.5, 2.5, 5.0]
              .map(
                (amount) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        controller.adjustWeight(amount);
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: amount > 0 ? p.elevated : p.card,
                          border: Border.all(color: p.border),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${amount > 0 ? '+' : ''}${amount % 1 == 0 ? amount.toInt() : amount}',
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
              )
              .toList(),
        ),
      ],
    );
  }
}

class _HorizontalLoadGraphic extends StatelessWidget {
  const _HorizontalLoadGraphic({
    required this.equipment,
    required this.weight,
    required this.color,
    required this.isPr,
  });
  final String equipment;
  final double weight;
  final Color color;
  final bool isPr;
  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final dumbbell = equipment == 'Mancuernas';
    final machine = equipment == 'Máquina';
    final perSide = machine
        ? weight / 2
        : dumbbell
        ? math.max(0.0, (weight - 2) / 2)
        : math.max(0.0, (weight - 20) / 2);
    final plates = (perSide / 5).ceil().clamp(0, 4);
    final title = machine
        ? 'MÁQUINA · 2 PIVOTES'
        : dumbbell
        ? 'Par (×2) · Mango 2 kg'
        : 'Barra 20 kg';
    final detail = machine
        ? 'Total: ${weight.toStringAsFixed(1)} kg'
        : '${perSide.toStringAsFixed(1)} kg por lado';
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.secondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 10,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isPr ? p.gold : p.text,
                  fontFamily: 'Space Mono',
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        Expanded(
          child: Center(
            child: SizedBox(
              height: 74,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    height: 7,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: p.secondary.withValues(alpha: .28),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  if (machine)
                    Container(
                      width: 60,
                      height: 52,
                      decoration: BoxDecoration(
                        color: p.elevated,
                        border: Border.all(
                          color: p.secondary.withValues(alpha: .35),
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Container(
                          width: 7,
                          height: 30,
                          decoration: BoxDecoration(
                            color: p.secondary.withValues(alpha: .3),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  if (dumbbell)
                    Container(
                      width: 72,
                      height: 10,
                      decoration: BoxDecoration(
                        color: p.secondary.withValues(alpha: .5),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  for (var i = 0; i < plates; i++) ...[
                    Positioned(
                      left: 48.0 + i * 11,
                      child: AnimatedContainer(
                        duration: Duration(milliseconds: 200 + i * 25),
                        width: 9,
                        height: 35.0 + i * 7,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 48.0 + i * 11,
                      child: AnimatedContainer(
                        duration: Duration(milliseconds: 200 + i * 25),
                        width: 9,
                        height: 35.0 + i * 7,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        Text(
          dumbbell
              ? '${weight.toStringAsFixed(1)} kg c/u · Total: ${(weight * 2).toStringAsFixed(1)} kg'
              : 'Total: ${weight.toStringAsFixed(1)} kg',
          style: TextStyle(
            fontFamily: 'Space Mono',
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isPr ? p.gold : p.text,
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: context.gains.card,
      border: Border.all(color: context.gains.border),
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: .04),
          offset: const Offset(0, 4),
          blurRadius: 16,
        ),
      ],
    ),
    child: child,
  );
}

class _IconButton extends StatelessWidget {
  const _IconButton({
    required this.label,
    required this.icon,
    this.onTap,
    this.size = 40,
    this.background,
    this.foreground,
  });
  final String label;
  final List<List<dynamic>> icon;
  final VoidCallback? onTap;
  final double size;
  final Color? background, foreground;
  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: Semantics(
      button: true,
      label: label,
      enabled: onTap != null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: background ?? context.gains.elevated,
            border: Border.all(
              color: background == null
                  ? context.gains.border
                  : Colors.transparent,
            ),
            borderRadius: BorderRadius.circular(12),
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
  );
}

class _SmallButton extends StatelessWidget {
  const _SmallButton({
    required this.label,
    this.onTap,
    this.icon,
    this.color,
    this.foreground,
  });
  final String label;
  final VoidCallback? onTap;
  final List<List<dynamic>>? icon;
  final Color? color, foreground;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: color ?? context.gains.elevated,
        border: Border.all(
          color: color == null ? context.gains.border : Colors.transparent,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: foreground ?? context.gains.text,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (icon != null) ...[
            const SizedBox(width: 4),
            HugeIcon(
              icon: icon!,
              color: foreground ?? context.gains.secondary,
              size: 20,
            ),
          ],
        ],
      ),
    ),
  );
}

class _SetsPanel extends StatelessWidget {
  const _SetsPanel({required this.controller, required this.onComplete});
  final WorkoutSessionController controller;
  final ValueChanged<int> onComplete;
  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    return _Card(
      child: Column(
        children: [
          Row(
            children: [
              _Header('SERIE', flex: 1),
              _Header('PREVIO', flex: 2),
              _Header('KG', flex: 2),
              _Header('REPS', flex: 2),
              const SizedBox(width: 40),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < controller.current.sets.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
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
                          : '${controller.current.exercise.previousWeight!.toStringAsFixed(0)} kg × ${controller.current.exercise.reps}',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.muted,
                        fontSize: 12,
                        decoration: controller.current.sets[i].completed
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: _SetInput(
                        key: ValueKey(
                          'weight-${controller.exerciseIndex}-$i-${controller.current.sets[i].revision}',
                        ),
                        value: controller.current.sets[i].weight
                            .toStringAsFixed(1),
                        label: 'Peso serie ${i + 1}',
                        onChanged: (value) =>
                            controller.editWeightInput(i, value),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: _SetInput(
                        key: ValueKey('reps-${controller.exerciseIndex}-$i'),
                        value: '${controller.current.sets[i].reps}',
                        label: 'Repeticiones serie ${i + 1}',
                        onChanged: (value) =>
                            controller.editRepsInput(i, value),
                      ),
                    ),
                  ),
                  Tooltip(
                    message: controller.current.sets[i].completed
                        ? 'Desmarcar serie ${i + 1}'
                        : 'Completar serie ${i + 1}',
                    child: InkWell(
                      onTap: () => onComplete(i),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: controller.current.sets[i].completed
                              ? p.success
                              : p.elevated,
                          border: Border.all(
                            color: controller.current.sets[i].completed
                                ? p.success
                                : p.border,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: HugeIcon(
                            icon: HugeIcons.strokeRoundedCheck,
                            color: controller.current.sets[i].completed
                                ? Colors.white
                                : p.muted,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: controller.addSet,
              style: OutlinedButton.styleFrom(
                foregroundColor: p.secondary,
                side: BorderSide(color: p.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('+ Añadir Serie'),
            ),
          ),
        ],
      ),
    );
  }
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
  });
  final String value, label;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    return SizedBox(
      height: 40,
      child: TextFormField(
        initialValue: value,
        onChanged: onChanged,
        textAlign: TextAlign.center,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
        ],
        style: TextStyle(
          fontFamily: 'Space Mono',
          color: p.text,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
        decoration: InputDecoration(
          labelText: null,
          hintText: label,
          hintStyle: const TextStyle(fontSize: 10),
          contentPadding: const EdgeInsets.symmetric(horizontal: 3),
          filled: true,
          fillColor: p.input,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: p.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: p.border),
          ),
        ),
      ),
    );
  }
}

class _RestOverlay extends StatefulWidget {
  const _RestOverlay({required this.controller, required this.onClose});
  final WorkoutSessionController controller;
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
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .2),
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
                      : 'Siguiente: Serie ${completed + 1} · ${next.weight.toStringAsFixed(1)} kg × ${next.reps}',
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
                          color: p.muted,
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
                      child: _SmallButton(
                        label: 'Minimizar',
                        onTap: () {
                          closed = true;
                          widget.onClose();
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: _SmallButton(
                        label: 'Omitir descanso',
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
    required this.onSave,
    required this.onDiscard,
  });
  final WorkoutSummary summary;
  final bool femaleAvatar;
  final ValueChanged<WorkoutSummary> onSave;
  final VoidCallback onDiscard;
  @override
  State<_WorkoutSummaryScreen> createState() => _WorkoutSummaryScreenState();
}

class _WorkoutSummaryScreenState extends State<_WorkoutSummaryScreen> {
  bool expanded = false;
  String get volume {
    final value = widget.summary.volume;
    final number = value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1);
    final pieces = number.split('.');
    return pieces.first.replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (_) => ',',
        ) +
        (pieces.length > 1 ? '.${pieces[1]}' : '');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final summary = widget.summary;
    final done = summary.exercises.where((e) => e.completedSets > 0).toList();
    return Scaffold(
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
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          _IconButton(
                            label: 'Descartar entrenamiento',
                            icon: HugeIcons.strokeRoundedDelete01,
                            foreground: const Color(0xffdc2626),
                            background: const Color(0x1fdc2626),
                            onTap: () async {
                              final discard = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => Dialog(
                                  backgroundColor: p.card,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                                  child: ConstrainedBox(
                                    key: const ValueKey('workout-discard-dialog'),
                                    constraints: const BoxConstraints(maxWidth: 340),
                                    child: Padding(
                                      padding: const EdgeInsets.all(24),
                                      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                                        Text('¿Descartar entrenamiento?', style: Theme.of(context).textTheme.titleLarge),
                                        const SizedBox(height: 8),
                                        Text('Se perderá el progreso de esta sesión.', style: TextStyle(color: p.secondary, fontSize: 15)),
                                        const SizedBox(height: 16),
                                        Row(children: [
                                          Expanded(child: _SmallButton(label: 'Cancelar', onTap: () => Navigator.pop(ctx, false))),
                                          const SizedBox(width: 12),
                                          Expanded(child: _SmallButton(label: 'Descartar', color: const Color(0xffdc2626), foreground: Colors.white, onTap: () => Navigator.pop(ctx, true))),
                                        ]),
                                      ]),
                                    ),
                                  ),
                                ),
                              );
                              if (discard == true) widget.onDiscard();
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _Card(
                        child: Column(
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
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
                                child: Text(
                                  'ENTRENAMIENTO COMPLETADO',
                                  style: TextStyle(
                                    color: p.gold,
                                    fontSize: 10,
                                    fontFamily: 'Space Mono',
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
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
                              child: Text(
                                '$volume kg',
                                style: TextStyle(
                                  fontFamily: 'Space Mono',
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: p.text,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _SummaryMetric(
                                  value: '${summary.duration.inMinutes} min',
                                  label: 'DURACIÓN',
                                ),
                                const SizedBox(width: 16),
                                _SummaryMetric(
                                  value: '${summary.completedSets}',
                                  label: 'SERIES',
                                ),
                                const SizedBox(width: 16),
                                _SummaryMetric(
                                  value: '${done.length}',
                                  label: 'EJERCICIOS',
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _Card(
                        child: Row(
                          children: [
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
                              '—',
                              style: TextStyle(
                                color: p.secondary,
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
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: p.gold.withValues(alpha: .09),
                            border: Border.all(color: p.gold),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              HugeIcon(
                                icon: HugeIcons.strokeRoundedAward01,
                                color: p.gold,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'NUEVO RÉCORD (PR)',
                                      style: TextStyle(
                                        color: p.gold,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      summary.personalRecordExerciseName ?? '',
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
                              Text(
                                '${summary.personalRecord!.toStringAsFixed(1)} kg',
                                style: TextStyle(
                                  fontFamily: 'Space Mono',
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
                        child: InkWell(
                          onTap: () => setState(() => expanded = !expanded),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${done.length} ejercicios completados',
                                      style: TextStyle(
                                        color: p.text,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  HugeIcon(
                                    icon: expanded
                                        ? HugeIcons.strokeRoundedArrowUp01
                                        : HugeIcons.strokeRoundedArrowDown01,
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
                                style: TextStyle(
                                  color: p.secondary,
                                  fontSize: 12,
                                ),
                              ),
                              if (expanded) ...[
                                const SizedBox(height: 8),
                                for (final entry in done)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      '${entry.name} · ${entry.completedSets} series',
                                      style: TextStyle(
                                        color: p.secondary,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Row(
                    children: [
                      _SmallButton(
                        label: 'Compartir',
                        onTap: () async {
                          await Clipboard.setData(
                            ClipboardData(
                              text:
                                  'Entrené ${summary.routineName}: $volume kg en ${summary.completedSets} series.',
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
                          label: 'Guardar en Historial',
                          color: p.primary,
                          foreground: Colors.white,
                          onTap: () => widget.onSave(summary),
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
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.value, required this.label});
  final String value, label;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        value,
        style: TextStyle(
          fontFamily: 'Space Mono',
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: context.gains.text,
        ),
      ),
      Text(label, style: TextStyle(fontSize: 10, color: context.gains.muted)),
    ],
  );
}
