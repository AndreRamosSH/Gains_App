import 'dart:math' as math;

import '../../history/data/history_store.dart';
import '../../profile/domain/user_profile.dart';
import '../../workout/domain/workout_session.dart';

const List<String> kSpanishMonths = [
  'Enero',
  'Febrero',
  'Marzo',
  'Abril',
  'Mayo',
  'Junio',
  'Julio',
  'Agosto',
  'Septiembre',
  'Octubre',
  'Noviembre',
  'Diciembre',
];

const List<String> kSpanishShortMonths = [
  'Ene',
  'Feb',
  'Mar',
  'Abr',
  'May',
  'Jun',
  'Jul',
  'Ago',
  'Sep',
  'Oct',
  'Nov',
  'Dic',
];

const List<String> kSpanishWeekdays = [
  'Lunes',
  'Martes',
  'Miércoles',
  'Jueves',
  'Viernes',
  'Sábado',
  'Domingo',
];

const List<String> kSpanishShortWeekdays = [
  'Lun',
  'Mar',
  'Mié',
  'Jue',
  'Vie',
  'Sáb',
  'Dom',
];

const List<String> kWeekdayInitials = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

/// Periodo disponible en la vista de detalle de volumen.
enum VolumeRange { week, month, threeMonths, year }

extension VolumeRangeX on VolumeRange {
  String get label => switch (this) {
    VolumeRange.week => 'Sem',
    VolumeRange.month => 'Mes',
    VolumeRange.threeMonths => '3M',
    VolumeRange.year => 'Año',
  };
}

/// Barra genérica para gráficas de volumen y consistencia.
class VolumeBarDatum {
  const VolumeBarDatum({
    required this.label,
    required this.tooltipLabel,
    required this.value,
    this.isHighlighted = false,
  });

  final String label;
  final String tooltipLabel;
  final double value;
  final bool isHighlighted;
}

/// Series acumuladas por grupo muscular.
class MuscleBalanceDatum {
  const MuscleBalanceDatum({
    required this.muscle,
    required this.sets,
  });

  final String muscle;
  final int sets;
}

/// Resumen calculado para la vista de peso corporal.
class BodyWeightSummary {
  const BodyWeightSummary({
    required this.currentKg,
    required this.targetKg,
    required this.startKg,
    required this.weeklyPaceKg,
    required this.monthlyDeltaKg,
    required this.progress,
    required this.remainingKg,
    required this.goalReached,
  });

  final double currentKg;
  final double targetKg;
  final double startKg;
  final double weeklyPaceKg;
  final double monthlyDeltaKg;
  final double progress;
  final double remainingKg;
  final bool goalReached;
}

DateTime progressDateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime progressStartOfIsoWeek(DateTime d) {
  final day = progressDateOnly(d);
  return day.subtract(Duration(days: day.weekday - DateTime.monday));
}

String formatMonthYear(DateTime date) =>
    '${kSpanishMonths[date.month - 1]} ${date.year}';

String formatDayShortDate(DateTime date) =>
    '${kSpanishShortWeekdays[date.weekday - 1]}, ${date.day} ${kSpanishShortMonths[date.month - 1]}';

String formatShortDayMonth(DateTime date) =>
    '${date.day} ${kSpanishShortMonths[date.month - 1]}';

String formatDayHeading(DateTime date) =>
    '${kSpanishWeekdays[date.weekday - 1]} ${date.day}';

/// Determina una categoría muscular legible en español a partir del ejercicio.
String muscleGroupForExercise(String exerciseId, String exerciseName) {
  final id = exerciseId.toLowerCase();
  final name = exerciseName.toLowerCase();
  if (id.startsWith('lats/') ||
      id.startsWith('upper-back/') ||
      id.startsWith('traps/') ||
      id.startsWith('spine/') ||
      name.contains('jalón') ||
      name.contains('remo') ||
      name.contains('espalda') ||
      name.contains('dominada')) {
    return 'Espalda';
  }
  if (id.startsWith('pectorals/') ||
      name.contains('pecho') ||
      name.contains('banca') ||
      name.contains('flexión') ||
      name.contains('apertura')) {
    return 'Pecho';
  }
  if (id.startsWith('glutes/') ||
      id.startsWith('quads/') ||
      id.startsWith('hamstrings/') ||
      id.startsWith('calves/') ||
      id.startsWith('adductors/') ||
      name.contains('sentadilla') ||
      name.contains('prensa') ||
      name.contains('cuádriceps') ||
      name.contains('pierna') ||
      name.contains('zancada') ||
      name.contains('peso muerto')) {
    return 'Piernas';
  }
  if (id.startsWith('delts/') ||
      name.contains('hombro') ||
      name.contains('face pull') ||
      name.contains('press militar') ||
      name.contains('elevación')) {
    return 'Hombros';
  }
  if (id.startsWith('biceps/') ||
      id.startsWith('triceps/') ||
      id.startsWith('forearms/') ||
      name.contains('curl') ||
      name.contains('bíceps') ||
      name.contains('tríceps') ||
      name.contains('brazo')) {
    return 'Brazos';
  }
  if (id.startsWith('abs/') ||
      name.contains('abdomen') ||
      name.contains('plancha')) {
    return 'Core';
  }
  return 'General';
}

