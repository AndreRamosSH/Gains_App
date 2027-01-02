import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../design_system/gains_dialogs.dart';
import '../../../design_system/gains_theme.dart';
import '../../profile/data/profile_store.dart';
import '../../profile/domain/user_profile.dart';
import '../../workout/domain/workout_session.dart';
import 'history_formatters.dart';

const _dangerLight = Color(0xffdc2626);
const _dangerDark = Color(0xfff87171);

/// Muestra el modal inferior con el detalle completo de una sesión guardada.
///
/// Sigue `Modal / HistoryDetail (278:804)` con soporte claro/oscuro, unidades
/// dinámicas `kg`/`lb` desde [userSettingsProvider] y confirmación `danger`
/// antes de eliminar el registro.
Future<void> showHistoryDetailModal(
  BuildContext context, {
  required WorkoutSummary summary,
  WeightUnit? unit,
  FutureOr<void> Function()? onDelete,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  barrierColor: Colors.black.withValues(alpha: .48),
  builder: (_) =>
      _HistoryDetailSheet(summary: summary, unit: unit, onDelete: onDelete),
);

class _HistoryDetailSheet extends ConsumerWidget {
  const _HistoryDetailSheet({required this.summary, this.unit, this.onDelete});

  final WorkoutSummary summary;
  final WeightUnit? unit;
  final FutureOr<void> Function()? onDelete;

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showGainsConfirmDialog(
      context,
      title: 'Eliminar registro',
      message:
          'Se eliminará "${summary.routineName}" de tu historial. Esta acción no se puede deshacer.',
      confirmLabel: 'Eliminar',
      cancelLabel: 'Cancelar',
      variant: GainsConfirmVariant.danger,
    );
    if (!confirmed || !context.mounted) return;
    await onDelete?.call();
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.gains;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final WeightUnit resolvedUnit =
        unit ?? ref.watch(userSettingsProvider.select((s) => s.weightUnit));
    final danger = isDark ? _dangerDark : _dangerLight;
    final handleColor = isDark ? p.muted : const Color(0xffcbd5e1);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;
    final subtitle = summary.completedAt != null
        ? formatHistoryDateTime(summary.completedAt!)
        : 'Sesión registrada';
    final hasNotes = summary.notes != null && summary.notes!.trim().isNotEmpty;
    final completedExercises = summary.exercises
        .where((exercise) => exercise.completedSets > 0)
        .toList(growable: false);
    final visibleExercises = completedExercises.isNotEmpty
        ? completedExercises
        : summary.exercises;

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 420, maxHeight: maxHeight),
        child: Container(
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: p.border),
            boxShadow: const [
              BoxShadow(
                color: Color(0x330f172a),
                blurRadius: 32,
                spreadRadius: -8,
                offset: Offset(0, 16),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + bottomInset),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Drag handle
                Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 18),
                  child: Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: handleColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
                // Header
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            summary.routineName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'DM Sans',
                              fontSize: 20,
                              height: 26 / 20,
                              fontWeight: FontWeight.w600,
                              color: p.text,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'DM Sans',
                              fontSize: 14,
                              height: 18 / 14,
                              color: p.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Semantics(
                      button: true,
                      label: 'Cerrar',
                      child: Tooltip(
                        message: 'Cerrar',
                        child: Material(
                          color: p.elevated,
                          borderRadius: BorderRadius.circular(10),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: p.border),
                              ),
                              child: Center(
                                child: HugeIcon(
                                  icon: HugeIcons.strokeRoundedCancel01,
                                  size: 18,
                                  color: p.text,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                // Summary strip
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: p.elevated,
                    border: Border.all(color: p.border),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _SummaryMetric(
                          value: formatSessionDuration(summary.duration),
                          label: 'TIEMPO',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SummaryMetric(
                          value: formatVolume(summary.volume, resolvedUnit),
                          label: 'VOLUMEN',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SummaryMetric(
                          value: '${summary.completedSets}',
                          label: 'SERIES',
                        ),
                      ),
                    ],
                  ),
                ),
                // Scrollable breakdown
                if (visibleExercises.isNotEmpty || hasNotes) ...[
                  const SizedBox(height: 18),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < visibleExercises.length; i++) ...[
                            if (i > 0) const SizedBox(height: 12),
                            _ExerciseBlock(
                              exercise: visibleExercises[i],
                              unit: resolvedUnit,
                              personalRecord:
                                  summary.personalRecord != null &&
                                      summary.personalRecordExerciseName ==
                                          visibleExercises[i].name
                                  ? summary.personalRecord
                                  : null,
                            ),
                          ],
                          if (hasNotes) ...[
                            if (visibleExercises.isNotEmpty)
                              const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: p.background,
                                border: Border.all(color: p.border),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'NOTAS',
                                    style: TextStyle(
                                      fontFamily: 'DM Sans',
                                      fontSize: 12,
                                      height: 14 / 12,
                                      letterSpacing: .6,
                                      fontWeight: FontWeight.w600,
                                      color: p.secondary,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    summary.notes!.trim(),
                                    style: TextStyle(
                                      fontFamily: 'DM Sans',
                                      fontSize: 14,
                                      height: 20 / 14,
                                      color: p.text,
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
                ],
                if (onDelete != null) ...[
                  const SizedBox(height: 18),
                  Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _confirmDelete(context),
                      child: Container(
                        height: 44,
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            HugeIcon(
                              icon: HugeIcons.strokeRoundedDelete02,
                              size: 18,
                              color: danger,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Eliminar registro',
                              style: TextStyle(
                                fontFamily: 'DM Sans',
                                fontSize: 16,
                                height: 22 / 16,
                                fontWeight: FontWeight.w600,
                                color: danger,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            maxLines: 1,
            style: TextStyle(
              fontFamily: 'Space Mono',
              fontSize: 16,
              height: 22 / 16,
              fontWeight: FontWeight.bold,
              color: p.text,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: 12,
            height: 14 / 12,
            letterSpacing: .6,
            fontWeight: FontWeight.w600,
            color: p.secondary,
          ),
        ),
      ],
    );
  }
}

class _ExerciseBlock extends StatelessWidget {
  const _ExerciseBlock({
    required this.exercise,
    required this.unit,
    this.personalRecord,
  });

  final WorkoutSummaryExercise exercise;
  final WeightUnit unit;
  final double? personalRecord;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final hasPr = personalRecord != null;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.background,
        border: Border.all(color: p.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  exercise.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: 16,
                    height: 22 / 16,
                    fontWeight: FontWeight.w500,
                    color: p.text,
                  ),
                ),
              ),
              if (hasPr) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: p.gold.withValues(alpha: .15),
                    border: Border.all(color: p.gold),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'PR ${formatWeight(personalRecord!, unit)}',
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: 'Space Mono',
                      fontSize: 12,
                      height: 14 / 12,
                      fontWeight: FontWeight.bold,
                      color: p.gold,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          _BreakdownRow(
            label: 'Series completadas',
            value: '${exercise.completedSets}',
          ),
          const SizedBox(height: 6),
          _BreakdownRow(
            label: 'Volumen',
            value: formatVolume(exercise.volume, unit),
          ),
          if (hasPr) ...[
            const SizedBox(height: 6),
            _BreakdownRow(
              label: 'Mejor marca',
              value: '${formatWeight(personalRecord!, unit)} ★',
              highlight: true,
            ),
          ],
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: 14,
              height: 18 / 14,
              color: p.secondary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          maxLines: 1,
          style: TextStyle(
            fontFamily: 'Space Mono',
            fontSize: 16,
            height: 22 / 16,
            fontWeight: FontWeight.bold,
            color: highlight ? p.gold : p.text,
          ),
        ),
      ],
    );
  }
}
