import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../design_system/gains_dialogs.dart';
import '../../../design_system/gains_theme.dart';
import '../../profile/data/profile_store.dart';
import '../../profile/domain/user_profile.dart';
import '../../workout/domain/workout_session.dart';
import '../data/history_store.dart';
import 'history_detail_modal.dart';
import 'history_formatters.dart';

/// Pantalla principal de historial de entrenamientos.
///
/// Sigue `Screen / History (28:171)` y `Screen / History · Empty (325:1635)`.
/// Lee el estado desde [visibleWorkoutHistoryProvider] y las unidades desde
/// [userSettingsProvider], con soporte para tema claro y oscuro.
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({
    super.key,
    this.sessions,
    this.weightUnit,
    this.onStartTraining,
    this.emptyActionLabel,
    this.onDeleteSession,
  });

  /// Lista opcional para previsualizaciones o pruebas; por defecto usa
  /// [visibleWorkoutHistoryProvider].
  final List<WorkoutSummary>? sessions;

  /// Unidad de carga opcional; por defecto usa [userSettingsProvider].
  final WeightUnit? weightUnit;

  /// Callback opcional para el botón del estado vacío (crear rutina o ir a entrenar).
  final VoidCallback? onStartTraining;

  /// Etiqueta del CTA opcional del estado vacío.
  final String? emptyActionLabel;

  /// Callback opcional al confirmar la eliminación de una sesión.
  final ValueChanged<WorkoutSummary>? onDeleteSession;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.gains;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final List<WorkoutSummary> items =
        sessions ?? ref.watch(visibleWorkoutHistoryProvider);
    final WeightUnit unit =
        weightUnit ??
        ref.watch(userSettingsProvider.select((s) => s.weightUnit));
    final topPadding = math.max(
      24.0,
      48 - MediaQuery.viewPaddingOf(context).top,
    );
    final subtitle = formatHistoryHeaderSubtitle(items);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(20, topPadding, 20, 20),
          child: Row(
            children: [
              SvgPicture.asset(
                'assets/figma/logo_home.svg',
                width: 40,
                height: 40,
                colorFilter: isDark
                    ? const ColorFilter.matrix([
                        -1,
                        0,
                        0,
                        0,
                        255,
                        0,
                        -1,
                        0,
                        0,
                        255,
                        0,
                        0,
                        -1,
                        0,
                        255,
                        0,
                        0,
                        0,
                        1,
                        0,
                      ])
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Historial',
                      style: Theme.of(context).textTheme.headlineMedium,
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
            ],
          ),
        ),
        if (items.isEmpty)
          Expanded(
            child: GainsEmptyState(
              icon: HugeIcons.strokeRoundedInbox,
              title: 'Sin sesiones registradas',
              subtitle:
                  'Completa tu primer entreno para ver aquí tus sesiones y récords.',
              actionLabel: onStartTraining != null
                  ? (emptyActionLabel ?? 'Ir a entrenar')
                  : null,
              onAction: onStartTraining,
            ),
          )
        else
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final summary = items[index];
                return _WorkoutHistoryCard(
                  summary: summary,
                  unit: unit,
                  onTap: () => showHistoryDetailModal(
                    context,
                    summary: summary,
                    unit: weightUnit,
                    onDelete: () {
                      if (onDeleteSession != null) {
                        onDeleteSession!(summary);
                      } else {
                        ref
                            .read(workoutHistoryProvider.notifier)
                            .removeSession(summary);
                      }
                    },
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _WorkoutHistoryCard extends StatelessWidget {
  const _WorkoutHistoryCard({
    required this.summary,
    required this.unit,
    required this.onTap,
  });

  final WorkoutSummary summary;
  final WeightUnit unit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateText = summary.completedAt != null
        ? formatHistoryDate(summary.completedAt!)
        : 'Sesión reciente';
    final badge = inferSessionBadge(summary);
    final hasPr = summary.personalRecord != null;

    return Container(
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0f0f172a),
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: p.border),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row: date + optional PR + muscle category badge
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        dateText,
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
                    if (hasPr) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: p.gold.withValues(alpha: .15),
                          border: Border.all(color: p.gold),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'PR',
                          style: TextStyle(
                            fontFamily: 'Space Mono',
                            fontSize: 11,
                            height: 13 / 11,
                            fontWeight: FontWeight.bold,
                            color: p.gold,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: p.elevated,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        badge,
                        style: TextStyle(
                          fontFamily: 'DM Sans',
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
                const SizedBox(height: 12),
                // Title row
                Text(
                  summary.routineName,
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
                const SizedBox(height: 12),
                // Stats row
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _CardStat(
                      icon: HugeIcons.strokeRoundedHourglass,
                      value: formatSessionDuration(summary.duration),
                    ),
                    _CardStat(
                      icon: HugeIcons.strokeRoundedKettlebell,
                      value: formatVolume(summary.volume, unit),
                    ),
                    _CardStat(
                      icon: HugeIcons.strokeRoundedCheckmarkCircle02,
                      value: formatSessionSets(summary.completedSets),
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

class _CardStat extends StatelessWidget {
  const _CardStat({required this.icon, required this.value});

  final List<List<dynamic>> icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        HugeIcon(icon: icon, size: 14, color: p.secondary),
        const SizedBox(width: 4),
        Text(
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
      ],
    );
  }
}