/// Calcula el volumen compacto para etiquetas sobre barras (`7.2k`, `450`).
String formatCompactNumberOnly(double volumeKg, WeightUnit unit) {
  final converted = convertWeight(volumeKg, unit);
  if (converted <= 0) return '0';
  if (converted.abs() >= 1000) {
    final k = (converted / 1000).toStringAsFixed(1);
    final clean = k.endsWith('.0') ? k.substring(0, k.length - 2) : k;
    return '${clean}k';
  }
  return converted.round().toString();
}

/// Formatea un delta con signo menos tipográfico o más (p. ej. `−0.3 kg`).
String formatSignedWeight(double deltaKg, WeightUnit unit, {int decimals = 1}) {
  final converted = convertWeight(deltaKg, unit);
  final absVal = converted.abs().toStringAsFixed(decimals);
  final normalized = absVal
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
  final clean = normalized == '' ? '0' : normalized;
  if (converted.abs() < 0.05) return '0 ${unit.label}';
  final sign = converted > 0 ? '+' : '−';
  return '$sign$clean ${unit.label}';
}

/// Estima 1RM consistente con el diseño de Figma (`peso * 1.25`).
double estimateOneRepMaxKg(double weightKg) => weightKg * 1.25;

/// Cuenta sesiones por día de la semana (índice 0 = Lunes .. 6 = Domingo).
List<int> sessionsCountByWeekday(List<WorkoutSummary> sessions) {
  final counts = List<int>.filled(7, 0);
  for (final session in sessions) {
    final date = session.completedAt;
    if (date == null) continue;
    counts[date.weekday - 1]++;
  }
  return counts;
}

/// Obtiene las sesiones correspondientes a un mes calendario específico.
List<WorkoutSummary> sessionsInMonth(
  List<WorkoutSummary> sessions,
  DateTime month,
) => sessions
    .where(
      (s) =>
          s.completedAt != null &&
          s.completedAt!.year == month.year &&
          s.completedAt!.month == month.month,
    )
    .toList(growable: false);

/// Obtiene el conjunto de días entrenados dentro de un mes específico.
Set<int> trainedDayNumbersInMonth(
  List<WorkoutSummary> sessions,
  DateTime month,
) => {
  for (final s in sessionsInMonth(sessions, month)) s.completedAt!.day,
};

/// Construye las 7 barras diarias (L..D) de volumen de la semana actual.
List<VolumeBarDatum> buildCurrentWeekVolumeBars(
  List<WorkoutSummary> sessions, {
  DateTime? now,
}) {
  final ref = progressDateOnly(now ?? DateTime.now());
  final weekStart = progressStartOfIsoWeek(ref);
  final values = List<double>.filled(7, 0);
  for (final session in sessions) {
    final dt = session.completedAt;
    if (dt == null) continue;
    final day = progressDateOnly(dt);
    final diff = day.difference(weekStart).inDays;
    if (diff >= 0 && diff < 7) {
      values[diff] += session.volume;
    }
  }
  var maxIndex = -1;
  var maxVal = 0.0;
  for (var i = 0; i < 7; i++) {
    if (values[i] >= maxVal && values[i] > 0) {
      maxVal = values[i];
      maxIndex = i;
    }
  }
  return [
    for (var i = 0; i < 7; i++)
      VolumeBarDatum(
        label: kWeekdayInitials[i],
        tooltipLabel: kSpanishShortWeekdays[i].toUpperCase(),
        value: values[i],
        isHighlighted: i == maxIndex,
      ),
  ];
}

