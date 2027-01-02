import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../design_system/gains_theme.dart';
import '../../../design_system/load_graphic.dart';
import '../../profile/domain/user_profile.dart';
import '../domain/routine_models.dart';
import 'routine_widgets.dart';

Future<RoutineExercise?> showExerciseConfiguration(
  BuildContext context,
  RoutineExercise item, {
  WeightUnit? weightUnit,
}) {
  final unit = resolveRoutineWeightUnit(context, overrideUnit: weightUnit);
  return showModalBottomSheet<RoutineExercise>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    constraints: const BoxConstraints(maxWidth: 393),
    builder: (_) => _ConfigureExercise(item: item, weightUnit: unit),
  );
}

class _ConfigureExercise extends StatefulWidget {
  const _ConfigureExercise({
    required this.item,
    this.weightUnit = WeightUnit.kg,
  });
  final RoutineExercise item;
  final WeightUnit weightUnit;
  @override
  State<_ConfigureExercise> createState() => _ConfigureExerciseState();
}

class _ConfigureExerciseState extends State<_ConfigureExercise> {
  late final TextEditingController sets = TextEditingController(
    text: '${widget.item.sets}',
  );
  late final TextEditingController reps = TextEditingController(
    text: '${widget.item.reps}',
  );
  late final TextEditingController weight = TextEditingController(
    text: convertWeight(
      widget.item.weight,
      widget.weightUnit,
    ).toStringAsFixed(1),
  );
  late final TextEditingController rest = TextEditingController(
    text: '${widget.item.restSeconds}',
  );
  late double _weightKg = widget.item.weight;
  bool _weightEdited = false;
  late String loadType = widget.item.loadType;
  final List<double> additions = [];
  bool visual = false;
  String? error;
  @override
  void dispose() {
    sets.dispose();
    reps.dispose();
    weight.dispose();
    rest.dispose();
    super.dispose();
  }

  double get currentWeightKg => _weightKg;

  double get _baseWeightKg {
    final baseInUnit = switch (loadType) {
      'Barra' => widget.weightUnit == WeightUnit.lb ? 45.0 : 20.0,
      'Mancuernas' => widget.weightUnit == WeightUnit.lb ? 5.0 : 2.0,
      _ => 0.0,
    };
    return weightToKg(baseInUnit, widget.weightUnit);
  }

  List<double> get _quickIncrements => widget.weightUnit == WeightUnit.lb
      ? const [45.0, 25.0, 10.0, 5.0, 2.5]
      : const [20.0, 10.0, 5.0, 2.5, 1.25];

  void setWeightKg(double valueKg) => setState(() {
    _weightKg = valueKg.clamp(0.0, 2000.0);
    _weightEdited = true;
    weight.text = convertWeight(
      _weightKg,
      widget.weightUnit,
    ).toStringAsFixed(1);
  });
  void addWeight(double amountInUnit) {
    final sided = loadType != 'Polea';
    final baseKg = _baseWeightKg;
    final deltaKg = weightToKg(
      amountInUnit * (sided ? 2 : 1),
      widget.weightUnit,
    );
    final start = currentWeightKg < baseKg - 0.001 ? baseKg : currentWeightKg;
    final newValue = (start + deltaKg).clamp(0.0, 2000.0);
    additions.add(newValue - start);
    setWeightKg(newValue);
  }

  void removeWeight() {
    final baseKg = _baseWeightKg;
    final defaultStepInUnit = widget.weightUnit == WeightUnit.lb
        ? (loadType == 'Polea' ? 2.5 : 5.0)
        : (loadType == 'Polea' ? 1.25 : 2.5);
    final deltaKg = additions.isEmpty
        ? weightToKg(defaultStepInUnit, widget.weightUnit)
        : additions.removeLast();
    setWeightKg(
      (currentWeightKg - deltaKg).clamp(
        currentWeightKg >= baseKg - 0.001 ? baseKg : 0.0,
        2000.0,
      ),
    );
  }

