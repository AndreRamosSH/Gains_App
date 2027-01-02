import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../design_system/gains_dialogs.dart';
import '../../../design_system/gains_theme.dart';
import '../../history/data/history_store.dart';
import '../../profile/data/profile_store.dart';
import '../../profile/domain/user_profile.dart';
import 'progress_charts.dart';
import 'progress_helpers.dart';

/// Pantalla de detalle de Peso Corporal (Figma `318:1557`).
class BodyWeightStatsScreen extends ConsumerWidget {
  const BodyWeightStatsScreen({super.key});

  Future<void> _showLogWeightSheet(
    BuildContext context,
    WidgetRef ref, {
    required double currentKg,
    required WeightUnit unit,
  }) async {
    final savedKg = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _LogWeightSheet(
        initialKg: currentKg,
        unit: unit,
      ),
    );
    if (savedKg == null || !context.mounted) return;
    ref.read(bodyWeightLogProvider.notifier).addEntry(weightKg: savedKg);
    if (ref.read(profileProvider) != null) {
      ref.read(profileProvider.notifier).updateProfile(weightKg: savedKg);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Peso registrado: ${formatWeight(savedKg, unit, decimals: 1, trimTrailingZero: false)}',
        ),
      ),
    );
  }

  Future<void> _confirmDeleteEntry(
    BuildContext context,
    WidgetRef ref,
    BodyWeightEntry entry,
    WeightUnit unit,
  ) async {
    final formattedWeight = formatWeight(
      entry.weightKg,
      unit,
      decimals: 1,
      trimTrailingZero: false,
    );
    final confirmed = await showGainsConfirmDialog(
      context,
      dialogKey: const ValueKey('delete-weight-confirm-dialog'),
      title: 'Eliminar pesaje',
      message:
          'Se eliminará el registro de $formattedWeight (${formatDayShortDate(entry.date)}). Esta acción no se puede deshacer.',
      confirmLabel: 'Eliminar',
      cancelLabel: 'Cancelar',
      variant: GainsConfirmVariant.danger,
    );
    if (!confirmed || !context.mounted) return;
    await ref.read(bodyWeightLogProvider.notifier).removeEntry(entry.id);
    if (!context.mounted) return;
    final remaining = ref.read(bodyWeightLogProvider);
    if (remaining.isNotEmpty && ref.read(profileProvider) != null) {
      await ref
          .read(profileProvider.notifier)
          .updateProfile(weightKg: remaining.first.weightKg);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.gains;
    final profile = ref.watch(profileProvider) ?? UserProfile.empty;
    final weightLog = ref.watch(visibleBodyWeightLogProvider);
    final unit = ref.watch(userSettingsProvider.select((s) => s.weightUnit));
    final summary = computeBodyWeightSummary(weightLog, profile: profile);
    final paceImproving = isWeightDeltaImproving(
      deltaKg: summary.weeklyPaceKg,
      referenceKg: summary.startKg,
      targetKg: summary.targetKg,
    );

    final ascValues = [...weightLog]
      ..sort((a, b) => a.date.compareTo(b.date));
    final chartValues = ascValues.isEmpty
        ? <double>[profile.weightKg]
        : ascValues.map((e) => e.weightKg).toList(growable: false);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 393),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
              children: [
                const ProgressAppBar(title: 'Peso Corporal'),
                const SizedBox(height: 16),
                ProgressCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _MetricColumn(
                              label: 'ACTUAL',
                              value: formatWeight(
                                summary.currentKg,
                                unit,
                                decimals: 1,
                                trimTrailingZero: false,
                              ),
                              valueColor: p.text,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MetricColumn(
                              label: 'META',
                              value: formatWeight(
                                summary.targetKg,
                                unit,
                                decimals: 1,
                                trimTrailingZero: false,
                              ),
                              valueColor: p.text,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MetricColumn(
                              label: 'RITMO',
                              value:
                                  '${formatSignedWeight(summary.weeklyPaceKg, unit)}/sem',
                              valueColor: paceImproving
                                  ? p.success
                                  : p.secondary,
                              alignEnd: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ProgressGoalBar(fraction: summary.progress, height: 10),
                      const SizedBox(height: 10),
                      Text(
                        summary.goalReached
                            ? '¡Meta alcanzada! Mantén tu constancia.'
                            : 'Faltan ${formatWeight(summary.remainingKg, unit, decimals: 1, trimTrailingZero: false)} para tu meta · Progreso constante',
                        style: TextStyle(
                          fontSize: 14,
                          height: 18 / 14,
                          color: p.secondary,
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
                        'Evolución vs. Meta (${formatWeight(summary.targetKg, unit, decimals: 1, trimTrailingZero: false)})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      BodyWeightGoalChart(
                        valuesKg: chartValues,
                        targetKg: summary.targetKg,
                        unit: unit,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 50,
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _showLogWeightSheet(
                      context,
                      ref,
                      currentKg: summary.currentKg,
                      unit: unit,
                    ),
                    icon: const HugeIcon(
                      icon: HugeIcons.strokeRoundedPlusSign,
                      size: 18,
                      color: Colors.white,
                    ),
                    label: const Text('Registrar peso hoy'),
                  ),
                ),
                const SizedBox(height: 16),
                ProgressCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Registros recientes',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      if (weightLog.isEmpty)
                        Text(
                          'Aún no hay pesajes registrados. Usa el botón de arriba para agregar el primero.',
                          style: TextStyle(
                            fontSize: 14,
                            height: 18 / 14,
                            color: p.secondary,
                          ),
                        )
                      else
                        for (var i = 0; i < weightLog.length; i++) ...[
                          _WeightLogRow(
                            entry: weightLog[i],
                            previous: i + 1 < weightLog.length
                                ? weightLog[i + 1]
                                : null,
                            targetKg: summary.targetKg,
                            unit: unit,
                            onDelete: () => _confirmDeleteEntry(
                              context,
                              ref,
                              weightLog[i],
                              unit,
                            ),
                          ),
                          if (i < weightLog.length - 1)
                            Divider(height: 1, color: p.border),
                        ],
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

class _MetricColumn extends StatelessWidget {
  const _MetricColumn({
    required this.label,
    required this.value,
    required this.valueColor,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final Color valueColor;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            height: 14 / 11,
            letterSpacing: .6,
            fontWeight: FontWeight.w600,
            color: p.secondary,
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              fontFamily: 'Space Mono',
              fontSize: 15,
              height: 22 / 15,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _WeightLogRow extends StatelessWidget {
  const _WeightLogRow({
    required this.entry,
    required this.previous,
    required this.targetKg,
    required this.unit,
    this.onDelete,
  });

  final BodyWeightEntry entry;
  final BodyWeightEntry? previous;
  final double targetKg;
  final WeightUnit unit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dangerColor = isDark
        ? const Color(0xfff87171)
        : const Color(0xffdc2626);
    final deltaKg = previous == null ? null : entry.weightKg - previous!.weightKg;
    final improving = deltaKg == null
        ? false
        : isWeightDeltaImproving(
            deltaKg: deltaKg,
            referenceKg: previous!.weightKg,
            targetKg: targetKg,
          );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatDayShortDate(entry.date),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    height: 18 / 14,
                    color: p.secondary,
                  ),
                ),
                if (entry.note != null && entry.note!.trim().isNotEmpty)
                  Text(
                    entry.note!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 15 / 12,
                      color: progressMutedColor(context),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatWeight(
              entry.weightKg,
              unit,
              decimals: 1,
              trimTrailingZero: false,
            ),
            style: TextStyle(
              fontFamily: 'Space Mono',
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: p.text,
            ),
          ),
          if (deltaKg != null) ...[
            const SizedBox(width: 8),
            Text(
              formatSignedWeight(deltaKg, unit),
              style: TextStyle(
                fontFamily: 'Space Mono',
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: improving ? p.success : p.secondary,
              ),
            ),
          ],
          if (onDelete != null) ...[
            const SizedBox(width: 6),
            Tooltip(
              message: 'Eliminar pesaje',
              child: InkWell(
                key: Key('delete_weight_${entry.id}'),
                onTap: onDelete,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedDelete02,
                    size: 16,
                    color: dangerColor,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LogWeightSheet extends StatefulWidget {
  const _LogWeightSheet({
    required this.initialKg,
    required this.unit,
  });

  final double initialKg;
  final WeightUnit unit;

  @override
  State<_LogWeightSheet> createState() => _LogWeightSheetState();
}

class _LogWeightSheetState extends State<_LogWeightSheet> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: formatWeightValue(
        widget.initialKg,
        widget.unit,
        decimals: 1,
        trimTrailingZero: false,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final parsed = double.tryParse(_controller.text.trim().replaceAll(',', '.'));
    if (parsed == null || !parsed.isFinite || parsed <= 0) {
      setState(() => _error = 'Ingresa un peso válido mayor que 0.');
      return;
    }
    final weightKg = weightToKg(parsed, widget.unit);
    if (weightKg < 30 || weightKg > 300) {
      setState(
        () => _error = widget.unit == WeightUnit.kg
            ? 'Ingresa un peso entre 30 y 300 kg.'
            : 'Ingresa un peso entre 66 y 661 lb.',
      );
      return;
    }
    Navigator.of(context).pop(weightKg);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 393),
        child: Container(
          margin: EdgeInsets.only(bottom: bottomInset),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          decoration: BoxDecoration(
            color: p.card,
            border: Border.all(color: p.border),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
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
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Registrar peso hoy',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: p.elevated,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedCancel01,
                        size: 18,
                        color: p.secondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Se guardará en tu dispositivo y actualizará tu tendencia.',
                style: TextStyle(fontSize: 14, color: p.secondary),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                height: 56,
                decoration: BoxDecoration(
                  color: p.input,
                  border: Border.all(
                    color: _error != null ? const Color(0xffdc2626) : p.primary,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('body_weight_input'),
                        controller: _controller,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: TextStyle(
                          fontFamily: 'Space Mono',
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: p.text,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        onSubmitted: (_) => _submit(),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: p.elevated,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        widget.unit.label.toUpperCase(),
                        style: TextStyle(
                          fontFamily: 'Space Mono',
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: p.secondary,
                        ),
                      ),
                    ),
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
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: _submit,
                  child: const Text('Guardar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
