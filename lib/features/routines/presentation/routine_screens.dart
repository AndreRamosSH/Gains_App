import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../design_system/gains_dialogs.dart';
import '../../../design_system/gains_theme.dart';
import '../../profile/data/profile_store.dart';
import '../data/routines_store.dart';
import '../domain/routine_models.dart';
import 'configure_exercise.dart';
import 'exercise_picker.dart';
import 'routine_widgets.dart';

/// Formatea la duración estimada de una rutina en formato `'45 min'`, `'1 h'`
/// o `'1 h 20 min'`.
String formatRoutineDuration(int totalSets) {
  final minutes = (totalSets * 5).clamp(5, 999);
  final hours = minutes ~/ 60;
  final rem = minutes % 60;
  if (hours == 0) return '$rem min';
  if (rem == 0) return '$hours h';
  return '$hours h $rem min';
}

class TrainingScreen extends ConsumerWidget {
  const TrainingScreen({
    super.key,
    required this.onOpenRoutine,
    required this.onCreateRoutine,
    required this.onStartRoutine,
    this.femaleAvatar = false,
  });
  final ValueChanged<Routine> onOpenRoutine, onStartRoutine;
  final VoidCallback onCreateRoutine;
  final bool femaleAvatar;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.gains;
    final routines = ref.watch(routinesProvider);
    final topPadding = math.max(
      24.0,
      48 - MediaQuery.viewPaddingOf(context).top,
    );
    return Stack(
      children: [
        ListView(
          padding: EdgeInsets.fromLTRB(20, topPadding, 20, 88),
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
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Entrenamiento',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        routines.isEmpty
                            ? 'COMIENZA TU CAMINO'
                            : 'ORGANIZA TUS RUTINAS',
                        style: TextStyle(fontSize: 14, color: p.secondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (routines.isEmpty)
              GainsEmptyState(
                showCatAvatar: true,
                femaleAvatar: femaleAvatar,
                title: 'Tu biblioteca está vacía',
                subtitle:
                    'Arma tu primera rutina eligiendo ejercicios del catálogo offline.',
                actionLabel: 'Crear rutina',
                onAction: onCreateRoutine,
                padding: const EdgeInsets.fromLTRB(12, 64, 12, 24),
              )
            else
              for (final routine in routines) ...[
                RoutineCard(
                  routine: routine,
                  onTap: () => onOpenRoutine(routine),
                  onStart: () => onStartRoutine(routine),
                ),
                const SizedBox(height: 12),
              ],
          ],
        ),
        Positioned(
          right: 20,
          bottom: 8,
          child: Tooltip(
            message: 'Crear rutina',
            child: Material(
              color: p.primary,
              elevation: 5,
              shadowColor: p.primary.withValues(alpha: .25),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: onCreateRoutine,
                borderRadius: BorderRadius.circular(16),
                child: const SizedBox(
                  width: 56,
                  height: 56,
                  child: Center(
                    child: HugeIcon(
                      icon: HugeIcons.strokeRoundedAdd01,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class RoutineDetailScreen extends ConsumerWidget {
  const RoutineDetailScreen({
    super.key,
    required this.routineId,
    required this.onStart,
  });
  final String routineId;
  final ValueChanged<Routine> onStart;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.gains;
    final list = ref.watch(routinesProvider).where((r) => r.id == routineId);
    if (list.isEmpty) {
      return Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Volver'),
          ),
        ),
      );
    }
    final routine = list.first;
    Future<void> edit() async {
      final result = await Navigator.push<Routine>(
        context,
        MaterialPageRoute(
          builder: (_) => RoutineEditorScreen(initial: routine),
        ),
      );
      if (result != null) ref.read(routinesProvider.notifier).save(result);
    }

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 393),
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                  child: Row(
                    children: [
                      GainsIconButton(
                        icon: HugeIcons.strokeRoundedArrowLeft01,
                        label: 'Volver',
                        onTap: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          routine.name,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      const SizedBox(width: 12),
                      PopupMenuButton<String>(
                        tooltip: 'Opciones de rutina',
                        onSelected: (value) async {
                          if (value == 'edit') await edit();
                          if (value == 'delete' && context.mounted) {
                            final ok = await showGainsConfirmDialog(
                              context,
                              dialogKey: const ValueKey(
                                'delete-routine-confirm-dialog',
                              ),
                              title: 'Eliminar rutina',
                              message:
                                  '¿Seguro que deseas eliminar "${routine.name}"? Esta acción no se puede deshacer.',
                              confirmLabel: 'Eliminar',
                              cancelLabel: 'Cancelar',
                              variant: GainsConfirmVariant.danger,
                            );
                            if (ok && context.mounted) {
                              ref
                                  .read(routinesProvider.notifier)
                                  .remove(routine.id);
                              Navigator.pop(context);
                            }
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'edit',
                            child: Text('Editar rutina'),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text('Eliminar rutina'),
                          ),
                        ],
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: p.elevated,
                            border: Border.all(color: p.border),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: HugeIcon(
                              icon: HugeIcons.strokeRoundedMoreVertical,
                              size: 20,
                              color: p.text,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: p.card,
                          border: Border.all(color: p.border),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final focus in routine.focus)
                                  FocusBadge(focus.toUpperCase()),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 16,
                              runSpacing: 8,
                              children: [
                                _SummaryLabel(
                                  icon: HugeIcons.strokeRoundedWeight,
                                  text:
                                      '${routine.exercises.length} ${routine.exercises.length == 1 ? 'ejercicio' : 'ejercicios'}',
                                ),
                                _SummaryLabel(
                                  icon: HugeIcons.strokeRoundedTick01,
                                  text:
                                      '${routine.totalSets} ${routine.totalSets == 1 ? 'serie' : 'series'}',
                                ),
                                _SummaryLabel(
                                  icon: HugeIcons.strokeRoundedTimer02,
                                  text: formatRoutineDuration(
                                    routine.totalSets,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'EJERCICIOS',
                              style: TextStyle(
                                color: p.secondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: .5,
                              ),
                            ),
                          ),
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: p.primary,
                              textStyle: const TextStyle(
                                fontFamily: 'DM Sans',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onPressed: edit,
                            child: const Text('+ Añadir'),
                          ),
                        ],
                      ),
                      for (final item in routine.exercises) ...[
                        RoutineExerciseTile(item: item, onTap: edit),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Semantics(
                    button: true,
                    label: 'Iniciar entrenamiento',
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: routine.exercises.isEmpty
                            ? null
                            : () => onStart(routine),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            HugeIcon(
                              icon: HugeIcons.strokeRoundedPlay,
                              color: Colors.white,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Iniciar entrenamiento',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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

class _SummaryLabel extends StatelessWidget {
  const _SummaryLabel({required this.icon, required this.text});
  final List<List<dynamic>> icon;
  final String text;
  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        HugeIcon(icon: icon, size: 14, color: isDark ? p.secondary : p.muted),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: p.text,
          ),
        ),
      ],
    );
  }
}

class RoutineEditorScreen extends ConsumerStatefulWidget {
  const RoutineEditorScreen({super.key, this.initial});
  final Routine? initial;
  @override
  ConsumerState<RoutineEditorScreen> createState() =>
      _RoutineEditorScreenState();
}

class _RoutineEditorScreenState extends ConsumerState<RoutineEditorScreen> {
  late final name = TextEditingController(text: widget.initial?.name ?? '');
  late List<String> focus = [...?widget.initial?.focus];
  late List<RoutineExercise> exercises = [...?widget.initial?.exercises];
  String? error;
  bool _allowPop = false;
  bool _isConfirmingDiscard = false;

  @override
  void initState() {
    super.initState();
    name.addListener(_onNameChanged);
  }

  void _onNameChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    name.removeListener(_onNameChanged);
    name.dispose();
    super.dispose();
  }

  bool get _hasContent =>
      name.text.trim().isNotEmpty || focus.isNotEmpty || exercises.isNotEmpty;

  bool get _hasUnsavedChanges {
    final initial = widget.initial;
    if (initial == null) return _hasContent;
    if (name.text.trim() != initial.name.trim()) return true;
    if (focus.length != initial.focus.length) return true;
    for (var i = 0; i < focus.length; i++) {
      if (focus[i] != initial.focus[i]) return true;
    }
    if (exercises.length != initial.exercises.length) return true;
    for (var i = 0; i < exercises.length; i++) {
      final a = exercises[i];
      final b = initial.exercises[i];
      if (a.exercise.id != b.exercise.id ||
          a.sets != b.sets ||
          a.reps != b.reps ||
          (a.weight - b.weight).abs() > 0.0001 ||
          a.restSeconds != b.restSeconds ||
          a.loadType != b.loadType) {
        return true;
      }
    }
    return false;
  }

  Future<void> _handleBack() async {
    if (!_hasUnsavedChanges) {
      Navigator.pop(context);
      return;
    }
    if (_isConfirmingDiscard) return;
    _isConfirmingDiscard = true;
    try {
      final discard = await showGainsConfirmDialog(
        context,
        dialogKey: const ValueKey('discard-routine-confirm-dialog'),
        title: '¿Descartar cambios?',
        message:
            'Tienes cambios sin guardar en esta rutina. Si sales ahora, se perderán.',
        confirmLabel: 'Descartar',
        cancelLabel: 'Seguir editando',
        variant: GainsConfirmVariant.danger,
      );
      if (discard && mounted) {
        setState(() => _allowPop = true);
        Navigator.pop(context);
      }
    } finally {
      _isConfirmingDiscard = false;
    }
  }

  Future<void> _confirmClear() async {
    if (!_hasContent) {
      if (error != null) setState(() => error = null);
      return;
    }
    final ok = await showGainsConfirmDialog(
      context,
      dialogKey: const ValueKey('clear-routine-confirm-dialog'),
      title: '¿Limpiar rutina?',
      message:
          'Se borrarán el nombre, los enfoques seleccionados y los ejercicios añadidos.',
      confirmLabel: 'Limpiar',
      cancelLabel: 'Cancelar',
      variant: GainsConfirmVariant.danger,
    );
    if (ok && mounted) {
      setState(() {
        name.clear();
        focus.clear();
        exercises.clear();
        error = null;
      });
    }
  }

  Future<void> addExercises() async {
    final chosen = await showExercisePicker(
      context,
      alreadyAdded: exercises.map((e) => e.exercise.id).toSet(),
    );
    if (chosen != null && mounted) {
      final defaultRestSeconds = ref
          .read(userSettingsProvider)
          .restTimerSeconds;
      setState(() {
        exercises.addAll(
          chosen.map(
            (e) => RoutineExercise(
              exercise: e,
              restSeconds: defaultRestSeconds,
              loadType: switch (e.equipment) {
                'cable' => 'Polea',
                'machine' || 'lever' || 'smith' => 'Máquina',
                'dumbbell' => 'Mancuernas',
                _ => 'Barra',
              },
            ),
          ),
        );
        error = null;
      });
    }
  }

  void save() {
    if (name.text.trim().isEmpty || exercises.isEmpty) {
      setState(
        () => error = 'Escribe un nombre y añade al menos un ejercicio.',
      );
      return;
    }
    Navigator.pop(
      context,
      Routine(
        id:
            widget.initial?.id ??
            'routine-${DateTime.now().microsecondsSinceEpoch}',
        name: name.text.trim(),
        focus: [...focus],
        exercises: [...exercises],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    return PopScope(
      canPop: _allowPop || !_hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        unawaited(_handleBack());
      },
      child: Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 393),
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 68,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: GainsIconButton(
                            icon: HugeIcons.strokeRoundedArrowLeft01,
                            label: 'Volver',
                            onTap: _handleBack,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          widget.initial == null
                              ? 'Nueva Rutina'
                              : 'Editar Rutina',
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      SizedBox(
                        width: 68,
                        child: widget.initial != null
                            ? const SizedBox.shrink()
                            : Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  style: TextButton.styleFrom(
                                    foregroundColor: p.secondary,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 8,
                                    ),
                                    minimumSize: const Size(0, 40),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    textStyle: const TextStyle(
                                      fontFamily: 'DM Sans',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  onPressed: _confirmClear,
                                  child: const Text('Limpiar'),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: p.card,
                          border: Border.all(color: p.border),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'NOMBRE DE LA RUTINA',
                              style: TextStyle(
                                fontSize: 12,
                                color: p.secondary,
                                fontWeight: FontWeight.w600,
                                letterSpacing: .5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: name,
                              maxLength: 60,
                              decoration: InputDecoration(
                                counterText: '',
                                hintText: 'Ej. Empuje — Pecho y Tríceps',
                                filled: true,
                                fillColor: p.input,
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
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
                            const SizedBox(height: 14),
                            Text(
                              'ENFOQUE MUSCULAR',
                              style: TextStyle(
                                fontSize: 12,
                                color: p.secondary,
                                fontWeight: FontWeight.w600,
                                letterSpacing: .5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final value in [
                                  'Pecho',
                                  'Espalda',
                                  'Piernas',
                                  'Brazos',
                                  'Hombros',
                                  'Core',
                                  'Cardio',
                                  'Full Body',
                                ])
                                  SizedBox(
                                    width: switch (value) {
                                      'Pecho' => 64,
                                      'Espalda' => 76,
                                      'Piernas' => 75,
                                      'Brazos' => 70,
                                      'Hombros' => 76,
                                      'Core' => 56,
                                      'Cardio' => 64,
                                      _ => 86,
                                    },
                                    child: Semantics(
                                      button: true,
                                      selected: focus.contains(value),
                                      child: Material(
                                        color: focus.contains(value)
                                            ? p.primary
                                            : p.elevated,
                                        borderRadius: BorderRadius.circular(10),
                                        child: InkWell(
                                          onTap: () => setState(() {
                                            if (focus.contains(value)) {
                                              focus.remove(value);
                                            } else {
                                              focus.add(value);
                                            }
                                          }),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 8,
                                            ),
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                color: focus.contains(value)
                                                    ? p.primary
                                                    : p.border,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(
                                                value,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  height: 14 / 12,
                                                  letterSpacing: .3,
                                                  fontWeight: FontWeight.w600,
                                                  color: focus.contains(value)
                                                      ? Colors.white
                                                      : p.secondary,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'EJERCICIOS (${exercises.length})',
                              style: TextStyle(
                                fontSize: 12,
                                color: p.secondary,
                                fontWeight: FontWeight.w600,
                                letterSpacing: .5,
                              ),
                            ),
                          ),
                          Material(
                            color: p.primary,
                            borderRadius: BorderRadius.circular(999),
                            child: InkWell(
                              onTap: addExercises,
                              borderRadius: BorderRadius.circular(999),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    HugeIcon(
                                      icon: HugeIcons.strokeRoundedAdd01,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Añadir',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (exercises.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 30),
                          child: Center(
                            child: Text(
                              'Añade ejercicios a tu rutina',
                              style: TextStyle(color: p.secondary),
                            ),
                          ),
                        ),
                      ReorderableListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        buildDefaultDragHandles: false,
                        itemCount: exercises.length,
                        onReorderItem: (oldIndex, newIndex) => setState(() {
                          final item = exercises.removeAt(oldIndex);
                          exercises.insert(newIndex, item);
                        }),
                        itemBuilder: (context, index) {
                          final item = exercises[index];
                          return Padding(
                            key: ValueKey(item.exercise.id),
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: RoutineExerciseTile(
                                    item: item,
                                    onTap: () async {
                                      final result =
                                          await showExerciseConfiguration(
                                            context,
                                            item,
                                          );
                                      if (result != null && mounted) {
                                        setState(
                                          () => exercises[index] = result,
                                        );
                                      }
                                    },
                                    onDelete: () => setState(
                                      () => exercises.removeAt(index),
                                    ),
                                  ),
                                ),
                                ReorderableDragStartListener(
                                  index: index,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: HugeIcon(
                                      icon: HugeIcons
                                          .strokeRoundedDragDropVertical,
                                      size: 20,
                                      color: p.secondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      if (exercises.isNotEmpty)
                        Text(
                          'Toca un ejercicio para configurar metas · Mantén pulsado para ordenar',
                          style: TextStyle(fontSize: 14, color: p.secondary),
                        ),
                      if (error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            error!,
                            style: TextStyle(
                              color: routineDangerColor(context),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: save,
                      child: const Text('Guardar Rutina'),
                    ),
                  ),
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