/// Construye barras según el periodo seleccionado en `VolumeStatsScreen`.
({
  List<VolumeBarDatum> bars,
  double totalKg,
  double deltaPercent,
  String heading,
})
buildVolumeRangeData(
  List<WorkoutSummary> sessions,
  VolumeRange range, {
  DateTime? now,
}) {
  final ref = progressDateOnly(now ?? DateTime.now());
  switch (range) {
    case VolumeRange.week:
      final bars = buildCurrentWeekVolumeBars(sessions, now: ref);
      final total = bars.fold<double>(0, (s, b) => s + b.value);
      final prevStart = progressStartOfIsoWeek(ref).subtract(
        const Duration(days: 7),
      );
      final prevEnd = prevStart.add(const Duration(days: 7));
      final prevTotal = sessions
          .where((s) {
            final dt = s.completedAt;
            if (dt == null) return false;
            final day = progressDateOnly(dt);
            return !day.isBefore(prevStart) && day.isBefore(prevEnd);
          })
          .fold<double>(0, (sum, s) => sum + s.volume);
      return (
        bars: bars,
        totalKg: total,
        deltaPercent: _percentDelta(total, prevTotal),
        heading: 'VOLUMEN TOTAL (SEMANA ACTUAL)',
      );
    case VolumeRange.month:
      final currentMonth = DateTime(ref.year, ref.month);
      final prevMonth = DateTime(ref.year, ref.month - 1);
      final values = List<double>.filled(4, 0);
      for (final s in sessionsInMonth(sessions, currentMonth)) {
        final day = s.completedAt!.day;
        final weekIndex = ((day - 1) ~/ 7).clamp(0, 3);
        values[weekIndex] += s.volume;
      }
      final prevMonthTotal = sessionsInMonth(
        sessions,
        prevMonth,
      ).fold<double>(0, (sum, s) => sum + s.volume);
      final total = values.fold<double>(0, (a, b) => a + b);
      final maxIdx = _indexOfMax(values);
      return (
        bars: [
          for (var i = 0; i < 4; i++)
            VolumeBarDatum(
              label: 'Sem ${i + 1}',
              tooltipLabel: 'SEM ${i + 1}',
              value: values[i],
              isHighlighted: i == maxIdx,
            ),
        ],
        totalKg: total,
        deltaPercent: _percentDelta(total, prevMonthTotal),
        heading: 'VOLUMEN TOTAL (${kSpanishMonths[ref.month - 1].toUpperCase()})',
      );
    case VolumeRange.threeMonths:
      final values = List<double>.filled(3, 0);
      final labels = <String>[];
      for (var i = 0; i < 3; i++) {
        final month = DateTime(ref.year, ref.month - (2 - i));
        labels.add(kSpanishShortMonths[month.month - 1]);
        values[i] = sessionsInMonth(sessions, month).fold<double>(
          0,
          (sum, s) => sum + s.volume,
        );
      }
      final total = values.fold<double>(0, (a, b) => a + b);
      final maxIdx = _indexOfMax(values);
      return (
        bars: [
          for (var i = 0; i < 3; i++)
            VolumeBarDatum(
              label: labels[i],
              tooltipLabel: labels[i].toUpperCase(),
              value: values[i],
              isHighlighted: i == maxIdx,
            ),
        ],
        totalKg: total,
        deltaPercent: values[1] > 0 ? _percentDelta(values[2], values[1]) : 0,
        heading: 'VOLUMEN TOTAL (ÚLTIMOS 3 MESES)',
      );
    case VolumeRange.year:
      final values = List<double>.filled(6, 0);
      final labels = <String>[];
      for (var i = 0; i < 6; i++) {
        final month = DateTime(ref.year, ref.month - (5 - i));
        labels.add(kSpanishShortMonths[month.month - 1]);
        values[i] = sessionsInMonth(sessions, month).fold<double>(
          0,
          (sum, s) => sum + s.volume,
        );
      }
      final total = values.fold<double>(0, (a, b) => a + b);
      final maxIdx = _indexOfMax(values);
      return (
        bars: [
          for (var i = 0; i < 6; i++)
            VolumeBarDatum(
              label: labels[i],
              tooltipLabel: labels[i].toUpperCase(),
              value: values[i],
              isHighlighted: i == maxIdx,
            ),
        ],
        totalKg: total,
        deltaPercent: values[4] > 0 ? _percentDelta(values[5], values[4]) : 0,
        heading: 'VOLUMEN TOTAL (${ref.year})',
      );
  }
}

int _indexOfMax(List<double> values) {
  var maxIdx = -1;
  var maxVal = 0.0;
  for (var i = 0; i < values.length; i++) {
    if (values[i] >= maxVal && values[i] > 0) {
      maxVal = values[i];
      maxIdx = i;
    }
  }
  return maxIdx;
}

double _percentDelta(double current, double previous) {
  if (previous <= 0) return current > 0 ? 100.0 : 0.0;
  return ((current - previous) / previous) * 100.0;
}

