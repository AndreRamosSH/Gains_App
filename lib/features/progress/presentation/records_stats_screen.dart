import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../design_system/gains_theme.dart';
import '../../history/data/history_store.dart';
import '../../profile/data/profile_store.dart';
import '../../profile/domain/user_profile.dart';
import 'progress_charts.dart';
import 'progress_helpers.dart';

/// Pantalla de detalle de Récords Personales (Figma `318:1607`).
class RecordsStatsScreen extends ConsumerStatefulWidget {
  const RecordsStatsScreen({super.key});

  @override
  ConsumerState<RecordsStatsScreen> createState() => _RecordsStatsScreenState();
}

class _RecordsStatsScreenState extends ConsumerState<RecordsStatsScreen> {
  String _selectedMuscle = 'Todos';

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final records = ref.watch(personalRecordsProvider);
    final unit = ref.watch(userSettingsProvider.select((s) => s.weightUnit));
    final now = DateTime.now();

    final availableMuscles = <String>{
      'Todos',
      'Espalda',
      'Pecho',
      'Piernas',
      'Hombros',
      for (final r in records) muscleGroupForExercise(r.exerciseId, r.exerciseName),
    }.toList(growable: false);

    final filtered = _selectedMuscle == 'Todos'
        ? records
        : records
            .where(
              (r) =>
                  muscleGroupForExercise(r.exerciseId, r.exerciseName) ==
                  _selectedMuscle,
            )
            .toList(growable: false);

    final recordsThisMonth = records
        .where(
          (r) => r.achievedAt.year == now.year && r.achievedAt.month == now.month,
        )
        .length;
    final latest = records.isEmpty ? null : records.first;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 393),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
              children: [
                const ProgressAppBar(title: 'Récords (PR)'),
                const SizedBox(height: 16),
                ProgressCard(
                  borderColor: p.gold,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  gradient: LinearGradient(
                    colors: [
                      p.card,
                      p.gold.withValues(alpha: .15),
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  child: Row(
                    children: [
                      Container(
                        key: const Key('records_trophy_badge'),
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: p.gold,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedChampion,
                          size: 22,
                          color: isDark ? const Color(0xff0f172a) : Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              records.isEmpty
                                  ? 'Sin récords aún'
                                  : '$recordsThisMonth ${recordsThisMonth == 1 ? 'récord' : 'récords'} este mes',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                height: 22 / 16,
                                fontWeight: FontWeight.w500,
                                color: p.text,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              latest == null
                                  ? 'Supera tus pesos previos al entrenar.'
                                  : _latestSummary(latest, unit),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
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
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var i = 0; i < availableMuscles.length; i++) ...[
                        _FilterChipPill(
                          label: availableMuscles[i],
                          selected: _selectedMuscle == availableMuscles[i],
                          onTap: () => setState(
                            () => _selectedMuscle = availableMuscles[i],
                          ),
                        ),
                        if (i < availableMuscles.length - 1)
                          const SizedBox(width: 6),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (filtered.isEmpty)
                  ProgressCard(
                    child: Column(
                      children: [
                        HugeIcon(
                          icon: HugeIcons.strokeRoundedAward01,
                          size: 32,
                          color: progressMutedColor(context),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _selectedMuscle == 'Todos'
                              ? 'Aún no registras récords personales'
                              : 'Sin récords en $_selectedMuscle',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tus mejores marcas aparecerán aquí automáticamente.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            height: 18 / 14,
                            color: p.secondary,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  for (var i = 0; i < filtered.length; i++) ...[
                    _RecordCard(record: filtered[i], unit: unit),
                    if (i < filtered.length - 1) const SizedBox(height: 12),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _latestSummary(PersonalRecordEntry latest, WeightUnit unit) {
    final weight = formatWeight(
      latest.weightKg,
      unit,
      decimals: 1,
      trimTrailingZero: false,
    );
    final diff = latest.improvementKg;
    if (diff == null || diff <= 0) {
      return 'Último: ${latest.exerciseName} · $weight';
    }
    final bonus = formatWeight(diff, unit, decimals: 1);
    return 'Último: ${latest.exerciseName} · $weight (+$bonus)';
  }
}

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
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
      color: selected ? p.primary : p.elevated,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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

class _RecordCard extends StatelessWidget {
  const _RecordCard({
    required this.record,
    required this.unit,
  });

  final PersonalRecordEntry record;
  final WeightUnit unit;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final muscle = muscleGroupForExercise(record.exerciseId, record.exerciseName);
    final oneRmKg = estimateOneRepMaxKg(record.weightKg);
    return ProgressCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.exerciseName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    height: 22 / 16,
                    fontWeight: FontWeight.w500,
                    color: p.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${muscle.toUpperCase()} · ${formatShortDayMonth(record.achievedAt)}',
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
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatWeight(
                  record.weightKg,
                  unit,
                  decimals: 1,
                  trimTrailingZero: false,
                ),
                style: TextStyle(
                  fontFamily: 'Space Mono',
                  fontSize: 22,
                  height: 28 / 22,
                  fontWeight: FontWeight.bold,
                  color: p.gold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '1RM est. ${formatWeight(oneRmKg, unit, decimals: 0)}',
                style: TextStyle(
                  fontFamily: 'Space Mono',
                  fontSize: 12,
                  height: 14 / 12,
                  fontWeight: FontWeight.bold,
                  color: progressMutedColor(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
