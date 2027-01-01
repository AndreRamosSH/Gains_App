import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../design_system/gains_theme.dart';
import '../data/routines_store.dart';
import '../domain/routine_models.dart';
import 'routine_widgets.dart';

String _fold(String value) => value
    .toLowerCase()
    .replaceAll(RegExp('[áàä]'), 'a')
    .replaceAll(RegExp('[éèë]'), 'e')
    .replaceAll(RegExp('[íìï]'), 'i')
    .replaceAll(RegExp('[óòö]'), 'o')
    .replaceAll(RegExp('[úùü]'), 'u')
    .replaceAll('ñ', 'n');

Future<List<Exercise>?> showExercisePicker(
  BuildContext context, {
  Set<String> alreadyAdded = const {},
}) => showModalBottomSheet<List<Exercise>>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: 393),
  backgroundColor: Colors.transparent,
  builder: (_) => _ExercisePicker(alreadyAdded: alreadyAdded),
);

class _ExercisePicker extends ConsumerStatefulWidget {
  const _ExercisePicker({required this.alreadyAdded});
  final Set<String> alreadyAdded;
  @override
  ConsumerState<_ExercisePicker> createState() => _ExercisePickerState();
}

class _ExercisePickerState extends ConsumerState<_ExercisePicker> {
  final selected = <String>{};
  String query = '';
  String? muscle, equipment;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final catalog = ref.watch(exerciseCatalogProvider);
    final all = catalog.valueOrNull ?? [];
    final visible = all.where((e) {
      final text = _fold('${e.name} ${e.muscleLabel} ${e.equipmentLabel}');
      return text.contains(_fold(query.trim())) &&
          (muscle == null || e.muscleLabel == muscle) &&
          (equipment == null || e.equipmentLabel == equipment);
    }).toList();
    final count = (muscle == null ? 0 : 1) + (equipment == null ? 0 : 1);
    return FractionallySizedBox(
      heightFactor: .92,
      child: Container(
        key: const ValueKey('exercise-picker-content'),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.fromLTRB(
          20,
          10,
          20,
          12 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: p.muted.withValues(alpha: .5),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Seleccionar Ejercicio',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                GainsIconButton(
                  icon: HugeIcons.strokeRoundedCancel01,
                  label: 'Cerrar',
                  onTap: () => Navigator.pop(context),
                  size: 36,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (value) => setState(() => query = value),
                    decoration: InputDecoration(
                      hintText: 'Buscar ejercicio o músculo...',
                      hintStyle: TextStyle(color: p.muted, fontSize: 14),
                      prefixIcon: Center(
                        widthFactor: 1,
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedSearch01,
                          size: 18,
                          color: p.muted,
                        ),
                      ),
                      filled: true,
                      fillColor: p.input,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 15),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: p.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: p.primary),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    GainsIconButton(
                      icon: HugeIcons.strokeRoundedFilterHorizontal,
                      label: 'Filtrar ejercicios',
                      size: 48,
                      onTap: () async {
                        final result =
                            await showDialog<
                              ({String? muscle, String? equipment})
                            >(
                              context: context,
                              builder: (_) => _FilterDialog(
                                muscle: muscle,
                                equipment: equipment,
                              ),
                            );
                        if (result != null && mounted) {
                          setState(() {
                            muscle = result.muscle;
                            equipment = result.equipment;
                          });
                        }
                      },
                    ),
                    if (count > 0)
                      Positioned(
                        right: -3,
                        top: -4,
                        child: CircleAvatar(
                          radius: 9,
                          backgroundColor: p.primary,
                          child: Text(
                            '$count',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            if (count > 0)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    if (muscle != null)
                      _ActiveFilter(
                        label: muscle!,
                        onDelete: () => setState(() => muscle = null),
                      ),
                    if (equipment != null)
                      _ActiveFilter(
                        label: equipment!,
                        onDelete: () => setState(() => equipment = null),
                      ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => setState(() {
                        muscle = null;
                        equipment = null;
                      }),
                      child: const Text('Limpiar'),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Expanded(
              child: catalog.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => const Center(
                  child: Text('No se pudo cargar el catálogo local.'),
                ),
                data: (_) => visible.isEmpty
                    ? const Center(
                        child: Text('No hay ejercicios con esos filtros.'),
                      )
                    : ListView.separated(
                        itemCount: visible.length,
                        separatorBuilder: (_, _) =>
                            Divider(height: 1, color: p.border, indent: 64),
                        itemBuilder: (context, index) {
                          final exercise = visible[index];
                          final exists = widget.alreadyAdded.contains(
                            exercise.id,
                          );
                          final checked = selected.contains(exercise.id);
                          return Semantics(
                            button: true,
                            selected: checked || exists,
                            child: InkWell(
                              onTap: exists
                                  ? null
                                  : () => setState(() {
                                      if (!selected.add(exercise.id)) {
                                        selected.remove(exercise.id);
                                      }
                                    }),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 52,
                                      height: 52,
                                      clipBehavior: Clip.antiAlias,
                                      decoration: BoxDecoration(
                                        border: Border.all(color: p.border),
                                        borderRadius: BorderRadius.circular(10),
                                        color: p.input,
                                      ),
                                      child: Center(
                                        child: HugeIcon(
                                          icon: HugeIcons
                                              .strokeRoundedBodyPartMuscle,
                                          size: 24,
                                          color: p.muted,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            exercise.name,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleMedium,
                                          ),
                                          const SizedBox(height: 4),
                                          Wrap(
                                            spacing: 6,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: [
                                              Text(
                                                exercise.muscleLabel,
                                                style: TextStyle(
                                                  color: p.secondary,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              FocusBadge(
                                                exercise.equipmentLabel
                                                    .toUpperCase(),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: checked || exists
                                            ? p.primary
                                            : p.elevated,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Center(
                                        child: HugeIcon(
                                          icon: checked || exists
                                              ? HugeIcons.strokeRoundedTick01
                                              : HugeIcons.strokeRoundedAdd01,
                                          size: 18,
                                          color: checked || exists
                                              ? Colors.white
                                              : p.text,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: selected.isEmpty
                    ? null
                    : () => Navigator.pop(
                        context,
                        all.where((e) => selected.contains(e.id)).toList(),
                      ),
                child: Text(
                  'Añadir ${selected.length} ${selected.length == 1 ? 'ejercicio' : 'ejercicios'}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveFilter extends StatelessWidget {
  const _ActiveFilter({required this.label, required this.onDelete});
  final String label;
  final VoidCallback onDelete;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ActionChip(
      label: Text(label),
      onPressed: onDelete,
      avatar: const Icon(Icons.close, size: 14),
      visualDensity: VisualDensity.compact,
    ),
  );
}

class _FilterDialog extends StatefulWidget {
  const _FilterDialog({this.muscle, this.equipment});
  final String? muscle, equipment;
  @override
  State<_FilterDialog> createState() => _FilterDialogState();
}

class _FilterDialogState extends State<_FilterDialog> {
  late String? muscle = widget.muscle;
  late String? equipment = widget.equipment;
  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    Widget choices(
      List<String> values,
      String? selected,
      ValueChanged<String?> onChanged,
    ) => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final value in values)
          SizedBox(
            width: 140,
            child: ChoiceChip(
              label: SizedBox(
                width: double.infinity,
                child: Text(value, textAlign: TextAlign.center),
              ),
              selected: selected == value,
              onSelected: (_) => onChanged(selected == value ? null : value),
            ),
          ),
      ],
    );
    return Dialog(
      backgroundColor: p.card,
      constraints: const BoxConstraints(maxWidth: 353),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: SingleChildScrollView(
        child: Padding(
          key: const ValueKey('exercise-filter-content'),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Filtrar ejercicios',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  GainsIconButton(
                    icon: HugeIcons.strokeRoundedCancel01,
                    label: 'Cerrar',
                    size: 34,
                    onTap: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'GRUPO MUSCULAR',
                style: Theme.of(context).textTheme.labelSmall,
              ),
              const SizedBox(height: 10),
              choices(
                [
                  'Espalda',
                  'Pecho',
                  'Piernas',
                  'Brazos',
                  'Hombros',
                  'Core',
                  'Cardio',
                ],
                muscle,
                (v) => setState(() => muscle = v),
              ),
              const SizedBox(height: 16),
              Divider(color: p.border),
              const SizedBox(height: 12),
              Text('EQUIPO', style: Theme.of(context).textTheme.labelSmall),
              const SizedBox(height: 10),
              choices(
                ['Máquina', 'Polea', 'Pesas', 'Peso libre', 'Banda', 'Otro'],
                equipment,
                (v) => setState(() => equipment = v),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  OutlinedButton(
                    onPressed: () => setState(() {
                      muscle = null;
                      equipment = null;
                    }),
                    child: const Text('Limpiar'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(context, (
                        muscle: muscle,
                        equipment: equipment,
                      )),
                      child: const Text('Ver ejercicios'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
