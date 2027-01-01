import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../design_system/gains_theme.dart';
import '../domain/routine_models.dart';
import 'routine_widgets.dart';

Future<RoutineExercise?> showExerciseConfiguration(BuildContext context, RoutineExercise item) => showModalBottomSheet<RoutineExercise>(
  context: context, isScrollControlled: true, useSafeArea: true, backgroundColor: Colors.transparent,
  constraints: const BoxConstraints(maxWidth: 393),
  builder: (_) => _ConfigureExercise(item: item),
);

class _ConfigureExercise extends StatefulWidget {
  const _ConfigureExercise({required this.item});
  final RoutineExercise item;
  @override
  State<_ConfigureExercise> createState() => _ConfigureExerciseState();
}

class _ConfigureExerciseState extends State<_ConfigureExercise> {
  late final TextEditingController sets = TextEditingController(text: '${widget.item.sets}');
  late final TextEditingController reps = TextEditingController(text: '${widget.item.reps}');
  late final TextEditingController weight = TextEditingController(text: widget.item.weight.toStringAsFixed(1));
  late final TextEditingController rest = TextEditingController(text: '${widget.item.restSeconds}');
  late String loadType = widget.item.loadType;
  bool visual = false;
  String? error;
  @override
  void dispose() { sets.dispose(); reps.dispose(); weight.dispose(); rest.dispose(); super.dispose(); }
  double get currentWeight => double.tryParse(weight.text.replaceAll(',', '.')) ?? 0;
  void setWeight(double value) => setState(() => weight.text = value.clamp(0, 2000).toStringAsFixed(1));
  void apply() {
    final s = int.tryParse(sets.text), r = int.tryParse(reps.text), d = int.tryParse(rest.text);
    final w = double.tryParse(weight.text.replaceAll(',', '.'));
    if (s == null || s < 1 || s > 50 || r == null || r < 1 || r > 500 || d == null || d < 0 || d > 3600 || w == null || !w.isFinite || w < 0 || w > 2000) {
      setState(() => error = 'Revisa los valores: series y repeticiones deben ser mayores a cero.');
      return;
    }
    Navigator.pop(context, widget.item.copyWith(sets: s, reps: r, weight: w, restSeconds: d, loadType: loadType));
  }
  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .92),
      decoration: BoxDecoration(color: p.card, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
      padding: EdgeInsets.fromLTRB(20, 10, 20, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: p.muted.withValues(alpha: .5), borderRadius: BorderRadius.circular(99)))),
        const SizedBox(height: 24),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.item.exercise.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text('${widget.item.exercise.muscleLabel.toUpperCase()} · ${widget.item.exercise.equipmentLabel.toUpperCase()}', style: TextStyle(color: p.secondary, fontSize: 12, fontWeight: FontWeight.w600)),
          ])),
          GainsIconButton(icon: HugeIcons.strokeRoundedCancel01, label: 'Cerrar', size: 36, onTap: () => Navigator.pop(context)),
        ]),
        const SizedBox(height: 20),
        Container(height: 40, padding: const EdgeInsets.all(3), decoration: BoxDecoration(color: p.elevated, border: Border.all(color: p.border), borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            _Tab(label: 'Parámetros', active: !visual, onTap: () => setState(() => visual = false)),
            _Tab(label: 'Carga visual', active: visual, onTap: () => setState(() => visual = true)),
          ])),
        const SizedBox(height: 20),
        if (!visual) ...[
          Row(children: [Expanded(child: _Field(label: 'SERIES', controller: sets)), const SizedBox(width: 12), Expanded(child: _Field(label: 'REPETICIONES', controller: reps))]),
          const SizedBox(height: 12),
          Row(children: [Expanded(child: _Field(label: 'CARGA INICIAL (KG)', controller: weight, decimal: true)), const SizedBox(width: 12), Expanded(child: _Field(label: 'DESCANSO (SEG)', controller: rest))]),
          const SizedBox(height: 20),
          Text('DESCANSO RÁPIDO', style: TextStyle(fontSize: 12, color: p.secondary, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(children: [for (final seconds in [60, 90, 120, 180]) Expanded(child: Padding(padding: const EdgeInsets.only(right: 6), child: _Option(label: '${seconds}s', active: rest.text == '$seconds', onTap: () => setState(() => rest.text = '$seconds'))))]),
        ] else ...[
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final type in ['Barra','Polea','Máquina','Mancuernas'])
              SizedBox(width: switch (type) { 'Barra' => 60, 'Polea' => 64, 'Máquina' => 80, _ => 100 },
                child: _Option(label: type, active: type == loadType, onTap: () => setState(() => loadType = type))),
          ]),
          const SizedBox(height: 16),
          Container(height: 150, width: double.infinity, padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: p.input, border: Border.all(color: p.border), borderRadius: BorderRadius.circular(10)),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                FocusBadge(loadType == 'Barra' ? 'Barra 20 kg' : loadType),
                Text(loadType == 'Barra' ? '${((currentWeight - 20).clamp(0, 2000) / 2).toStringAsFixed(1)} kg por lado' : 'Carga seleccionada', style: TextStyle(fontFamily: 'Space Mono', fontSize: 11, color: p.secondary, fontWeight: FontWeight.bold)),
              ]),
              Expanded(child: Center(child: _LoadVisualizer(type: loadType, weight: currentWeight))),
              Text('Total: ${currentWeight.toStringAsFixed(1)} kg', style: TextStyle(fontFamily: 'Space Mono', color: p.text, fontWeight: FontWeight.bold)),
            ])),
          const SizedBox(height: 16),
          Row(children: [
            for (final amount in [20.0,10.0,5.0,2.5,1.25]) Expanded(child: Padding(padding: const EdgeInsets.only(right: 6), child: _Option(label: '+${amount % 1 == 0 ? amount.toInt() : amount}', active: false, onTap: () => setWeight(currentWeight + (loadType == 'Barra' ? amount * 2 : amount))))),
            Expanded(child: _Option(label: '−', active: false, onTap: () => setWeight(currentWeight - (loadType == 'Barra' ? 2.5 : 1.25)))),
          ]),
          const SizedBox(height: 14),
          Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: p.elevated, border: Border.all(color: p.border), borderRadius: BorderRadius.circular(10)),
            child: Row(children: [Expanded(child: Text('Carga inicial configurada', style: TextStyle(color: p.secondary, fontSize: 14))), Text('${currentWeight.toStringAsFixed(1)} kg', style: const TextStyle(fontFamily: 'Space Mono', fontWeight: FontWeight.bold))])),
        ],
        if (error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(error!, style: const TextStyle(color: Colors.red))),
        const SizedBox(height: 20),
        SizedBox(width: double.infinity, child: FilledButton(onPressed: apply, child: const Text('Aplicar cambios'))),
      ])),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.label, required this.active, required this.onTap});
  final String label; final bool active; final VoidCallback onTap;
  @override Widget build(BuildContext context) => Expanded(child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(10), child: Container(alignment: Alignment.center, decoration: BoxDecoration(color: active ? context.gains.card : Colors.transparent, borderRadius: BorderRadius.circular(10)), child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: active ? context.gains.text : context.gains.secondary)))));
}
class _Field extends StatelessWidget {
  const _Field({required this.label, required this.controller, this.decimal = false});
  final String label; final TextEditingController controller; final bool decimal;
  @override Widget build(BuildContext context) {
    final p = context.gains;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 12, color: p.secondary, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      TextField(controller: controller, keyboardType: TextInputType.numberWithOptions(decimal: decimal),
        inputFormatters: [FilteringTextInputFormatter.allow(decimal ? RegExp(r'[0-9.,]') : RegExp(r'[0-9]'))],
        textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Space Mono', fontSize: 22, fontWeight: FontWeight.bold, color: p.text),
        decoration: InputDecoration(isDense: true, filled: true, fillColor: p.input, contentPadding: const EdgeInsets.symmetric(vertical: 15), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.border)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.primary)))),
    ]);
  }
}
class _Option extends StatelessWidget {
  const _Option({required this.label, required this.active, required this.onTap});
  final String label; final bool active; final VoidCallback onTap;
  @override Widget build(BuildContext context) {
    final p = context.gains;
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(10), child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12), alignment: Alignment.center,
      decoration: BoxDecoration(color: active ? p.primary : p.elevated, borderRadius: BorderRadius.circular(10), border: Border.all(color: active ? p.primary : p.border)),
      child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, style: TextStyle(color: active ? Colors.white : p.secondary, fontWeight: FontWeight.w600, fontSize: 12)))));
  }
}
class _LoadVisualizer extends StatelessWidget {
  const _LoadVisualizer({required this.type, required this.weight});
  final String type; final double weight;
  @override Widget build(BuildContext context) {
    final p = context.gains;
    if (type != 'Barra') {
      return Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(6, (i) => Container(width: 22, height: 14 + i * 6, margin: const EdgeInsets.symmetric(horizontal: 2), decoration: BoxDecoration(color: i < (weight / 10).ceil().clamp(0, 6) ? p.primary : p.border, borderRadius: BorderRadius.circular(3)))));
    }
    return SizedBox(width: 240, height: 64, child: Stack(alignment: Alignment.center, children: [
      Container(height: 7, decoration: BoxDecoration(color: p.muted.withValues(alpha: .5), borderRadius: BorderRadius.circular(6))),
      for (final x in [-1,1]) Transform.translate(offset: Offset(x * 65, 0), child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 7, height: 40, color: p.primary), const SizedBox(width: 4), Container(width: 12, height: 64, color: p.primary),
      ])),
    ]));
  }
}
