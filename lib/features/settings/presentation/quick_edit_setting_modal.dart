import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../design_system/gains_theme.dart';

/// Opción seleccionable dentro de [showQuickSelectSettingModal].
class QuickSettingOption<T> {
  const QuickSettingOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.badge,
  });

  final T value;
  final String label;
  final String? subtitle;
  final String? badge;
}

/// Preset rápido (p. ej. `01:00`, `01:30`, `02:00`) para [showQuickEditSettingModal].
class QuickSettingPreset {
  const QuickSettingPreset({required this.label, required this.value});

  final String label;
  final String value;
}

/// Muestra el modal `Modal / QuickEditSetting (278:855)` para editar un valor.
///
/// Se adapta automáticamente en Flutter Web: bottom sheet en pantallas angostas
/// y diálogo centrado de ancho máximo 420 px en escritorio.
Future<String?> showQuickEditSettingModal(
  BuildContext context, {
  required String title,
  required String description,
  required String initialValue,
  String? unitLabel,
  String? hintText,
  String saveLabel = 'Guardar',
  bool isNumeric = true,
  bool allowDecimal = true,
  int? maxLength,
  TextInputType? keyboardType,
  List<TextInputFormatter>? inputFormatters,
  String? Function(String value)? validator,
  List<QuickSettingPreset> presets = const [],
  Key? modalKey,
}) => _showAdaptiveQuickModal<String>(
  context,
  builder: (modalContext, isDialog) => _QuickEditSettingSheet(
    key: modalKey,
    title: title,
    description: description,
    initialValue: initialValue,
    unitLabel: unitLabel,
    hintText: hintText,
    saveLabel: saveLabel,
    isNumeric: isNumeric,
    allowDecimal: allowDecimal,
    maxLength: maxLength,
    keyboardType: keyboardType,
    inputFormatters: inputFormatters,
    validator: validator,
    presets: presets,
    isDialog: isDialog,
  ),
);

/// Muestra una variante de selección de opciones dentro del mismo cascarón
/// visual de `Modal / QuickEditSetting (278:855)`.
Future<T?> showQuickSelectSettingModal<T>(
  BuildContext context, {
  required String title,
  required String description,
  required T initialValue,
  required List<QuickSettingOption<T>> options,
  String saveLabel = 'Guardar',
  Key? modalKey,
}) => _showAdaptiveQuickModal<T>(
  context,
  builder: (modalContext, isDialog) => _QuickSelectSettingSheet<T>(
    key: modalKey,
    title: title,
    description: description,
    initialValue: initialValue,
    options: options,
    saveLabel: saveLabel,
    isDialog: isDialog,
  ),
);

/// Muestra un sheet/diálogo informativo compacto alineado al diseño de Gains.
Future<void> showSettingsInfoModal(
  BuildContext context, {
  required String title,
  required String description,
  required List<List<dynamic>> icon,
  String? highlight,
  String closeLabel = 'Entendido',
}) => _showAdaptiveQuickModal<void>(
  context,
  builder: (modalContext, isDialog) => _SettingsInfoSheet(
    title: title,
    description: description,
    icon: icon,
    highlight: highlight,
    closeLabel: closeLabel,
    isDialog: isDialog,
  ),
);

Future<T?> _showAdaptiveQuickModal<T>(
  BuildContext context, {
  required Widget Function(BuildContext context, bool isDialog) builder,
}) {
  final isWide = MediaQuery.sizeOf(context).width >= 600;
  if (isWide) {
    return showDialog<T>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: .45),
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: builder(dialogContext, true),
        ),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: .45),
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: builder(sheetContext, false),
        ),
      ),
    ),
  );
}

class _QuickModalShell extends StatelessWidget {
  const _QuickModalShell({
    required this.title,
    required this.description,
    required this.isDialog,
    required this.child,
  });

  final String title;
  final String description;
  final bool isDialog;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final handleColor = isDark ? p.muted : const Color(0xffcbd5e1);
    final bottomInset = isDialog
        ? 0.0
        : MediaQuery.viewPaddingOf(context).bottom;

