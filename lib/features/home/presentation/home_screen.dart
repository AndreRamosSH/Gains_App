import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../design_system/gains_theme.dart';
import '../../history/data/history_store.dart';
import '../../profile/domain/user_profile.dart';
import '../../routines/domain/routine_models.dart';
import '../../routines/presentation/routine_widgets.dart';

enum HomePreview { populated, empty, workoutMinimized }

/// Formatea la fecha actual en español en mayúsculas (ej. `'SÁBADO, 2 DE ENERO'`).
String formatHomeDate(DateTime date) {
  const weekdays = [
    'LUNES',
    'MARTES',
    'MIÉRCOLES',
    'JUEVES',
    'VIERNES',
    'SÁBADO',
    'DOMINGO',
  ];
  const months = [
    'ENERO',
    'FEBRERO',
    'MARZO',
    'ABRIL',
    'MAYO',
    'JUNIO',
    'JULIO',
    'AGOSTO',
    'SEPTIEMBRE',
    'OCTUBRE',
    'NOVIEMBRE',
    'DICIEMBRE',
  ];
  return '${weekdays[date.weekday - 1]}, ${date.day} DE ${months[date.month - 1]}';
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    this.preview = HomePreview.populated,
    this.name = '',
    this.currentWeight = 70,
    this.targetWeight = 70,
    this.trainingDays = 4,
    this.femaleAvatar = false,
    this.onCreateRoutine,
    this.onOpenProfile,
    this.routines,
    this.onOpenRoutine,
    this.onStartRoutine,
    this.weightUnit = WeightUnit.kg,
    this.weeklyAttendance,
    this.latestRecord,
    this.isDataEmpty = false,
    this.now,
    this.onTapWeight,
    this.onTapAttendance,
    this.onTapRecords,
  });
  final HomePreview preview;
  final String name;
  final double currentWeight, targetWeight;
  final int trainingDays;
  final bool femaleAvatar;
  final VoidCallback? onCreateRoutine, onOpenProfile;
  final VoidCallback? onTapWeight, onTapAttendance, onTapRecords;
  final List<Routine>? routines;
  final ValueChanged<Routine>? onOpenRoutine, onStartRoutine;
  final WeightUnit weightUnit;
  final int? weeklyAttendance;
  final PersonalRecordEntry? latestRecord;
  final bool isDataEmpty;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final empty = preview == HomePreview.empty;
    final showEmptyStats = empty || isDataEmpty;
    final attendance = showEmptyStats ? 0 : (weeklyAttendance ?? 0);
    final hasRecord = !showEmptyStats && latestRecord != null;
    final goalReached = (currentWeight - targetWeight).abs() < 0.05;
    final trimmedName = name.trim();
    final greeting = trimmedName.isEmpty
        ? 'Buenos días'
        : 'Buenos días, $trimmedName';
    final dateLabel = formatHomeDate(now ?? DateTime.now());
    final hasRoutines = !empty && routines != null && routines!.isNotEmpty;
    final currentWeightLabel = formatWeight(
      currentWeight,
      weightUnit,
      decimals: 1,
      trimTrailingZero: false,
    );
    final targetWeightLabel = formatWeight(
      targetWeight,
      weightUnit,
      decimals: 1,
      trimTrailingZero: false,
    );
    final top = math.max(24.0, 48 - MediaQuery.viewPaddingOf(context).top);
    return ListView(
      padding: EdgeInsets.fromLTRB(20, top, 20, 16),
      children: [
        Row(
          children: [
            SvgPicture.asset(
              'assets/figma/logo_home.svg',
              width: 40,
              height: 40,
              colorFilter: Theme.of(context).brightness == Brightness.dark
                  ? const ColorFilter.matrix([
                      -1, 0, 0, 0, 255,
                      0, -1, 0, 0, 255,
                      0, 0, -1, 0, 255,
                      0, 0, 0, 1, 0,
                    ])
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    greeting,
                    style: Theme.of(context).textTheme.headlineMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dateLabel,
                    style: TextStyle(
                      fontSize: 14,
                      height: 18 / 14,
                      color: p.secondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Semantics(
              button: true,
              label: 'Perfil',
              child: InkWell(
                onTap: onOpenProfile,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 42,
                  height: 42,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: p.input,
                    border: Border.all(color: p.border),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Image.asset(
                    'assets/figma/cat_${femaleAvatar ? 'female' : 'male'}_portrait.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = (constraints.maxWidth - 12) / 2;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: width,
                  child: _StatCard(
                    icon: HugeIcons.strokeRoundedWeightScale,
                    label: 'Peso Actual',
                    value: currentWeightLabel,
                    detail: 'Meta: $targetWeightLabel',
                    onTap: onTapWeight,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _StatCard(
                    icon: HugeIcons.strokeRoundedTarget02,
                    label: 'Peso Objetivo',
                    value: targetWeightLabel,
                    detail: goalReached ? '¡Meta alcanzada!' : 'En Proceso',
                    onTap: onTapWeight,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _StatCard(
                    icon: HugeIcons.strokeRoundedCalendar04,
                    label: 'Asistencia',
                    value: '$attendance/$trainingDays',
                    detail:
                        'Meta: $trainingDays ${trainingDays == 1 ? 'día' : 'días'}',
                    onTap: onTapAttendance,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _StatCard(
                    icon: HugeIcons.strokeRoundedAward01,
                    label: hasRecord
                        ? latestRecord!.exerciseName
                        : 'Récords (PR)',
                    value: hasRecord
                        ? formatWeight(
                            latestRecord!.weightKg,
                            weightUnit,
                            decimals: 1,
                            trimTrailingZero: false,
                          )
                        : '— ${weightUnit.label}',
                    detail: hasRecord ? 'Aumento de Fuerza' : 'Sin récords aún',
                    highlight: hasRecord,
                    onTap: onTapRecords,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        Text('Mis Rutinas', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        if (!hasRoutines)
          _EmptyRoutine(femaleAvatar: femaleAvatar, onCreate: onCreateRoutine)
        else ...[
          for (final routine in routines!) ...[
            RoutineCard(
              routine: routine,
              onTap: () => onOpenRoutine?.call(routine),
              onStart: () => onStartRoutine?.call(routine),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.detail,
    this.highlight = false,
    this.onTap,
  });
  final List<List<dynamic>> icon;
  final String label, value, detail;
  final bool highlight;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final card = Container(
      height: 138,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: highlight ? null : p.card,
        gradient: highlight
            ? LinearGradient(
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
                colors: [p.card, const Color(0xffffd700).withValues(alpha: .36)],
              )
            : null,
        border: Border.all(color: highlight ? p.gold : p.border),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff0f172a).withValues(alpha: .06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              HugeIcon(icon: icon, color: p.secondary, size: 24),
              const Spacer(),
              if (highlight)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xffffd700),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'PR',
                    style: TextStyle(
                      fontSize: 12,
                      height: 14 / 12,
                      letterSpacing: .6,
                      color: GainsPalette.light.gold,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: p.secondary, fontSize: 14, height: 18 / 14),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Space Mono',
              color: highlight ? p.gold : p.text,
              fontSize: 22,
              height: 28 / 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            detail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark ? p.secondary : p.muted,
              fontSize: 12,
              height: 14 / 12,
              letterSpacing: .6,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return card;
    return Semantics(
      button: true,
      label: '$label: $value',
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: card,
        ),
      ),
    );
  }
}

class _EmptyRoutine extends StatelessWidget {
  const _EmptyRoutine({required this.femaleAvatar, this.onCreate});
  final bool femaleAvatar;
  final VoidCallback? onCreate;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    child: Column(
      children: [
        Image.asset(
          'assets/figma/cat_${femaleAvatar ? 'female' : 'male'}_ready.png',
          width: 90,
          height: 90,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 10),
        Text(
          'Aún no tienes rutinas',
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          'Crea tu primera rutina para empezar a registrar tus entrenamientos.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            height: 20 / 15,
            color: context.gains.secondary,
          ),
        ),
        const SizedBox(height: 10),
        FilledButton(
          onPressed: onCreate,
          child: const Text('Crear primera rutina'),
        ),
      ],
    ),
  );
}
