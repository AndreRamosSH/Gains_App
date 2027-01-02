import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../design_system/gains_theme.dart';
import '../../history/data/history_store.dart';
import '../../history/presentation/history_detail_modal.dart';
import '../../profile/data/profile_store.dart';
import '../../profile/domain/user_profile.dart';
import '../../workout/domain/workout_session.dart';
import 'progress_charts.dart';
import 'progress_helpers.dart';

/// Pantalla de detalle de Asistencia (Figma `318:1360`).
class AttendanceStatsScreen extends ConsumerStatefulWidget {
  const AttendanceStatsScreen({super.key});

  @override
  ConsumerState<AttendanceStatsScreen> createState() =>
      _AttendanceStatsScreenState();
}

class _AttendanceStatsScreenState extends ConsumerState<AttendanceStatsScreen> {
  late DateTime _visibleMonth;
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month);
    _selectedDay = progressDateOnly(now);
  }

  void _shiftMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
      _selectedDay = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final history = ref.watch(visibleWorkoutHistoryProvider);
    final stats = ref.watch(workoutStatsProvider);
    final unit = ref.watch(userSettingsProvider.select((s) => s.weightUnit));
    final monthSessions = sessionsInMonth(history, _visibleMonth);
    final sessionsByDay = <int, List<WorkoutSummary>>{};
    for (final session in monthSessions) {
      final day = session.completedAt!.day;
      sessionsByDay.putIfAbsent(day, () => []).add(session);
    }

    final firstWeekdayOffset =
        DateTime(_visibleMonth.year, _visibleMonth.month, 1).weekday - 1;
    final daysInMonth = DateTime(
      _visibleMonth.year,
      _visibleMonth.month + 1,
      0,
    ).day;
    final totalCells = firstWeekdayOffset + daysInMonth;
    final rowCount = (totalCells / 7).ceil();

    // Selecciona automáticamente el día entrenado más reciente del mes si no hay uno elegido.
    final activeSelectedDay =
        (_selectedDay != null &&
            _selectedDay!.year == _visibleMonth.year &&
            _selectedDay!.month == _visibleMonth.month)
        ? _selectedDay!.day
        : (sessionsByDay.keys.isEmpty
              ? null
              : sessionsByDay.keys.reduce(math.max));
    final selectedSessions = activeSelectedDay == null
        ? const <WorkoutSummary>[]
        : (sessionsByDay[activeSelectedDay] ?? const []);

    final weekdayCounts = sessionsCountByWeekday(history);
    final maxWeekdayCount = weekdayCounts.fold<int>(0, math.max);

    final topPadding = math.max(20.0, 28.0);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 393),
            child: ListView(
              padding: EdgeInsets.fromLTRB(20, topPadding, 20, 28),
              children: [
                const ProgressAppBar(title: 'Asistencia'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ProgressCard(
                        borderColor: p.gold,
                        gradient: LinearGradient(
                          colors: [
                            p.card,
                            p.gold.withValues(alpha: .15),
                          ],
                          begin: Alignment.bottomLeft,
                          end: Alignment.topRight,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                HugeIcon(
                                  icon: HugeIcons.strokeRoundedFire02,
                                  size: 16,
                                  color: p.gold,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'RACHA ACTUAL',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      height: 14 / 12,
                                      letterSpacing: .6,
                                      fontWeight: FontWeight.w600,
                                      color: p.gold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${stats.currentStreakWeeks} ${stats.currentStreakWeeks == 1 ? 'sem' : 'sems'}',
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
                            const SizedBox(height: 4),
                            Text(
                              'Meta: ${stats.weeklyGoal} días/sem',
                              maxLines: 1,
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
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ProgressCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'MEJOR RACHA',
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
                            const SizedBox(height: 6),
                            Text(
                              '${stats.bestStreakWeeks} ${stats.bestStreakWeeks == 1 ? 'sem' : 'sems'}',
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
                            const SizedBox(height: 4),
                            Text(
                              '${stats.totalSessions} ${stats.totalSessions == 1 ? 'sesión total' : 'sesiones totales'}',
                              maxLines: 1,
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
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ProgressCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'Mes anterior',
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _shiftMonth(-1),
                            icon: HugeIcon(
                              icon: HugeIcons.strokeRoundedArrowLeft01,
                              size: 18,
                              color: p.text,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              '${formatMonthYear(_visibleMonth)} · ${monthSessions.length} ${monthSessions.length == 1 ? 'sesión' : 'sesiones'}',
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                height: 22 / 15,
                                fontWeight: FontWeight.w600,
                                color: p.text,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Mes siguiente',
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _shiftMonth(1),
                            icon: HugeIcon(
                              icon: HugeIcons.strokeRoundedArrowRight01,
                              size: 18,
                              color: p.text,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          for (final day in kWeekdayInitials)
                            Expanded(
                              child: Center(
                                child: Text(
                                  day,
                                  style: TextStyle(
                                    fontSize: 12,
                                    height: 14 / 12,
                                    letterSpacing: .6,
                                    fontWeight: FontWeight.w600,
                                    color: progressMutedColor(context),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      for (var row = 0; row < rowCount; row++) ...[
                        Row(
                          children: [
                            for (var col = 0; col < 7; col++)
                              Expanded(
                                child: Builder(
                                  builder: (context) {
                                    final index = row * 7 + col;
                                    final dayNumber =
                                        index - firstWeekdayOffset + 1;
                                    if (dayNumber < 1 ||
                                        dayNumber > daysInMonth) {
                                      return const SizedBox(height: 36);
                                    }
                                    final trained = sessionsByDay.containsKey(
                                      dayNumber,
                                    );
                                    final selected =
                                        activeSelectedDay == dayNumber;
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 2,
                                      ),
                                      child: GestureDetector(
                                        onTap: () => setState(() {
                                          _selectedDay = DateTime(
                                            _visibleMonth.year,
                                            _visibleMonth.month,
                                            dayNumber,
                                          );
                                        }),
                                        child: Container(
                                          height: 36,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: trained
                                                ? p.primary
                                                : p.elevated,
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            border: selected
                                                ? Border.all(
                                                    color: p.text,
                                                    width: 1.5,
                                                  )
                                                : null,
                                          ),
                                          child: Text(
                                            '$dayNumber',
                                            style: TextStyle(
                                              fontFamily: 'Space Mono',
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: trained
                                                  ? Colors.white
                                                  : progressMutedColor(context),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                          ],
                        ),
                        if (row < rowCount - 1) const SizedBox(height: 8),
                      ],
                      const SizedBox(height: 14),
                      _SelectedDayPreview(
                        key: const Key('attendance_selected_day_preview'),
                        month: _visibleMonth,
                        dayNumber: activeSelectedDay,
                        sessions: selectedSessions,
                        unit: unit,
                        onSelectSession: (session) => showHistoryDetailModal(
                          context,
                          summary: session,
                          unit: unit,
                          onDelete: () => ref
                              .read(workoutHistoryProvider.notifier)
                              .removeSession(session),
                        ),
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
                        'Consistencia por día',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (var i = 0; i < 7; i++)
                            Expanded(
                              child: _ConsistencyBar(
                                label: kWeekdayInitials[i],
                                count: weekdayCounts[i],
                                maxCount: maxWeekdayCount,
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
    );
  }
}

class _SelectedDayPreview extends StatelessWidget {
  const _SelectedDayPreview({
    super.key,
    required this.month,
    required this.dayNumber,
    required this.sessions,
    required this.unit,
    this.onSelectSession,
  });

  final DateTime month;
  final int? dayNumber;
  final List<WorkoutSummary> sessions;
  final WeightUnit unit;
  final ValueChanged<WorkoutSummary>? onSelectSession;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final date = dayNumber == null
        ? null
        : DateTime(month.year, month.month, dayNumber!);

    if (sessions.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: p.elevated,
          border: Border.all(color: p.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              date != null
                  ? '${formatDayHeading(date)} · Día de descanso'
                  : 'Sin sesiones en este mes',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                height: 16 / 13,
                fontWeight: FontWeight.w600,
                color: p.text,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Completa un entrenamiento para verlo aquí.',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                height: 18 / 13,
                color: p.secondary,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < sessions.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _SelectedDaySessionCard(
            date: date,
            session: sessions[i],
            unit: unit,
            onTap: onSelectSession == null
                ? null
                : () => onSelectSession!(sessions[i]),
          ),
        ],
      ],
    );
  }
}

class _SelectedDaySessionCard extends StatelessWidget {
  const _SelectedDaySessionCard({
    required this.date,
    required this.session,
    required this.unit,
    this.onTap,
  });

  final DateTime? date;
  final WorkoutSummary session;
  final WeightUnit unit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final navigable = onTap != null;
    final content = Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: navigable ? null : p.elevated,
        border: Border.all(color: p.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date != null
                      ? '${formatDayHeading(date!)} · ${session.routineName}'
                      : session.routineName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    height: 16 / 13,
                    fontWeight: FontWeight.w600,
                    color: p.text,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${formatDurationShort(session.duration)} · ${formatVolume(session.volume, unit)} · ${session.completedSets} ${session.completedSets == 1 ? 'serie' : 'series'}',
                  maxLines: 1,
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
          if (navigable) ...[
            const SizedBox(width: 8),
            HugeIcon(
              icon: HugeIcons.strokeRoundedArrowRight01,
              size: 16,
              color: p.secondary,
            ),
          ],
        ],
      ),
    );

    if (!navigable) return content;

    return Material(
      color: p.elevated,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: content,
      ),
    );
  }
}

class _ConsistencyBar extends StatelessWidget {
  const _ConsistencyBar({
    required this.label,
    required this.count,
    required this.maxCount,
  });

  final String label;
  final int count;
  final int maxCount;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final active = count > 0;
    final barHeight = (!active || maxCount <= 0)
        ? 18.0
        : math.max(24.0, 74.0 * (count / maxCount));
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 26,
          height: barHeight,
          decoration: BoxDecoration(
            color: active ? p.primary : p.elevated,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            height: 14 / 12,
            letterSpacing: .6,
            fontWeight: FontWeight.w600,
            color: active ? p.text : progressMutedColor(context),
          ),
        ),
      ],
    );
  }
}