/// Balance muscular en series/semana estimado con los ejercicios del historial.
List<MuscleBalanceDatum> computeMuscleBalance(List<WorkoutSummary> sessions) {
  if (sessions.isEmpty) return const [];
  final setsByMuscle = <String, int>{};
  final weeks = <DateTime>{};
  for (final session in sessions) {
    if (session.completedAt != null) {
      weeks.add(progressStartOfIsoWeek(session.completedAt!));
    }
    for (final exercise in session.exercises) {
      final group = muscleGroupForExercise(exercise.id, exercise.name);
      setsByMuscle[group] = (setsByMuscle[group] ?? 0) + exercise.completedSets;
    }
  }
  final divisor = math.max(1, weeks.length);
  final items = [
    for (final entry in setsByMuscle.entries)
      MuscleBalanceDatum(
        muscle: entry.key,
        sets: math.max(1, (entry.value / divisor).round()),
      ),
  ]..sort((a, b) => b.sets.compareTo(a.sets));
  return items;
}

/// Calcula estadísticas de progreso de peso corporal respecto a la meta.
BodyWeightSummary computeBodyWeightSummary(
  List<BodyWeightEntry> log, {
  required UserProfile profile,
}) {
  if (log.isEmpty) {
    return BodyWeightSummary(
      currentKg: profile.weightKg,
      targetKg: profile.targetWeightKg,
      startKg: profile.weightKg,
      weeklyPaceKg: 0,
      monthlyDeltaKg: 0,
      progress: 0,
      remainingKg: (profile.weightKg - profile.targetWeightKg).abs(),
      goalReached: (profile.weightKg - profile.targetWeightKg).abs() < 0.1,
    );
  }
  final sortedAsc = [...log]..sort((a, b) => a.date.compareTo(b.date));
  final startKg = sortedAsc.first.weightKg;
  final currentKg = sortedAsc.last.weightKg;
  final targetKg = profile.targetWeightKg;
  final totalSpanDays = sortedAsc.last.date
      .difference(sortedAsc.first.date)
      .inDays;
  final totalDelta = currentKg - startKg;
  final weeklyPace = totalSpanDays > 0
      ? totalDelta / (totalSpanDays / 7.0)
      : 0.0;

  // Delta respecto a ~30 días atrás (o el registro más antiguo si es más corto).
  final monthCutoff = sortedAsc.last.date.subtract(const Duration(days: 30));
  final baseline = sortedAsc.firstWhere(
    (entry) => !entry.date.isBefore(monthCutoff),
    orElse: () => sortedAsc.first,
  );
  final monthlyDelta = currentKg - baseline.weightKg;

  final totalDistance = (startKg - targetKg).abs();
  final covered = (startKg - currentKg).abs();
  final movingRightWay =
      (targetKg < startKg && currentKg <= startKg) ||
      (targetKg > startKg && currentKg >= startKg);
  final remaining = (currentKg - targetKg).abs();
  final goalReached =
      remaining < 0.15 ||
      (targetKg < startKg && currentKg <= targetKg) ||
      (targetKg > startKg && currentKg >= targetKg);
  final progress = goalReached
      ? 1.0
      : (totalDistance <= 0 || !movingRightWay)
          ? 0.0
          : (covered / totalDistance).clamp(0.0, 1.0);

  return BodyWeightSummary(
    currentKg: currentKg,
    targetKg: targetKg,
    startKg: startKg,
    weeklyPaceKg: weeklyPace,
    monthlyDeltaKg: monthlyDelta,
    progress: progress,
    remainingKg: goalReached ? 0 : remaining,
    goalReached: goalReached,
  );
}

/// Indica si una variación [deltaKg] de peso corporal avanza hacia la meta
/// [targetKg] respecto a [referenceKg] (o mantiene el peso cuando es ~0).
bool isWeightDeltaImproving({
  required double deltaKg,
  required double referenceKg,
  required double targetKg,
}) {
  if (deltaKg.abs() < 0.05) return true;
  final goalDiff = targetKg - referenceKg;
  if (goalDiff.abs() < 0.05) return deltaKg <= 0;
  return goalDiff > 0 ? deltaKg > 0 : deltaKg < 0;
}

/// Calcula la racha más larga de días entrenados considerando la ventana de
/// semanas activas, útil para etiquetas cuando hay sesiones reales.
String formatDurationShort(Duration duration) {
  final minutes = duration.inMinutes;
  if (minutes >= 60) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? '$h h' : '$h h $m min';
  }
  return '$minutes min';
}
