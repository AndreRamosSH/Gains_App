import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import 'gains_theme.dart';

/// Variantes visuales del diálogo de confirmación compartido de Gains.
enum GainsConfirmVariant { primary, danger }

Color _resolveDangerColor(Brightness brightness) =>
    brightness == Brightness.dark
    ? const Color(0xfff87171)
    : const Color(0xffdc2626);

/// Muestra un diálogo de confirmación estilizado con los tokens de Gains.
///
/// Sigue la estructura de `Modal / ConfirmDialog — Danger (278:870)` y
/// `Modal / ConfirmDialog — Primary (278:883)` (máximo 340 px de ancho,
/// centrado y compatible con modo claro y oscuro).
Future<bool> showGainsConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirmar',
  String cancelLabel = 'Cancelar',
  GainsConfirmVariant variant = GainsConfirmVariant.primary,
  List<List<dynamic>>? icon,
  Key? dialogKey,
  bool barrierDismissible = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (dialogContext) => _GainsConfirmDialog(
      dialogKey: dialogKey,
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      variant: variant,
      icon: icon,
    ),
  );
  return result ?? false;
}

class _GainsConfirmDialog extends StatelessWidget {
  const _GainsConfirmDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.variant,
    this.dialogKey,
    this.icon,
  });

  final Key? dialogKey;
  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final GainsConfirmVariant variant;
  final List<List<dynamic>>? icon;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final isDanger = variant == GainsConfirmVariant.danger;
    final dangerColor = _resolveDangerColor(brightness);
    final accent = isDanger ? dangerColor : p.primary;
    final badgeBg = accent.withValues(alpha: isDark ? .16 : .12);
    final confirmForeground = isDanger && isDark
        ? const Color(0xff0f172a)
        : Colors.white;
    final resolvedIcon =
        icon ??
        (isDanger
            ? HugeIcons.strokeRoundedAlert02
            : HugeIcons.strokeRoundedInformationCircle);

    return Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        namesRoute: true,
        label: title,
        child: ConstrainedBox(
          key: dialogKey,
          constraints: const BoxConstraints(maxWidth: 340),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: p.border),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x330f172a),
                  blurRadius: 32,
                  spreadRadius: -8,
                  offset: Offset(0, 16),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: HugeIcon(
                      icon: resolvedIcon,
                      color: accent,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 8),
                Semantics(
                  container: true,
                  child: Text(
                    message,
                    style: TextStyle(
                      fontSize: 15,
                      height: 20 / 15,
                      color: p.secondary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _DialogButton(
                        label: cancelLabel,
                        background: p.elevated,
                        foreground: p.text,
                        borderColor: p.border,
                        onTap: () => Navigator.of(context).pop(false),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _DialogButton(
                        label: confirmLabel,
                        background: accent,
                        foreground: confirmForeground,
                        onTap: () => Navigator.of(context).pop(true),
                      ),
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

class _DialogButton extends StatelessWidget {
  const _DialogButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
    this.borderColor,
  });

  final String label;
  final Color background;
  final Color foreground;
  final Color? borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: background,
    borderRadius: BorderRadius.circular(12),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: borderColor == null ? null : Border.all(color: borderColor!),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: 16,
            height: 22 / 16,
            fontWeight: FontWeight.w600,
            color: foreground,
          ),
        ),
      ),
    ),
  );
}

/// Estado vacío reutilizable para pantallas de Progreso, Historial o Ajustes.
///
/// Sigue `Component / EmptyState (274:938)` con icono en caja 64×64 (r16) o
/// avatar gato opcional (`showCatAvatar: true`).
class GainsEmptyState extends StatelessWidget {
  const GainsEmptyState({
    super.key,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
    this.actionIcon,
    this.showCatAvatar = false,
    this.femaleAvatar = false,
    this.catAsset,
    this.icon,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
  });

  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final List<List<dynamic>>? actionIcon;
  final bool showCatAvatar;
  final bool femaleAvatar;
  final String? catAsset;
  final List<List<dynamic>>? icon;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final useCat = showCatAvatar || catAsset != null;
    final resolvedAsset =
        catAsset ??
        'assets/figma/cat_${femaleAvatar ? 'female' : 'male'}_ready.png';

    return Center(
      child: Padding(
        padding: padding,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (useCat)
                Image.asset(
                  resolvedAsset,
                  width: 104,
                  height: 104,
                  fit: BoxFit.contain,
                )
              else if (icon != null)
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: p.elevated,
                    border: Border.all(color: p.border),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: HugeIcon(icon: icon!, size: 28, color: p.secondary),
                  ),
                ),
              if (useCat || icon != null) const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 20 / 15,
                  color: p.secondary,
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: onAction,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (actionIcon != null) ...[
                        HugeIcon(
                          icon: actionIcon!,
                          size: 20,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          actionLabel!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
