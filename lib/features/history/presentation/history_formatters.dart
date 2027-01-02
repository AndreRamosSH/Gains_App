import '../../workout/domain/workout_session.dart';

const _weekdays = [
  'Lunes',
  'Martes',
  'Miércoles',
  'Jueves',
  'Viernes',
  'Sábado',
  'Domingo',
];

const _months = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

/// Formatea una fecha como `"Jueves, 8 de octubre"`.
String formatHistoryDate(DateTime date) {
  final weekday = _weekdays[date.weekday - 1];
  final month = _months[date.month - 1];
  return '$weekday, ${date.day} de $month';
}

/// Formatea una fecha con hora como `"Jueves, 8 de octubre · 18:30"`.
String formatHistoryDateTime(DateTime date) {
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '${formatHistoryDate(date)} · $hour:$minute';
}

/// Formatea el subtítulo del header: `"OCTUBRE · 14 SESIONES"`.
String formatHistoryHeaderSubtitle(
  List<WorkoutSummary> sessions, {
  DateTime? fallbackDate,
}) {
  final reference = sessions.isNotEmpty
      ? (sessions.first.completedAt ?? fallbackDate ?? DateTime.now())
      : (fallbackDate ?? DateTime.now());
  final month = _months[reference.month - 1].toUpperCase();
  final count = sessions.length;
  final noun = count == 1 ? 'SESIÓN' : 'SESIONES';
  return '$month · $count $noun';
}

/// Formatea la duración de una sesión en minutos (`"45 min"` o `"<1 min"`).
String formatSessionDuration(Duration duration) {
  if (duration.inSeconds <= 0) return '0 min';
  final minutes = duration.inMinutes;
  if (minutes == 0) return '<1 min';
  return '$minutes min';
}

/// Formatea el conteo de series en español (`"12 series"` / `"1 serie"`).
String formatSessionSets(int completedSets) =>
    '$completedSets ${completedSets == 1 ? 'serie' : 'series'}';

/// Infiere la etiqueta corta de grupo muscular/categoría de una sesión.
String inferSessionBadge(WorkoutSummary summary) {
  final id = (summary.routineId ?? '').toLowerCase();
  final name = summary.routineName.toLowerCase();
  final source = '$id $name';

  if (source.contains('cardio') ||
      source.contains('hiit') ||
      source.contains('correr') ||
      source.contains('caminata') ||
      source.contains('bici')) {
    return 'CARDIO';
  }

  if (source.contains('full') || source.contains('cuerpo completo')) {
    return 'FULL BODY';
  }
  if (source.contains('espalda') || source.contains('back')) {
    return 'ESPALDA';
  }
  if (source.contains('pecho') ||
      source.contains('chest') ||
      source.contains('push') ||
      source.contains('empuje')) {
    return 'PECHO';
  }
  if (source.contains('pierna') ||
      source.contains('cuádriceps') ||
      source.contains('cuadriceps') ||
      source.contains('glúteo') ||
      source.contains('gluteo') ||
      source.contains('femoral') ||
      source.contains('legs')) {
    return 'PIERNAS';
  }
  if (source.contains('hombro') || source.contains('shoulder')) {
    return 'HOMBROS';
  }
  if (source.contains('brazo') ||
      source.contains('bíceps') ||
      source.contains('biceps') ||
      source.contains('tríceps') ||
      source.contains('triceps') ||
      source.contains('arm')) {
    return 'BRAZOS';
  }
  if (source.contains('core') || source.contains('abdomen')) {
    return 'CORE';
  }
  if (source.contains('torso') || source.contains('upper')) {
    return 'TORSO';
  }
  return 'ENTRENO';
}
