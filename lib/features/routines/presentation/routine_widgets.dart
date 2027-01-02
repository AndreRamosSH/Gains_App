import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../core/media/exercise_media_config.dart';
import '../../../design_system/exercise_media_view.dart';
import '../../../design_system/gains_theme.dart';
import '../../profile/data/profile_store.dart';
import '../../profile/domain/user_profile.dart';
import '../domain/routine_models.dart';

/// Color semántico de error/peligro adaptado a tema claro y oscuro.
Color routineDangerColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xfff87171)
    : const Color(0xffdc2626);

/// Lee la unidad de peso configurada sin fallar si no hay [ProviderScope].
WeightUnit resolveRoutineWeightUnit(
  BuildContext context, {
  WeightUnit? overrideUnit,
}) {
  if (overrideUnit != null) return overrideUnit;
  if (context.findAncestorWidgetOfExactType<UncontrolledProviderScope>() ==
      null) {
    return WeightUnit.kg;
  }
  return ProviderScope.containerOf(
    context,
    listen: false,
  ).read(userSettingsProvider).weightUnit;
}

/// Construye un subárbol reactivo a [userSettingsProvider] cuando existe
/// [ProviderScope], o usa [WeightUnit.kg] como respaldo en pruebas aisladas.
Widget buildWithRoutineWeightUnit(
  BuildContext context, {
  WeightUnit? overrideUnit,
  required Widget Function(BuildContext context, WeightUnit unit) builder,
}) {
  if (overrideUnit != null) return builder(context, overrideUnit);
  final hasScope =
      context.findAncestorWidgetOfExactType<UncontrolledProviderScope>() !=
      null;
  if (!hasScope) return builder(context, WeightUnit.kg);
  return Consumer(
    builder: (context, ref, _) {
      final unit = ref.watch(userSettingsProvider.select((s) => s.weightUnit));
      return builder(context, unit);
    },
  );
}

class GainsIconButton extends StatelessWidget {
  const GainsIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.size = 40,
  });
  final List<List<dynamic>> icon;
  final String label;
  final VoidCallback? onTap;
  final double size;
  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    return Tooltip(
      message: label,
      child: Material(
        color: p.elevated,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: p.border),
              borderRadius: BorderRadius.circular(12),
            ),
            child: HugeIcon(icon: icon, size: 20, color: p.text),
          ),
        ),
      ),
    );
  }
}

class RoutineCard extends StatelessWidget {
  const RoutineCard({
    super.key,
    required this.routine,
    required this.onTap,
    required this.onStart,
  });
  final Routine routine;
  final VoidCallback onTap, onStart;
  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final badges = routine.focus.isEmpty
        ? const ['GENERAL']
        : routine.focus.take(2).map((f) => f.toUpperCase()).toList();
    return Material(
      color: p.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: p.card,
            border: Border.all(color: p.border),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .08),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final badge in badges) FocusBadge(badge),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      routine.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${routine.totalSets} ${routine.totalSets == 1 ? 'serie' : 'series'} · ${routine.exercises.length} ${routine.exercises.length == 1 ? 'ejercicio' : 'ejercicios'}',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? p.secondary : p.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Tooltip(
                message: 'Iniciar entrenamiento',
                child: Material(
                  color: p.primary,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: onStart,
                    borderRadius: BorderRadius.circular(12),
                    child: const SizedBox(
                      width: 44,
                      height: 44,
                      child: Center(
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedPlay,
                          size: 24,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FocusBadge extends StatelessWidget {
  const FocusBadge(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: p.elevated,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          height: 14 / 12,
          color: p.secondary,
          letterSpacing: .5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class RoutineExerciseTile extends StatelessWidget {
  const RoutineExerciseTile({
    super.key,
    required this.item,
    this.onTap,
    this.onDelete,
    this.weightUnit,
    this.showDragHandle = false,
  });
  final RoutineExercise item;
  final VoidCallback? onTap, onDelete;
  final WeightUnit? weightUnit;
  final bool showDragHandle;
  @override
  Widget build(BuildContext context) => buildWithRoutineWeightUnit(
    context,
    overrideUnit: weightUnit,
    builder: (context, unit) {
      final p = context.gains;
      final weightText = formatWeight(
        item.weight,
        unit,
        decimals: 1,
        trimTrailingZero: false,
      );
      return Material(
        color: p.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: p.card,
              border: Border.all(color: p.border),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .08),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                ExerciseMediaView(
                  exerciseId: item.exercise.id,
                  kind: ExerciseMediaKind.thumbnail,
                  equipment: item.loadType,
                  width: 54,
                  height: 54,
                  borderRadius: 10,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.exercise.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${item.sets} ${item.sets == 1 ? 'serie' : 'series'} × ${item.reps} reps · $weightText',
                        style: TextStyle(fontSize: 14, color: p.secondary),
                      ),
                    ],
                  ),
                ),
                if (onDelete != null)
                  IconButton(
                    tooltip: 'Quitar ejercicio',
                    onPressed: onDelete,
                    icon: HugeIcon(
                      icon: HugeIcons.strokeRoundedDelete02,
                      size: 20,
                      color: p.secondary,
                    ),
                  )
                else if (showDragHandle)
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedDragDropVertical,
                    size: 20,
                    color: p.secondary,
                  )
                else
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedArrowRight01,
                    size: 20,
                    color: p.secondary,
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
