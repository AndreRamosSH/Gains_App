import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../design_system/gains_theme.dart';
import '../../profile/domain/user_profile.dart';

/// Color de énfasis para acciones destructivas (alineado con Figma `278:870`).
const kSettingsDangerColor = Color(0xffdc2626);
const kSettingsDangerSoftBg = Color(0x1fdc2626);

/// Etiqueta de sección en Ajustes (p. ej. `MI PERFIL`, `ENTRENAMIENTO`).
class SettingsSectionLabel extends StatelessWidget {
  const SettingsSectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        height: 14 / 12,
        letterSpacing: 0.6,
        fontWeight: FontWeight.w600,
        color: p.secondary,
      ),
    );
  }
}

/// Tarjeta agrupada de filas de configuración (`_Card_*` de Figma `74:938`).
class SettingsCard extends StatelessWidget {
  const SettingsCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: p.card,
        border: Border.all(color: p.border),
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
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: p.border),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Fila reutilizable `Controls / SettingsRow` de Figma `74:938`.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.monoValue = false,
    this.trailing,
    this.showChevron = true,
    this.isDanger = false,
    this.onTap,
  });

  final List<List<dynamic>> icon;
  final String label;
  final String? value;
  final bool monoValue;
  final Widget? trailing;
  final bool showChevron;
  final bool isDanger;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final iconBg = isDanger ? kSettingsDangerSoftBg : p.elevated;
    final iconColor = isDanger ? kSettingsDangerColor : p.text;

    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: HugeIcon(icon: icon, size: 18, color: iconColor),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                height: 22 / 16,
                fontWeight: FontWeight.w500,
                color: isDanger ? kSettingsDangerColor : p.text,
              ),
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 12),
            trailing!,
          ] else ...[
            if (value != null) ...[
              const SizedBox(width: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 132),
                child: Text(
                  value!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: monoValue
                      ? TextStyle(
                          fontFamily: 'Space Mono',
                          fontSize: 16,
                          height: 22 / 16,
                          fontWeight: FontWeight.w700,
                          color: p.secondary,
                        )
                      : TextStyle(
                          fontSize: 14,
                          height: 18 / 14,
                          color: p.secondary,
                        ),
                ),
              ),
            ],
            if (showChevron) ...[
              SizedBox(width: value != null ? 8 : 12),
              HugeIcon(
                icon: HugeIcons.strokeRoundedArrowRight01,
                size: 16,
                color: p.secondary,
              ),
            ],
          ],
        ],
      ),
    );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, child: content),
    );
  }
}

/// Tarjeta superior de perfil (`_Profile_Header_Card`, nodo `340:1621`).
class SettingsProfileHeaderCard extends StatelessWidget {
  const SettingsProfileHeaderCard({
    super.key,
    required this.profile,
    required this.unit,
    this.onTap,
  });

  final UserProfile profile;
  final WeightUnit unit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final avatarBorder = isDark ? p.border : const Color(0xffcbd5e1);
    final daysUnit = profile.trainingDays == 1 ? 'DÍA/SEM' : 'DÍAS/SEM';
    final goalText =
        'META ${formatWeight(profile.targetWeightKg, unit, decimals: 1, trimTrailingZero: false).toUpperCase()} · ${profile.trainingDays} $daysUnit';
    final displayName = profile.name.trim().isEmpty
        ? 'Tu perfil'
        : profile.name;

    return Material(
      color: p.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
          decoration: BoxDecoration(
            border: Border.all(color: p.border),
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
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: p.input,
                  border: Border.all(color: avatarBorder, width: 1.5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Image.asset(profile.portraitAsset, fit: BoxFit.cover),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        height: 24 / 18,
                        fontWeight: FontWeight.w700,
                        color: p.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${profile.avatar} · ${profile.age} años · ${profile.heightCm} cm',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        height: 16 / 12,
                        color: p.secondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: p.primary.withValues(alpha: .12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        goalText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Space Mono',
                          fontSize: 10,
                          height: 14 / 10,
                          fontWeight: FontWeight.w700,
                          color: p.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              HugeIcon(
                icon: HugeIcons.strokeRoundedArrowRight01,
                size: 18,
                color: p.secondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Switch `Controls / ThemeSwitch` (nodo `318:1208`) para Claro/Oscuro.
class SettingsThemeSwitch extends StatelessWidget {
  const SettingsThemeSwitch({
    super.key,
    required this.isDark,
    required this.onChanged,
  });

  final bool isDark;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    return Semantics(
      toggled: isDark,
      button: true,
      label: 'Modo oscuro',
      child: GestureDetector(
        onTap: () => onChanged(!isDark),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          width: 52,
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: p.elevated,
            border: Border.all(color: p.border),
            borderRadius: BorderRadius.circular(999),
          ),
          alignment: isDark ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(10),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x140f172a),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: HugeIcon(
                icon: isDark
                    ? HugeIcons.strokeRoundedMoon02
                    : HugeIcons.strokeRoundedSun03,
                size: 14,
                color: isDark ? p.primary : p.gold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Interruptor compacto coherente con la paleta de Gains para preferencias booleanas.
class SettingsToggleSwitch extends StatelessWidget {
  const SettingsToggleSwitch({
    super.key,
    required this.value,
    required this.label,
    required this.onChanged,
  });

  final bool value;
  final String label;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    return Semantics(
      toggled: value,
      button: true,
      label: label,
      child: Switch.adaptive(
        value: value,
        onChanged: onChanged,
        activeTrackColor: p.primary,
        activeThumbColor: Colors.white,
        inactiveTrackColor: p.elevated,
        inactiveThumbColor: p.muted,
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? p.primary : p.border,
        ),
      ),
    );
  }
}
