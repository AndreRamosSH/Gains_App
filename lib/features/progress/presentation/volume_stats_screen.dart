import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design_system/gains_theme.dart';
import '../../history/data/history_store.dart';
import '../../profile/data/profile_store.dart';
import '../../profile/domain/user_profile.dart';
import 'progress_charts.dart';
import 'progress_helpers.dart';

/// Pantalla de detalle de Volumen (Figma `318:1485`).
class VolumeStatsScreen extends ConsumerStatefulWidget {
  const VolumeStatsScreen({super.key});

  @override
  ConsumerState<VolumeStatsScreen> createState() => _VolumeStatsScreenState();
}

class _VolumeStatsScreenState extends ConsumerState<VolumeStatsScreen> {
  VolumeRange _range = VolumeRange.month;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final history = ref.watch(visibleWorkoutHistoryProvider);
    final unit = ref.watch(userSettingsProvider.select((s) => s.weightUnit));
    final rangeData = buildVolumeRangeData(history, _range);
    final muscleBalance = computeMuscleBalance(history);
    final maxBarVal = rangeData.bars.fold<double>(
      0,
      (m, b) => math.max(m, b.value),
    );
    final maxSets = muscleBalance.isEmpty
        ? 1
        : muscleBalance.first.sets;

    final delta = rangeData.deltaPercent;
    final deltaPositive = delta >= 0;
    final deltaColor = delta == 0
        ? progressMutedColor(context)
        : (deltaPositive ? p.success : p.secondary);
    final deltaPrefix = delta > 0 ? '+' : '';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 393),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
              children: [
                const ProgressAppBar(title: 'Volumen'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    for (var i = 0; i < VolumeRange.values.length; i++) ...[
                      Expanded(
                        child: _RangePill(
                          label: VolumeRange.values[i].label,
                          selected: _range == VolumeRange.values[i],
                          onTap: () => setState(
                            () => _range = VolumeRange.values[i],
                          ),
                        ),
                      ),
                      if (i < VolumeRange.values.length - 1)
                        const SizedBox(width: 8),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                ProgressCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  rangeData.heading,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    height: 14 / 12,
                                    letterSpacing: .6,
                                    fontWeight: FontWeight.w600,
                                    color: p.secondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  formatVolume(rangeData.totalKg, unit),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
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
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: p.elevated,
                              border: Border.all(color: deltaColor),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$deltaPrefix${delta.toStringAsFixed(1)}%',
                              style: TextStyle(
                                fontFamily: 'Space Mono',
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: deltaColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final bar in rangeData.bars)
                            Expanded(
                              child: _DetailVolumeBar(
                                bar: bar,
                                maxValue: maxBarVal,
                                unit: unit,
                                wide: rangeData.bars.length <= 4,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ProgressCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Balance muscular (series/semana)',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 14),
                      if (muscleBalance.isEmpty)
                        Text(
                          'Completa un entrenamiento para ver la distribución por grupo muscular.',
                          style: TextStyle(
                            fontSize: 14,
                            height: 18 / 14,
                            color: p.secondary,
                          ),
                        )
                      else
                        for (var i = 0; i < muscleBalance.length; i++) ...[
                          _MuscleBalanceRow(
                            datum: muscleBalance[i],
                            maxSets: maxSets,
                          ),
                          if (i < muscleBalance.length - 1)
                            const SizedBox(height: 12),
                        ],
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

class _RangePill extends StatelessWidget {
  const _RangePill({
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
    return Material(
      color: selected ? p.primary : p.card,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: selected ? null : Border.all(color: p.border),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              height: 14 / 12,
              letterSpacing: .6,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : p.secondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailVolumeBar extends StatelessWidget {
  const _DetailVolumeBar({
    required this.bar,
    required this.maxValue,
    required this.unit,
    required this.wide,
  });

  final VolumeBarDatum bar;
  final double maxValue;
  final WeightUnit unit;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final ratio = maxValue <= 0 ? 0.0 : (bar.value / maxValue).clamp(0.0, 1.0);
    final height = ratio <= 0 ? 12.0 : math.max(22.0, 104.0 * ratio);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              formatCompactNumberOnly(bar.value, unit),
              style: TextStyle(
                fontFamily: 'Space Mono',
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: bar.isHighlighted
                    ? p.primary
                    : progressMutedColor(context),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: wide ? 48 : 28,
            height: height,
            decoration: BoxDecoration(
              color: bar.isHighlighted ? p.primary : p.elevated,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            bar.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              height: 14 / 12,
              letterSpacing: .4,
              fontWeight: FontWeight.w600,
              color: p.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MuscleBalanceRow extends StatelessWidget {
  const _MuscleBalanceRow({
    required this.datum,
    required this.maxSets,
  });

  final MuscleBalanceDatum datum;
  final int maxSets;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final fraction = maxSets <= 0 ? 0.0 : datum.sets / maxSets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                datum.muscle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  height: 18 / 14,
                  color: p.text,
                ),
              ),
            ),
            Text(
              '${datum.sets} ${datum.sets == 1 ? 'serie' : 'series'}',
              style: TextStyle(
                fontFamily: 'Space Mono',
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: p.secondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ProgressGoalBar(fraction: fraction, height: 8),
      ],
    );
  }
}
