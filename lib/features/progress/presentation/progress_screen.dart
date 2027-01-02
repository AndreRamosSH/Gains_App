import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../design_system/gains_theme.dart';
import '../../history/data/history_store.dart';
import '../../profile/data/profile_store.dart';
import '../../profile/domain/user_profile.dart';
import 'attendance_stats_screen.dart';
import 'body_weight_stats_screen.dart';
import 'progress_charts.dart';
import 'progress_helpers.dart';
import 'records_stats_screen.dart';
import 'volume_stats_screen.dart';

/// Tab principal de Progreso (Figma `55:441` y estado vacío `325:1553`).
class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  int _volumeMode = 0; // 0 = Semana, 1 = Mes
  int? _selectedBarIndex;
  late DateTime _visibleMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month);
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  void _pickMonth(DateTime now) {
    final p = context.gains;
    final months = [
      for (var i = 0; i < 6; i++) DateTime(now.year, now.month - i),
    ];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 393),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: BoxDecoration(
              color: p.card,
              border: Border.all(color: p.border),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: p.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Seleccionar mes',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                for (final month in months)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    title: Text(
                      formatMonthYear(month),
                      style: TextStyle(
                        fontWeight:
                            month.year == _visibleMonth.year &&
                                month.month == _visibleMonth.month
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: p.text,
                      ),
                    ),
                    trailing:
                        month.year == _visibleMonth.year &&
                            month.month == _visibleMonth.month
                        ? HugeIcon(
                            icon: HugeIcons.strokeRoundedCheckmarkCircle02,
                            size: 20,
                            color: p.primary,
                          )
                        : null,
                    onTap: () {
                      setState(() => _visibleMonth = month);
                      Navigator.pop(ctx);
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(visibleWorkoutHistoryProvider);
    final weightLog = ref.watch(visibleBodyWeightLogProvider);
    final records = ref.watch(personalRecordsProvider);
    final stats = ref.watch(workoutStatsProvider);
    final profile = ref.watch(profileProvider) ?? UserProfile.empty;
    final settings = ref.watch(userSettingsProvider);
    final unit = settings.weightUnit;
    final isEmpty = settings.previewEmptyData || (history.isEmpty && weightLog.isEmpty);
    final top = math.max(24.0, 48 - MediaQuery.viewPaddingOf(context).top);
    final now = DateTime.now();

    if (isEmpty) {
      return _ProgressEmptyView(
        top: top,
        monthLabel: formatMonthYear(_visibleMonth),
        profile: profile,
        unit: unit,
        onOpenAttendance: () => _open(context, const AttendanceStatsScreen()),
        onOpenVolume: () => _open(context, const VolumeStatsScreen()),
        onOpenBodyWeight: () => _open(context, const BodyWeightStatsScreen()),
        onOpenRecords: () => _open(context, const RecordsStatsScreen()),
      );
    }

    final trainedDays = trainedDayNumbersInMonth(history, _visibleMonth);
    final firstWeekdayOffset =
        DateTime(_visibleMonth.year, _visibleMonth.month, 1).weekday - 1;
    final daysInMonth = DateTime(
      _visibleMonth.year,
      _visibleMonth.month + 1,
      0,
    ).day;
    final volumeRange = _volumeMode == 0
        ? VolumeRange.week
        : VolumeRange.month;
    final volumeData = buildVolumeRangeData(history, volumeRange, now: now);
    final defaultBarIndex = volumeData.bars.indexWhere((b) => b.isHighlighted);
    final activeBarIndex =
        (_selectedBarIndex != null &&
            _selectedBarIndex! >= 0 &&
            _selectedBarIndex! < volumeData.bars.length)
        ? _selectedBarIndex!
        : (defaultBarIndex >= 0 ? defaultBarIndex : 0);

    final weightSummary = computeBodyWeightSummary(weightLog, profile: profile);
    final weightPoints = _buildWeightTrendPoints(weightLog, profile);

    final streakLabel = stats.currentStreakWeeks > 0
        ? '${stats.currentStreakWeeks} ${stats.currentStreakWeeks == 1 ? 'SEM' : 'SEMS'}'
        : '${stats.weeklyAttendance} ${stats.weeklyAttendance == 1 ? 'DÍA' : 'DÍAS'}';

    return ListView(
      padding: EdgeInsets.fromLTRB(20, top, 20, 20),
      children: [
        const _ProgressHeader(),
        const SizedBox(height: 20),
        // 1. Attendance Heatmap Card
        ProgressCard(
          key: const Key('progress_attendance_card'),
          onTap: () => _open(context, const AttendanceStatsScreen()),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => _pickMonth(now),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 2,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  formatMonthYear(_visibleMonth),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                              const SizedBox(width: 4),
                              HugeIcon(
                                icon: HugeIcons.strokeRoundedArrowDown01,
                                size: 16,
                                color: context.gains.text,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    key: const Key('progress_streak_badge'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: context.gains.gold.withValues(alpha: .15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        HugeIcon(
                          icon: HugeIcons.strokeRoundedFire02,
                          size: 16,
                          color: context.gains.gold,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          streakLabel,
                          style: TextStyle(
                            fontFamily: 'Space Mono',
                            fontSize: 12,
                            height: 14 / 12,
                            fontWeight: FontWeight.bold,
                            color: context.gains.gold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  HugeIcon(
                    key: const Key('progress_attendance_chevron'),
                    icon: HugeIcons.strokeRoundedArrowRight01,
                    size: 16,
                    color: context.gains.secondary,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _MonthlyHeatmapGrid(
                daysInMonth: daysInMonth,
                firstWeekdayOffset: firstWeekdayOffset,
                trainedDays: trainedDays,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // 2. Volume Weekly/Monthly Card
        ProgressCard(
          key: const Key('progress_volume_card'),
          onTap: () => _open(context, const VolumeStatsScreen()),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Volumen de Entrenamiento',
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 16,
                          height: 22 / 16,
                          letterSpacing: -0.2,
                          fontWeight: FontWeight.w500,
                          color: context.gains.secondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  SegmentedPeriodToggle(
                    labels: const ['Semana', 'Mes'],
                    selectedIndex: _volumeMode,
                    onChanged: (index) => setState(() {
                      _volumeMode = index;
                      _selectedBarIndex = null;
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      formatVolume(volumeData.totalKg, unit),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Space Mono',
                        fontSize: 22,
                        height: 28 / 22,
                        fontWeight: FontWeight.bold,
                        color: context.gains.text,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  HugeIcon(
                    key: const Key('progress_volume_chevron'),
                    icon: HugeIcons.strokeRoundedArrowRight01,
                    size: 16,
                    color: context.gains.secondary,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TrackVolumeBarsChart(
                bars: volumeData.bars,
                selectedIndex: activeBarIndex,
                onSelect: (index) => setState(() => _selectedBarIndex = index),
                unit: unit,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // 3. Body Weight Trend Card
        ProgressCard(
          key: const Key('progress_bodyweight_card'),
          onTap: () => _open(context, const BodyWeightStatsScreen()),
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
                          'Peso Promedio',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            height: 22 / 16,
                            fontWeight: FontWeight.w500,
                            color: context.gains.secondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          formatWeight(
                            weightSummary.currentKg,
                            unit,
                            decimals: 1,
                            trimTrailingZero: false,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Space Mono',
                            fontSize: 22,
                            height: 28 / 22,
                            fontWeight: FontWeight.bold,
                            color: context.gains.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _TrendBadge(
                    deltaKg: weightSummary.monthlyDeltaKg,
                    referenceKg: weightSummary.startKg,
                    targetKg: weightSummary.targetKg,
                    unit: unit,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              WeightTrendLineChart(
                points: weightPoints,
                unit: unit,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // 4. Compact Entry Card to Récords (PR) detail screen
        _RecordsEntryCard(
          recordsCount: records.length,
          latestRecord: records.isEmpty ? null : records.first,
          unit: unit,
          onTap: () => _open(context, const RecordsStatsScreen()),
        ),
      ],
    );
  }

  List<WeightChartPoint> _buildWeightTrendPoints(
    List<BodyWeightEntry> log,
    UserProfile profile,
  ) {
    if (log.isEmpty) {
      return [
        WeightChartPoint(label: 'Actual', weightKg: profile.weightKg),
      ];
    }
    final asc = [...log]..sort((a, b) => a.date.compareTo(b.date));
    final recent = asc.length > 4 ? asc.sublist(asc.length - 4) : asc;
    return [
      for (final entry in recent)
        WeightChartPoint(
          label: formatShortDayMonth(entry.date),
          weightKg: entry.weightKg,
        ),
    ];
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader();

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        SvgPicture.asset(
          'assets/figma/logo_home.svg',
          width: 40,
          height: 40,
          colorFilter: isDark
              ? const ColorFilter.matrix([
                  -1, 0, 0, 0, 255,
                  0, -1, 0, 0, 255,
                  0, 0, -1, 0, 255,
                  0, 0, 0, 1, 0,
                ])
              : null,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Progreso',
                style: Theme.of(context).textTheme.headlineMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                'MÉTRICAS Y RENDIMIENTO',
                maxLines: 1,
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
    );
  }
}

class _MonthlyHeatmapGrid extends StatelessWidget {
  const _MonthlyHeatmapGrid({
    required this.daysInMonth,
    required this.firstWeekdayOffset,
    required this.trainedDays,
  });

  final int daysInMonth;
  final int firstWeekdayOffset;
  final Set<int> trainedDays;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final totalCells = firstWeekdayOffset + daysInMonth;
    final rowCount = (totalCells / 7).ceil();
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 8.0;
        final cellSize = math.min(
          34.0,
          (constraints.maxWidth - gap * 6) / 7,
        );
        return Column(
          children: [
            for (var r = 0; r < rowCount; r++) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var c = 0; c < 7; c++)
                    Builder(
                      builder: (context) {
                        final day = r * 7 + c - firstWeekdayOffset + 1;
                        if (day < 1 || day > daysInMonth) {
                          return SizedBox(width: cellSize, height: cellSize);
                        }
                        final active = trainedDays.contains(day);
                        return Container(
                          key: Key('heatmap_day_$day'),
                          width: cellSize,
                          height: cellSize,
                          decoration: BoxDecoration(
                            color: active ? p.primary : p.elevated,
                            border: active
                                ? null
                                : Border.all(color: p.border),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        );
                      },
                    ),
                ],
              ),
              if (r < rowCount - 1) const SizedBox(height: gap),
            ],
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < kWeekdayInitials.length; i++)
                  SizedBox(
                    key: Key('heatmap_weekday_$i'),
                    width: cellSize,
                    child: Text(
                      kWeekdayInitials[i],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        height: 14 / 12,
                        letterSpacing: .6,
                        fontWeight: FontWeight.w600,
                        color: p.text,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _TrendBadge extends StatelessWidget {
  const _TrendBadge({
    required this.deltaKg,
    required this.referenceKg,
    required this.targetKg,
    required this.unit,
  });

  final double deltaKg;
  final double referenceKg;
  final double targetKg;
  final WeightUnit unit;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final improving = isWeightDeltaImproving(
      deltaKg: deltaKg,
      referenceKg: referenceKg,
      targetKg: targetKg,
    );
    final accent = improving ? p.success : p.secondary;
    return Container(
      key: const Key('progress_weight_trend_badge'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: .15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          HugeIcon(
            icon: deltaKg <= 0
                ? HugeIcons.strokeRoundedChartDown
                : HugeIcons.strokeRoundedChartUp,
            size: 14,
            color: accent,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '${formatSignedWeight(deltaKg, unit)} vs mes ant.',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                height: 14 / 11,
                fontWeight: FontWeight.w600,
                color: accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordsEntryCard extends StatelessWidget {
  const _RecordsEntryCard({
    required this.recordsCount,
    required this.latestRecord,
    required this.unit,
    required this.onTap,
  });

  final int recordsCount;
  final PersonalRecordEntry? latestRecord;
  final WeightUnit unit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasRecords = latestRecord != null;
    return ProgressCard(
      key: const Key('progress_records_card'),
      onTap: onTap,
      borderColor: hasRecords ? p.gold : p.border,
      gradient: hasRecords
          ? LinearGradient(
              colors: [p.card, p.gold.withValues(alpha: .14)],
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
            )
          : null,
      child: Row(
        children: [
          Container(
            key: const Key('progress_records_trophy_badge'),
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: hasRecords ? p.gold : p.elevated,
              borderRadius: BorderRadius.circular(12),
            ),
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedChampion,
              size: 22,
              color: hasRecords
                  ? (isDark ? const Color(0xff0f172a) : Colors.white)
                  : progressMutedColor(context),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasRecords
                      ? 'Récords (PR) · $recordsCount'
                      : 'Récords (PR)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  hasRecords
                      ? '${latestRecord!.exerciseName} · ${formatWeight(latestRecord!.weightKg, unit, decimals: 1, trimTrailingZero: false)}'
                      : 'Sin récords aún · Ver marcas personales',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    height: 18 / 13,
                    color: p.secondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          HugeIcon(
            icon: HugeIcons.strokeRoundedArrowRight01,
            size: 18,
            color: p.secondary,
          ),
        ],
      ),
    );
  }
}

/// Estado vacío de Progreso fiel a Figma `325:1553`.
class _ProgressEmptyView extends StatelessWidget {
  const _ProgressEmptyView({
    required this.top,
    required this.monthLabel,
    required this.profile,
    required this.unit,
    required this.onOpenAttendance,
    required this.onOpenVolume,
    required this.onOpenBodyWeight,
    required this.onOpenRecords,
  });

  final double top;
  final String monthLabel;
  final UserProfile profile;
  final WeightUnit unit;
  final VoidCallback onOpenAttendance;
  final VoidCallback onOpenVolume;
  final VoidCallback onOpenBodyWeight;
  final VoidCallback onOpenRecords;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final initialWeight = formatWeight(
      profile.weightKg,
      unit,
      decimals: 1,
      trimTrailingZero: false,
    );
    final goalWeight = formatWeight(
      profile.targetWeightKg,
      unit,
      decimals: 1,
      trimTrailingZero: false,
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(20, top, 20, 20),
      children: [
        const _ProgressHeader(),
        const SizedBox(height: 20),
        ProgressCard(
          key: const Key('progress_attendance_card'),
          onTap: onOpenAttendance,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Asistencia · $monthLabel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '0 DÍAS',
                    style: TextStyle(
                      fontFamily: 'Space Mono',
                      fontSize: 12,
                      height: 14 / 12,
                      fontWeight: FontWeight.bold,
                      color: progressMutedColor(context),
                    ),
                  ),
                  const SizedBox(width: 6),
                  HugeIcon(
                    key: const Key('progress_attendance_chevron'),
                    icon: HugeIcons.strokeRoundedArrowRight01,
                    size: 16,
                    color: p.secondary,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  const gap = 8.0;
                  final size = math.min(
                    36.0,
                    (constraints.maxWidth - gap * 6) / 7,
                  );
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (var i = 0; i < 7; i++)
                        Container(
                          width: size,
                          height: size,
                          decoration: BoxDecoration(
                            color: p.elevated,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 10),
              Text(
                'Tus días entrenados se iluminarán aquí.',
                style: TextStyle(
                  fontSize: 14,
                  height: 18 / 14,
                  color: p.secondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ProgressCard(
          key: const Key('progress_volume_card'),
          onTap: onOpenVolume,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Volumen Semanal',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: 8),
                  HugeIcon(
                    key: const Key('progress_volume_chevron'),
                    icon: HugeIcons.strokeRoundedArrowRight01,
                    size: 16,
                    color: p.secondary,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '0 ${unit.label}',
                style: TextStyle(
                  fontFamily: 'Space Mono',
                  fontSize: 22,
                  height: 28 / 22,
                  fontWeight: FontWeight.bold,
                  color: progressMutedColor(context),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final day in kWeekdayInitials)
                    Column(
                      children: [
                        Container(
                          width: 26,
                          height: 12,
                          decoration: BoxDecoration(
                            color: p.elevated,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          day,
                          style: TextStyle(
                            fontSize: 12,
                            height: 14 / 12,
                            letterSpacing: .6,
                            fontWeight: FontWeight.w600,
                            color: progressMutedColor(context),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Completa tu primer entreno para calcular tu volumen.',
                style: TextStyle(
                  fontSize: 14,
                  height: 18 / 14,
                  color: p.secondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ProgressCard(
          key: const Key('progress_bodyweight_card'),
          onTap: onOpenBodyWeight,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Peso Inicial (Onboarding)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    initialWeight,
                    style: TextStyle(
                      fontFamily: 'Space Mono',
                      fontSize: 16,
                      height: 22 / 16,
                      fontWeight: FontWeight.bold,
                      color: p.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Meta: $goalWeight · Registra tu peso semanal para ver la tendencia.',
                style: TextStyle(
                  fontSize: 14,
                  height: 18 / 14,
                  color: p.secondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _RecordsEntryCard(
          recordsCount: 0,
          latestRecord: null,
          unit: unit,
          onTap: onOpenRecords,
        ),
      ],
    );
  }
}