    return Material(
      color: Colors.transparent,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(20, isDialog ? 20 : 0, 20, 24 + bottomInset),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: isDialog
              ? BorderRadius.circular(24)
              : const BorderRadius.vertical(top: Radius.circular(24)),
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isDialog)
                Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 2),
                  child: Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: handleColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
              if (!isDialog) const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Tooltip(
                    message: 'Cerrar',
                    child: Material(
                      color: p.elevated,
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            border: Border.all(color: p.border),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: HugeIcon(
                              icon: HugeIcons.strokeRoundedCancel01,
                              size: 18,
                              color: p.text,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                description,
                style: TextStyle(
                  fontSize: 14,
                  height: 18 / 14,
                  color: p.secondary,
                ),
              ),
              const SizedBox(height: 18),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickEditSettingSheet extends StatefulWidget {
  const _QuickEditSettingSheet({
    super.key,
    required this.title,
    required this.description,
    required this.initialValue,
    required this.saveLabel,
    required this.isNumeric,
    required this.allowDecimal,
    required this.presets,
    required this.isDialog,
    this.unitLabel,
    this.hintText,
    this.maxLength,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
  });

  final String title;
  final String description;
  final String initialValue;
  final String? unitLabel;
  final String? hintText;
  final String saveLabel;
  final bool isNumeric;
  final bool allowDecimal;
  final int? maxLength;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String value)? validator;
  final List<QuickSettingPreset> presets;
  final bool isDialog;

  @override
  State<_QuickEditSettingSheet> createState() => _QuickEditSettingSheetState();
}

class _QuickEditSettingSheetState extends State<_QuickEditSettingSheet> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _focusNode = FocusNode()..addListener(() => setState(() {}));
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _controller.text.length,
    );
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final raw = _controller.text.trim();
    final validationError = widget.validator?.call(raw);
    if (validationError != null) {
      setState(() => _error = validationError);
      return;
    }
    Navigator.of(context).pop(raw);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final idleBorder = isDark ? p.border : const Color(0xffcbd5e1);
    final borderColor = _error != null
        ? const Color(0xffdc2626)
        : (_focusNode.hasFocus ? p.primary : idleBorder);

    return _QuickModalShell(
      title: widget.title,
      description: widget.description,
      isDialog: widget.isDialog,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: p.input,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderColor, width: 1.5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    autofocus: true,
                    maxLength: widget.maxLength,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    onChanged: (_) {
                      if (_error != null) setState(() => _error = null);
                    },
                    keyboardType:
                        widget.keyboardType ??
                        (widget.isNumeric
                            ? TextInputType.numberWithOptions(
                                decimal: widget.allowDecimal,
                              )
                            : TextInputType.text),
                    inputFormatters:
                        widget.inputFormatters ??
                        (widget.isNumeric
                            ? [
                                FilteringTextInputFormatter.allow(
                                  widget.allowDecimal
                                      ? RegExp(r'[0-9.,]')
                                      : RegExp(r'[0-9]'),
                                ),
                              ]
                            : null),
                    style: TextStyle(
                      fontFamily: widget.isNumeric ? 'Space Mono' : 'DM Sans',
                      fontSize: widget.isNumeric ? 22 : 18,
                      height: widget.isNumeric ? 28 / 22 : 24 / 18,
                      fontWeight: widget.isNumeric
                          ? FontWeight.w700
                          : FontWeight.w600,
                      color: p.text,
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      isCollapsed: true,
                      counterText: '',
                      hintText: widget.hintText,
                      hintStyle: TextStyle(
                        color: p.muted,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ),
                if (widget.unitLabel != null &&
                    widget.unitLabel!.isNotEmpty) ...[
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: p.elevated,
                      border: Border.all(color: p.border),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      widget.unitLabel!.toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        height: 14 / 12,
                        letterSpacing: 0.6,
                        fontWeight: FontWeight.w600,
                        color: p.secondary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xffdc2626),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if (widget.presets.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final preset in widget.presets)
                  _PresetChip(
                    label: preset.label,
                    selected: _controller.text.trim() == preset.value,
                    onTap: () {
                      setState(() {
                        _controller.text = preset.value;
                        _controller.selection = TextSelection.collapsed(
                          offset: preset.value.length,
                        );
                        _error = null;
                      });
                    },
                  ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: _submit,
              child: Text(widget.saveLabel),
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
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
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(color: selected ? p.primary : p.border),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Space Mono',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: selected ? p.primary : p.secondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickSelectSettingSheet<T> extends StatefulWidget {
  const _QuickSelectSettingSheet({
    super.key,
    required this.title,
    required this.description,
    required this.initialValue,
    required this.options,
    required this.saveLabel,
    required this.isDialog,
  });

  final String title;
  final String description;
  final T initialValue;
  final List<QuickSettingOption<T>> options;
  final String saveLabel;
  final bool isDialog;

  @override
  State<_QuickSelectSettingSheet<T>> createState() =>
      _QuickSelectSettingSheetState<T>();
}

class _QuickSelectSettingSheetState<T>
    extends State<_QuickSelectSettingSheet<T>> {
  late T _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) => _QuickModalShell(
      title: widget.title,
      description: widget.description,
      isDialog: widget.isDialog,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < widget.options.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            _SelectOptionTile(
              option: widget.options[i],
              selected: widget.options[i].value == _selected,
              onTap: () => setState(() => _selected = widget.options[i].value),
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(_selected),
              child: Text(widget.saveLabel),
            ),
          ),
        ],
      ),
    );
}

class _SelectOptionTile<T> extends StatelessWidget {
  const _SelectOptionTile({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final QuickSettingOption<T> option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    return Material(
      color: selected ? p.primary.withValues(alpha: .10) : p.input,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? p.primary : p.border,
              width: selected ? 1.5 : 1,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.label,
                      style: TextStyle(
                        fontSize: 16,
                        height: 22 / 16,
                        fontWeight: FontWeight.w600,
                        color: p.text,
                      ),
                    ),
                    if (option.subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        option.subtitle!,
                        style: TextStyle(
                          fontSize: 13,
                          height: 17 / 13,
                          color: p.secondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (option.badge != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: p.elevated,
                    border: Border.all(color: p.border),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    option.badge!,
                    style: TextStyle(
                      fontFamily: 'Space Mono',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: selected ? p.primary : p.secondary,
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 10),
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: selected ? p.primary : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? p.primary : p.muted,
                    width: 1.5,
                  ),
                ),
                child: selected
                    ? const Center(
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedTick01,
                          size: 13,
                          color: Colors.white,
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsInfoSheet extends StatelessWidget {
  const _SettingsInfoSheet({
    required this.title,
    required this.description,
    required this.icon,
    required this.closeLabel,
    required this.isDialog,
    this.highlight,
  });

  final String title;
  final String description;
  final List<List<dynamic>> icon;
  final String? highlight;
  final String closeLabel;
  final bool isDialog;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    return _QuickModalShell(
      title: title,
      description: description,
      isDialog: isDialog,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.elevated,
              border: Border.all(color: p.border),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                HugeIcon(icon: icon, size: 22, color: p.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    highlight ?? 'Disponible en la vista previa local.',
                    style: TextStyle(
                      fontFamily: highlight != null ? 'Space Mono' : 'DM Sans',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: p.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(closeLabel),
            ),
          ),
        ],
      ),
    );
  }
}
