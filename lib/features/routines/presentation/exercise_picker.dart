import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../design_system/gains_dialogs.dart';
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final searchHintColor = isDark ? p.secondary : p.muted;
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
                      hintStyle: TextStyle(
                        color: searchHintColor,
                        fontSize: 14,
                      ),
                      prefixIcon: Center(
                        widthFactor: 1,
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedSearch01,
                          size: 18,
                          color: searchHintColor,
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
                      style: TextButton.styleFrom(foregroundColor: p.secondary),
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
                    ? LayoutBuilder(
                        builder: (context, constraints) => SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: const GainsEmptyState(
                              icon: HugeIcons.strokeRoundedInbox,
                              title: 'Sin resultados',
                              subtitle:
                                  'Prueba con otro nombre o ajusta los filtros de músculo y equipo.',
                            ),
                          ),
                        ),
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
                                          color: searchHintColor,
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
  Widget build(BuildContext context) {
    final p = context.gains;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        button: true,
        label: 'Quitar filtro $label',
        child: Material(
          color: p.primary.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            onTap: onDelete,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                border: Border.all(color: p.primary.withValues(alpha: .35)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: p.primary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedCancel01,
                    size: 14,
                    color: p.primary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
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
    final sectionStyle = TextStyle(
      fontSize: 12,
      height: 14 / 12,
      letterSpacing: .6,
      fontWeight: FontWeight.w600,
      color: p.secondary,
    );
    Widget choices(
      List<String> values,
      String? selected,
      ValueChanged<String?> onChanged,
    ) => LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 8.0;
        final itemWidth = (constraints.maxWidth - spacing) / 2;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final value in values)
              SizedBox(
                width: itemWidth,
                child: _FilterOptionChip(
                  label: value,
                  selected: selected == value,
                  onTap: () => onChanged(selected == value ? null : value),
                ),
              ),
          ],
        );
      },
    );
    return Dialog(
      backgroundColor: p.card,
      surfaceTintColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 353),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: p.border),
      ),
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
              Text('GRUPO MUSCULAR', style: sectionStyle),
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
              Text('EQUIPO', style: sectionStyle),
              const SizedBox(height: 10),
              choices(
                ['Máquina', 'Polea', 'Pesas', 'Peso libre', 'Banda', 'Otro'],
                equipment,
                (v) => setState(() => equipment = v),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Material(
                    color: p.elevated,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: () => setState(() {
                        muscle = null;
                        equipment = null;
                      }),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          border: Border.all(color: p.border),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Limpiar',
                          style: TextStyle(
                            fontFamily: 'DM Sans',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: p.text,
                          ),
                        ),
                      ),
                    ),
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

class _FilterOptionChip extends StatelessWidget {
  const _FilterOptionChip({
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
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? p.primary : p.elevated,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: selected ? p.primary : p.border),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : p.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