  void apply() {
    final s = int.tryParse(sets.text),
        r = int.tryParse(reps.text),
        d = int.tryParse(rest.text);
    final w = double.tryParse(weight.text.replaceAll(',', '.'));
    final wKg = w == null ? null : weightToKg(w, widget.weightUnit);
    if (s == null ||
        s < 1 ||
        s > 50 ||
        r == null ||
        r < 1 ||
        r > 500 ||
        d == null ||
        d < 0 ||
        d > 3600 ||
        w == null ||
        wKg == null ||
        !w.isFinite ||
        w < 0 ||
        wKg > 2000) {
      setState(
        () => error =
            'Revisa los valores: series y repeticiones deben ser mayores a cero.',
      );
      return;
    }
    Navigator.pop(
      context,
      widget.item.copyWith(
        sets: s,
        reps: r,
        weight: _weightEdited ? _weightKg : widget.item.weight,
        restSeconds: d,
        loadType: loadType,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .92,
      ),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        10,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: p.muted.withValues(alpha: .5),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.exercise.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.item.exercise.muscleLabel.toUpperCase()} · ${widget.item.exercise.equipmentLabel.toUpperCase()}',
                        style: TextStyle(
                          color: p.secondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                GainsIconButton(
                  icon: HugeIcons.strokeRoundedCancel01,
                  label: 'Cerrar',
                  size: 36,
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              height: 40,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: p.elevated,
                border: Border.all(color: p.border),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _Tab(
                    label: 'Parámetros',
                    active: !visual,
                    onTap: () => setState(() => visual = false),
                  ),
                  _Tab(
                    label: 'Carga visual',
                    active: visual,
                    onTap: () => setState(() => visual = true),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (!visual) ...[
              Row(
                children: [
                  Expanded(
                    child: _Field(label: 'SERIES', controller: sets),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Field(label: 'REPETICIONES', controller: reps),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _Field(
                      label:
                          'CARGA INICIAL (${widget.weightUnit.label.toUpperCase()})',
                      controller: weight,
                      decimal: true,
                      onChanged: (value) {
                        additions.clear();
                        _weightEdited = true;
                        final parsed = double.tryParse(
                          value.replaceAll(',', '.'),
                        );
                        _weightKg = parsed == null
                            ? 0
                            : weightToKg(parsed, widget.weightUnit);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Field(
                      label: 'DESCANSO (SEG)',
                      controller: rest,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'DESCANSO RÁPIDO',
                style: TextStyle(
                  fontSize: 12,
                  color: p.secondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final seconds in [60, 90, 120, 180])
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: seconds == 180 ? 0 : 6),
                        child: _Option(
                          label: '${seconds}s',
                          active: rest.text == '$seconds',
                          onTap: () => setState(() => rest.text = '$seconds'),
                        ),
                      ),
                    ),
                ],
              ),
            ] else ...[
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final type in [
                    'Barra',
                    'Polea',
                    'Máquina',
                    'Mancuernas',
                  ])
                    SizedBox(
                      width: switch (type) {
                        'Barra' => 60,
                        'Polea' => 64,
                        'Máquina' => 80,
                        _ => 100,
                      },
                      child: _Option(
                        label: type,
                        active: type == loadType,
                        onTap: () => setState(() {
                          loadType = type;
                          additions.clear();
                        }),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              GainsLoadGraphic(
                equipment: loadType,
                weight: currentWeightKg,
                unit: widget.weightUnit,
              ),
              const SizedBox(height: 12),
              Text(
                loadType == 'Polea'
                    ? 'Añadir carga total'
                    : 'Añadir discos por lado',
                style: TextStyle(
                  fontSize: 12,
                  color: p.secondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  for (final amount in _quickIncrements)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: _Option(
                          label:
                              '+${amount % 1 == 0 ? amount.toInt() : amount}',
                          active: false,
                          onTap: () => addWeight(amount),
                        ),
                      ),
                    ),
                  Expanded(
                    child: _Option(
                      label: '−',
                      active: false,
                      onTap: removeWeight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: p.elevated,
                  border: Border.all(color: p.border),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Carga inicial configurada',
                        style: TextStyle(color: p.secondary, fontSize: 14),
                      ),
                    ),
                    Text(
                      formatWeight(
                        currentWeightKg,
                        widget.weightUnit,
                        decimals: 1,
                        trimTrailingZero: false,
                      ),
                      style: const TextStyle(
                        fontFamily: 'Space Mono',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  error!,
                  style: TextStyle(color: routineDangerColor(context)),
                ),
              ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: apply,
                child: const Text('Aplicar cambios'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? context.gains.card : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: active ? context.gains.text : context.gains.secondary,
          ),
        ),
      ),
    ),
  );
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.controller,
    this.decimal = false,
    this.onChanged,
  });
  final String label;
  final TextEditingController controller;
  final bool decimal;
  final ValueChanged<String>? onChanged;
  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: p.secondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          onChanged: onChanged,
          keyboardType: TextInputType.numberWithOptions(decimal: decimal),
          inputFormatters: [
            FilteringTextInputFormatter.allow(
              decimal ? RegExp(r'[0-9.,]') : RegExp(r'[0-9]'),
            ),
          ],
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Space Mono',
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: p.text,
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: p.input,
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: p.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: p.primary),
            ),
          ),
        ),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.active,
    required this.onTap,
  });
  final String label;
  final bool active;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? p.primary : p.elevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: active ? p.primary : p.border),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : p.secondary,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}
