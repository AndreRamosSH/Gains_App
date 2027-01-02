import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../core/database/app_bootstrap.dart';
import '../../../design_system/gains_dialogs.dart';
import '../../../design_system/gains_theme.dart';
import '../../history/data/history_store.dart';
import '../../home/presentation/home_screen.dart';
import '../../profile/data/profile_store.dart';
import '../../profile/domain/user_profile.dart';
import '../../shell/presentation/gains_shell.dart';
import 'quick_edit_setting_modal.dart';
import 'settings_widgets.dart';

/// Pantalla de Ajustes (`Screen / Settings`, nodo Figma `74:938`).
///
/// Gestiona el perfil del usuario, preferencias de entrenamiento, tema claro/oscuro,
/// controles de vista previa y confirmaciones de datos en memoria.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key, this.onReplay, this.onOpenHomePreview});

  /// Callback para volver a mostrar el recorrido de bienvenida.
  final VoidCallback? onReplay;

  /// Callback opcional cuando el usuario pulsa "Ver en Inicio" desde Vista previa.
  final VoidCallback? onOpenHomePreview;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  UserProfile get _currentProfile =>
      ref.read(profileProvider) ?? UserProfile.demo;

  void _commitProfile(UserProfile updated) {
    final notifier = ref.read(profileProvider.notifier);
    if (ref.read(profileProvider) == null) {
      notifier.setProfile(updated);
    } else {
      notifier.updateProfile(
        name: updated.name,
        avatar: updated.avatar,
        age: updated.age,
        heightCm: updated.heightCm,
        weightKg: updated.weightKg,
        targetWeightKg: updated.targetWeightKg,
        trainingDays: updated.trainingDays,
        membershipExpiry: updated.membershipExpiry,
      );
    }
  }

  double? _parseDecimal(String raw) =>
      double.tryParse(raw.replaceAll(',', '.').trim());

  String _formatRestMinutes(int seconds) {
    final safe = seconds < 0 ? 0 : seconds;
    final mins = (safe ~/ 60).toString().padLeft(2, '0');
    final rem = (safe % 60).toString().padLeft(2, '0');
    return '$mins:$rem min';
  }

  void _showFeedback(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _editName() async {
    final profile = _currentProfile;
    final result = await showQuickEditSettingModal(
      context,
      title: 'Editar Nombre',
      description: 'Este nombre aparecerá en tu saludo diario y tu perfil.',
      initialValue: profile.name,
      isNumeric: false,
      maxLength: 32,
      hintText: 'Tu nombre',
      validator: (value) =>
          value.trim().isEmpty ? 'Ingresa un nombre válido.' : null,
    );
    if (result == null || !mounted) return;
    _commitProfile(profile.copyWith(name: result.trim()));
  }

  Future<void> _editGender() async {
    final profile = _currentProfile;
    final selected = await showQuickSelectSettingModal<String>(
      context,
      title: 'Editar Sexo',
      description: 'Actualiza el avatar felino que te representa en Gains.',
      initialValue: profile.avatar,
      options: const [
        QuickSettingOption(
          value: 'Masculino',
          label: 'Masculino',
          subtitle: 'Avatar masculino',
        ),
        QuickSettingOption(
          value: 'Femenino',
          label: 'Femenino',
          subtitle: 'Avatar femenino',
        ),
      ],
    );
    if (selected == null || !mounted) return;
    _commitProfile(profile.copyWith(avatar: selected));
  }

  Future<void> _editAge() async {
    final profile = _currentProfile;
    final result = await showQuickEditSettingModal(
      context,
      title: 'Editar Edad',
      description: 'Se usa como referencia en tu perfil de entrenamiento.',
      initialValue: '${profile.age}',
      unitLabel: 'años',
      allowDecimal: false,
      maxLength: 3,
      validator: (value) {
        final parsed = int.tryParse(value);
        if (parsed == null || parsed < 10 || parsed > 100) {
          return 'Ingresa una edad entre 10 y 100 años.';
        }
        return null;
      },
    );
    if (result == null || !mounted) return;
    final age = int.parse(result);
    _commitProfile(profile.copyWith(age: age));
  }

  Future<void> _editHeight() async {
    final profile = _currentProfile;
    final result = await showQuickEditSettingModal(
      context,
      title: 'Editar Altura',
      description: 'Se guarda en centímetros dentro de tu perfil local.',
      initialValue: '${profile.heightCm}',
      unitLabel: 'cm',
      allowDecimal: false,
      maxLength: 3,
      validator: (value) {
        final parsed = int.tryParse(value);
        if (parsed == null || parsed < 100 || parsed > 250) {
          return 'Ingresa una altura entre 100 y 250 cm.';
        }
        return null;
      },
    );
    if (result == null || !mounted) return;
    final height = int.parse(result);
    _commitProfile(profile.copyWith(heightCm: height));
  }

  Future<void> _editWeight({required bool isTarget}) async {
    final profile = _currentProfile;
    final unit = ref.read(userSettingsProvider).weightUnit;
    final currentKg = isTarget ? profile.targetWeightKg : profile.weightKg;
    final minVal = unit == WeightUnit.kg ? 30.0 : 66.0;
    final maxVal = unit == WeightUnit.kg ? 250.0 : 550.0;

    final result = await showQuickEditSettingModal(
      context,
      title: isTarget ? 'Editar Peso Objetivo' : 'Editar Peso Actual',
      description: isTarget
          ? 'Actualiza la meta que verás en Inicio y en tu gráfica de progreso.'
          : 'Se actualizará tu perfil y la gráfica de tendencia de peso.',
      initialValue: formatWeightValue(
        currentKg,
        unit,
        decimals: 1,
        trimTrailingZero: false,
      ),
      unitLabel: unit.label.toUpperCase(),
      validator: (value) {
        final parsed = _parseDecimal(value);
        if (parsed == null || parsed < minVal || parsed > maxVal) {
          return 'Ingresa un valor entre ${minVal.round()} y ${maxVal.round()} ${unit.label}.';
        }
        return null;
      },
    );
    if (result == null || !mounted) return;
    final displayVal = _parseDecimal(result)!;
    final kg = double.parse(weightToKg(displayVal, unit).toStringAsFixed(1));
    if (isTarget) {
      _commitProfile(profile.copyWith(targetWeightKg: kg));
    } else {
      _commitProfile(profile.copyWith(weightKg: kg));
      ref
          .read(bodyWeightLogProvider.notifier)
          .addEntry(weightKg: kg, note: 'Actualizado desde Ajustes');
    }
  }

  Future<void> _editTrainingDays() async {
    final profile = _currentProfile;
    final result = await showQuickEditSettingModal(
      context,
      title: 'Días de Entrenamiento',
      description: 'Define tu meta semanal de asistencia al gimnasio.',
      initialValue: '${profile.trainingDays}',
      unitLabel: 'días',
      allowDecimal: false,
      maxLength: 1,
      presets: const [
        QuickSettingPreset(label: '3', value: '3'),
        QuickSettingPreset(label: '4', value: '4'),
        QuickSettingPreset(label: '5', value: '5'),
        QuickSettingPreset(label: '6', value: '6'),
      ],
      validator: (value) {
        final parsed = int.tryParse(value);
        if (parsed == null || parsed < 1 || parsed > 7) {
          return 'Elige entre 1 y 7 días por semana.';
        }
        return null;
      },
    );
    if (result == null || !mounted) return;
    _commitProfile(profile.copyWith(trainingDays: int.parse(result)));
  }

  Future<void> _editMembershipExpiry() async {
    final profile = _currentProfile;
    final result = await showQuickEditSettingModal(
      context,
      title: 'Venc. Mensualidad',
      description: 'Recordatorio visual de renovación de tu membresía.',
      initialValue: profile.membershipExpiry,
      isNumeric: false,
      maxLength: 12,
      hintText: '28 OCT',
      validator: (value) =>
          value.trim().isEmpty ? 'Ingresa una fecha corta.' : null,
    );
    if (result == null || !mounted) return;
    _commitProfile(
      profile.copyWith(membershipExpiry: result.trim().toUpperCase()),
    );
  }

  Future<void> _editRestTimer() async {
    final settings = ref.read(userSettingsProvider);
    final result = await showQuickEditSettingModal(
      context,
      title: 'Descanso por Defecto',
      description: 'Tiempo sugerido al iniciar una nueva rutina o ejercicio.',
      initialValue: '${settings.restTimerSeconds}',
      unitLabel: 'seg',
      allowDecimal: false,
      maxLength: 3,
      presets: const [
        QuickSettingPreset(label: '01:00', value: '60'),
        QuickSettingPreset(label: '01:30', value: '90'),
        QuickSettingPreset(label: '02:00', value: '120'),
        QuickSettingPreset(label: '03:00', value: '180'),
      ],
      validator: (value) {
        final parsed = int.tryParse(value);
        if (parsed == null || parsed < 0 || parsed > 600) {
          return 'Ingresa entre 0 y 600 segundos.';
        }
        return null;
      },
    );
    if (result == null || !mounted) return;
    ref
        .read(userSettingsProvider.notifier)
        .setRestTimerSeconds(int.parse(result));
  }

  Future<void> _editWeightUnit() async {
    final settings = ref.read(userSettingsProvider);
    final selected = await showQuickSelectSettingModal<WeightUnit>(
      context,
      title: 'Unidad de Carga',
      description:
          'Se actualizarán los pesos, volúmenes y récords mostrados en toda la app.',
      initialValue: settings.weightUnit,
      options: const [
        QuickSettingOption(
          value: WeightUnit.kg,
          label: 'Kilogramos',
          subtitle: 'Sistema métrico estándar',
          badge: 'KG',
        ),
        QuickSettingOption(
          value: WeightUnit.lb,
          label: 'Libras',
          subtitle: 'Sistema imperial (1 kg ≈ 2.2 lb)',
          badge: 'LB',
        ),
      ],
    );
    if (selected == null || !mounted) return;
    ref.read(userSettingsProvider.notifier).setWeightUnit(selected);
  }

  Future<void> _confirmReplayWelcome() async {
    final confirmed = await showGainsConfirmDialog(
      context,
      title: '¿Repetir la bienvenida?',
      message:
          'Volverás al recorrido inicial de Gains para revisar el onboarding.',
      confirmLabel: 'Repetir',
      variant: GainsConfirmVariant.primary,
    );
    if (!confirmed || !mounted) return;
    widget.onReplay?.call();
  }

  Future<void> _confirmClearHistory() async {
    final confirmed = await showGainsConfirmDialog(
      context,
      title: '¿Limpiar historial?',
      message:
          'Se eliminarán todas las sesiones guardadas en esta vista previa.',
      confirmLabel: 'Limpiar',
      variant: GainsConfirmVariant.danger,
    );
    if (!confirmed || !mounted) return;
    try {
      await ref.read(workoutHistoryProvider.notifier).clearHistory();
      if (mounted) _showFeedback('Historial limpiado');
    } catch (_) {
      if (mounted) _showFeedback('No se pudo limpiar el historial');
    }
  }

  Future<void> _confirmLoadDemoData() async {
    final confirmed = await showGainsConfirmDialog(
      context,
      title: '¿Cargar datos demo?',
      message:
          'Se añadirán ejemplos para explorar la app. Tus sesiones, pesajes y rutinas propias se conservarán. Las rutinas demo se restaurarán.',
      confirmLabel: 'Cargar',
      variant: GainsConfirmVariant.primary,
    );
    if (!confirmed || !mounted) return;
    try {
      await loadDemoDataset(ref);
    } catch (_) {
      if (mounted) _showFeedback('No se pudieron cargar los datos demo');
      return;
    }
    if (!mounted) return;
    ref.read(homePreviewProvider.notifier).state = HomePreview.populated;
    _showFeedback('Datos demo cargados');
  }

  Future<void> _confirmResetData() async {
    final confirmed = await showGainsConfirmDialog(
      context,
      title: '¿Restablecer datos?',
      message:
          'Se eliminarán rutinas, historial, pesajes y preferencias conservando tu perfil.',
      confirmLabel: 'Restablecer',
      variant: GainsConfirmVariant.danger,
    );
    if (!confirmed || !mounted) return;
    await resetAllData(ref, keepProfile: true);
    if (!mounted) return;
    ref.read(homePreviewProvider.notifier).state = HomePreview.populated;
    _showFeedback('Datos restablecidos');
  }

  void _selectHomePreview(HomePreview preview) {
    ref.read(homePreviewProvider.notifier).state = preview;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final profile = ref.watch(profileProvider) ?? UserProfile.demo;
    final settings = ref.watch(userSettingsProvider);
    final isDark = settings.themeMode == ThemeMode.dark;
    final homePreview = ref.watch(homePreviewProvider);
    final historyCount = ref.watch(workoutHistoryProvider).length;
    final top = math.max(24.0, 48 - MediaQuery.viewPaddingOf(context).top);

    return ListView(
      padding: EdgeInsets.fromLTRB(20, top, 20, 24),
      children: [
        Row(
          children: [
            SvgPicture.asset(
              'assets/figma/logo_home.svg',
              width: 40,
              height: 40,
              colorFilter: Theme.of(context).brightness == Brightness.dark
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
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ajustes',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'PERSONALIZA TU EXPERIENCIA',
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
        ),
        const SizedBox(height: 20),
        SettingsProfileHeaderCard(
          profile: profile,
          unit: settings.weightUnit,
          onTap: _editName,
        ),
        const SizedBox(height: 12),
        const SettingsSectionLabel('MI PERFIL'),
        const SizedBox(height: 12),
        SettingsCard(
          children: [
            SettingsRow(
              icon: HugeIcons.strokeRoundedUser03,
              label: 'Nombre',
              value: profile.name,
              onTap: _editName,
            ),
            SettingsRow(
              icon: profile.isFemaleAvatar
                  ? HugeIcons.strokeRoundedWoman
                  : HugeIcons.strokeRoundedMan,
              label: 'Sexo',
              value: profile.avatar,
              onTap: _editGender,
            ),
            SettingsRow(
              icon: HugeIcons.strokeRoundedCalendar04,
              label: 'Edad',
              value: '${profile.age} años',
              onTap: _editAge,
            ),
            SettingsRow(
              icon: HugeIcons.strokeRoundedRuler,
              label: 'Altura',
              value: '${profile.heightCm} cm',
              onTap: _editHeight,
            ),
            SettingsRow(
              icon: HugeIcons.strokeRoundedWeightScale,
              label: 'Peso Actual',
              value: formatWeight(
                profile.weightKg,
                settings.weightUnit,
                decimals: 1,
                trimTrailingZero: false,
              ).toUpperCase(),
              monoValue: true,
              onTap: () => _editWeight(isTarget: false),
            ),
            SettingsRow(
              icon: HugeIcons.strokeRoundedTarget02,
              label: 'Peso Objetivo',
              value: formatWeight(
                profile.targetWeightKg,
                settings.weightUnit,
                decimals: 1,
                trimTrailingZero: false,
              ).toUpperCase(),
              monoValue: true,
              onTap: () => _editWeight(isTarget: true),
            ),
            SettingsRow(
              icon: HugeIcons.strokeRoundedCalendar03,
              label: 'Días de Entrenamiento',
              value:
                  '${profile.trainingDays} ${profile.trainingDays == 1 ? 'día' : 'días'}',
              onTap: _editTrainingDays,
            ),
            SettingsRow(
              icon: HugeIcons.strokeRoundedCreditCard,
              label: 'Venc. Mensualidad',
              value: profile.membershipExpiry,
              onTap: _editMembershipExpiry,
            ),
          ],
        ),
        const SizedBox(height: 12),
        const SettingsSectionLabel('ENTRENAMIENTO'),
        const SizedBox(height: 12),
        SettingsCard(
          children: [
            SettingsRow(
              icon: HugeIcons.strokeRoundedTimerOff,
              label: 'Descanso por Defecto',
              value: _formatRestMinutes(settings.restTimerSeconds),
              onTap: _editRestTimer,
            ),
            SettingsRow(
              icon: HugeIcons.strokeRoundedWeight,
              label: 'Unidad de Carga',
              value: settings.weightUnit.label.toUpperCase(),
              onTap: _editWeightUnit,
            ),
            SettingsRow(
              icon: HugeIcons.strokeRoundedPlayCircle02,
              label: 'Auto-iniciar descanso',
              showChevron: false,
              onTap: () => ref
                  .read(userSettingsProvider.notifier)
                  .setAutoStartRest(!settings.autoStartRest),
              trailing: SettingsToggleSwitch(
                value: settings.autoStartRest,
                label: 'Auto-iniciar descanso',
                onChanged: (value) => ref
                    .read(userSettingsProvider.notifier)
                    .setAutoStartRest(value),
              ),
            ),
            SettingsRow(
              icon: HugeIcons.strokeRoundedSmartPhone01,
              label: 'Vibración háptica',
              showChevron: false,
              onTap: () => ref
                  .read(userSettingsProvider.notifier)
                  .setHapticFeedback(!settings.hapticFeedback),
              trailing: SettingsToggleSwitch(
                value: settings.hapticFeedback,
                label: 'Vibración háptica',
                onChanged: (value) => ref
                    .read(userSettingsProvider.notifier)
                    .setHapticFeedback(value),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const SettingsSectionLabel('GENERAL'),
        const SizedBox(height: 12),
        SettingsCard(
          children: [
            SettingsRow(
              icon: HugeIcons.strokeRoundedBrushCleaning,
              label: 'Temas',
              showChevron: false,
              onTap: () => ref
                  .read(userSettingsProvider.notifier)
                  .setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark),
              trailing: SettingsThemeSwitch(
                isDark: isDark,
                onChanged: (dark) => ref
                    .read(userSettingsProvider.notifier)
                    .setThemeMode(dark ? ThemeMode.dark : ThemeMode.light),
              ),
            ),
            SettingsRow(
              icon: HugeIcons.strokeRoundedLanguages,
              label: 'Idioma',
              value: 'Español',
              onTap: () => showSettingsInfoModal(
                context,
                title: 'Idioma',
                description:
                    'Gains está disponible actualmente únicamente en español durante esta vista previa.',
                icon: HugeIcons.strokeRoundedLanguages,
                highlight: 'Español (ES)',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const SettingsSectionLabel('VISTA PREVIA'),
        const SizedBox(height: 12),
        SettingsCard(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Estado de Inicio',
                          style: TextStyle(
                            fontSize: 16,
                            height: 22 / 16,
                            fontWeight: FontWeight.w500,
                            color: p.text,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          if (widget.onOpenHomePreview != null) {
                            widget.onOpenHomePreview!();
                          } else {
                            ref.read(selectedTabProvider.notifier).state = 0;
                          }
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text('Ver Inicio'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final state in HomePreview.values)
                        _PreviewStateChip(
                          label: switch (state) {
                            HomePreview.populated => 'Con rutinas',
                            HomePreview.empty => 'Sin rutinas',
                            HomePreview.workoutMinimized =>
                              'Entreno minimizado',
                          },
                          selected: homePreview == state,
                          onTap: () => _selectHomePreview(state),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            SettingsRow(
              icon: HugeIcons.strokeRoundedDatabaseAdd,
              label: 'Cargar datos demo',
              onTap: _confirmLoadDemoData,
            ),
            SettingsRow(
              icon: HugeIcons.strokeRoundedEye,
              label: 'Datos vacíos',
              showChevron: false,
              onTap: () => ref
                  .read(userSettingsProvider.notifier)
                  .togglePreviewEmptyData(),
              trailing: SettingsToggleSwitch(
                value: settings.previewEmptyData,
                label: 'Datos vacíos en Progreso e Historial',
                onChanged: (value) => ref
                    .read(userSettingsProvider.notifier)
                    .setPreviewEmptyData(value),
              ),
            ),
            SettingsRow(
              icon: HugeIcons.strokeRoundedRotateCcw,
              label: 'Volver a ver la bienvenida',
              onTap: _confirmReplayWelcome,
            ),
          ],
        ),
        const SizedBox(height: 12),
        const SettingsSectionLabel('PROYECTO'),
        const SizedBox(height: 12),
        SettingsCard(
          children: [
            SettingsRow(
              icon: HugeIcons.strokeRoundedGithub,
              label: 'Github',
              onTap: () => showSettingsInfoModal(
                context,
                title: 'Proyecto Gains',
                description:
                    'Aplicación construida con Flutter, Riverpod y persistencia local con Drift.',
                icon: HugeIcons.strokeRoundedGithub,
                highlight: 'Modo local · Offline',
              ),
            ),
            SettingsRow(
              icon: HugeIcons.strokeRoundedDelete02,
              label: 'Limpiar historial',
              value:
                  '$historyCount ${historyCount == 1 ? 'sesión' : 'sesiones'}',
              onTap: _confirmClearHistory,
            ),
            SettingsRow(
              icon: HugeIcons.strokeRoundedTrash,
              label: 'Restablecer Datos',
              isDanger: true,
              onTap: _confirmResetData,
            ),
          ],
        ),
      ],
    );
  }
}

class _PreviewStateChip extends StatelessWidget {
  const _PreviewStateChip({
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
      color: selected ? p.primary.withValues(alpha: .12) : p.elevated,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            border: Border.all(color: selected ? p.primary : p.border),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              height: 16 / 12,
              fontWeight: FontWeight.w600,
              color: selected ? p.primary : p.secondary,
            ),
          ),
        ),
      ),
    );
  }
}
