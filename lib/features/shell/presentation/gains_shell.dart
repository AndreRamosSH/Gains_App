import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../design_system/gains_theme.dart';
import '../../home/presentation/home_screen.dart';
import '../../routines/data/routines_store.dart';
import '../../routines/domain/routine_models.dart';
import '../../routines/presentation/routine_screens.dart';
import '../../workout/domain/workout_session.dart';
import '../../workout/presentation/workout_screen.dart';

final selectedTabProvider = StateProvider<int>((ref) => 0);
final homePreviewProvider = StateProvider<HomePreview>(
  (ref) => HomePreview.populated,
);
final previewThemeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);
final activeWorkoutProvider = StateProvider<WorkoutSessionController?>(
  (ref) => null,
);
final workoutHistoryProvider = StateProvider<List<WorkoutSummary>>((ref) => []);

Future<void> _showWorkout(
  BuildContext context,
  WidgetRef ref,
  WorkoutSessionController controller,
  bool femaleAvatar,
) async {
  final result = await Navigator.of(context).push<Object>(
    MaterialPageRoute(
      builder: (screenContext) => WorkoutScreen(
        controller: controller,
        femaleAvatar: femaleAvatar,
        onMinimize: () => Navigator.pop(screenContext),
        onSave: (summary) => Navigator.pop(screenContext, summary),
        onDiscard: () => Navigator.pop(screenContext, false),
      ),
    ),
  );
  if (!context.mounted) return;
  if (result is WorkoutSummary || result == false) {
    ref.read(activeWorkoutProvider.notifier).state = null;
    controller.dispose();
    if (result is WorkoutSummary) {
      final history = ref.read(workoutHistoryProvider);
      ref.read(workoutHistoryProvider.notifier).state = [result, ...history];
      ref.read(selectedTabProvider.notifier).state = 3;
    } else {
      ref.read(selectedTabProvider.notifier).state = 0;
    }
  } else {
    ref.read(selectedTabProvider.notifier).state = 0;
  }
}

Future<void> _startRoutine(
  BuildContext context,
  WidgetRef ref,
  Routine routine,
  bool femaleAvatar,
) async {
  final active = ref.read(activeWorkoutProvider);
  if (active != null) {
    final resume = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Entrenamiento activo'),
        content: const Text(
          'Ya tienes una sesión en curso. Puedes continuarla antes de iniciar otra.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Continuar sesión'),
          ),
        ],
      ),
    );
    if (resume == true && context.mounted) {
      await _showWorkout(context, ref, active, femaleAvatar);
    }
    return;
  }
  if (routine.exercises.isEmpty) return;
  final session = WorkoutSessionController(
    routineName: routine.name,
    exercises: [
      for (final item in routine.exercises)
        WorkoutExercise(
          id: item.exercise.id,
          name: item.exercise.name,
          muscle: item.exercise.muscleLabel,
          equipment: item.loadType,
          sets: item.sets,
          reps: item.reps,
          weight: item.weight,
          restSeconds: item.restSeconds,
          // La ilustración de muestra de Figma no corresponde necesariamente al
          // ejercicio elegido. El material específico se conectará con el CDN.
          imageAsset: null,
          previousWeight: routine.id.startsWith('demo-') && item.weight > 0
              ? item.weight
              : null,
        ),
    ],
  );
  ref.read(activeWorkoutProvider.notifier).state = session;
  await _showWorkout(context, ref, session, femaleAvatar);
}

Future<void> _openRoutine(
  BuildContext context,
  WidgetRef ref,
  Routine routine,
  bool femaleAvatar,
) async {
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (pageContext) => RoutineDetailScreen(
        routineId: routine.id,
        onStart: (selected) {
          Navigator.pop(pageContext);
          _startRoutine(context, ref, selected, femaleAvatar);
        },
      ),
    ),
  );
}

Future<void> _createRoutine(BuildContext context, WidgetRef ref) async {
  final result = await Navigator.of(context).push<Routine>(
    MaterialPageRoute(builder: (_) => const RoutineEditorScreen()),
  );
  if (result != null && context.mounted) {
    ref.read(routinesProvider.notifier).save(result);
    ref.read(homePreviewProvider.notifier).state = HomePreview.populated;
  }
}

class GainsShell extends ConsumerWidget {
  const GainsShell({
    super.key,
    this.name = 'André',
    this.currentWeight = 78,
    this.targetWeight = 70,
    this.trainingDays = 4,
    this.femaleAvatar = false,
    this.onReplay,
  });
  final String name;
  final double currentWeight, targetWeight;
  final int trainingDays;
  final bool femaleAvatar;
  final VoidCallback? onReplay;

  static const labels = [
    'Inicio',
    'Entrenar',
    'Progreso',
    'Historial',
    'Ajustes',
  ];
  static const icons = [
    HugeIcons.strokeRoundedHome02,
    HugeIcons.strokeRoundedWeight,
    HugeIcons.strokeRoundedChartRadar,
    HugeIcons.strokeRoundedHistory,
    HugeIcons.strokeRoundedSettings02,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedTabProvider);
    final preview = ref.watch(homePreviewProvider);
    final routines = ref.watch(routinesProvider);
    final session = ref.watch(activeWorkoutProvider);
    final history = ref.watch(workoutHistoryProvider);
    final p = context.gains;
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 393),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Expanded(
                  child: selected == 0
                      ? HomeScreen(
                          preview: routines.isEmpty
                              ? HomePreview.empty
                              : preview,
                          name: name,
                          currentWeight: currentWeight,
                          targetWeight: targetWeight,
                          trainingDays: trainingDays,
                          femaleAvatar: femaleAvatar,
                          routines: [
                            ...routines
                                .where((r) => !r.id.startsWith('demo-'))
                                .toList()
                                .reversed,
                            ...routines.where(
                              (r) => r.id == 'demo-back' || r.id == 'demo-legs',
                            ),
                          ].take(3).toList(),
                          onOpenRoutine: (routine) =>
                              _openRoutine(context, ref, routine, femaleAvatar),
                          onStartRoutine: (routine) => _startRoutine(
                            context,
                            ref,
                            routine,
                            femaleAvatar,
                          ),
                          onCreateRoutine: () =>
                              ref.read(selectedTabProvider.notifier).state = 1,
                          onOpenProfile: () =>
                              ref.read(selectedTabProvider.notifier).state = 4,
                        )
                      : selected == 1
                      ? TrainingScreen(
                          femaleAvatar: femaleAvatar,
                          onOpenRoutine: (routine) =>
                              _openRoutine(context, ref, routine, femaleAvatar),
                          onStartRoutine: (routine) => _startRoutine(
                            context,
                            ref,
                            routine,
                            femaleAvatar,
                          ),
                          onCreateRoutine: () => _createRoutine(context, ref),
                        )
                      : selected == 3 && history.isNotEmpty
                      ? _HistoryPreview(summaries: history)
                      : _PreviewPage(
                          title: labels[selected],
                          icon: icons[selected],
                          showControls: selected == 4,
                          onReplay: onReplay,
                        ),
                ),
                if (session != null ||
                    (selected == 0 && preview == HomePreview.workoutMinimized))
                  _WorkoutPill(
                    controller: session,
                    onOpen: session == null
                        ? null
                        : () =>
                              _showWorkout(context, ref, session, femaleAvatar),
                  ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    0,
                    20,
                    20 + MediaQuery.viewPaddingOf(context).bottom,
                  ),
                  child: Container(
                    height: 72,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: p.card,
                      border: Border.all(color: p.border),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(labels.length, (index) {
                        final active = index == selected;
                        return Tooltip(
                          message: labels[index],
                          child: Semantics(
                            selected: active,
                            button: true,
                            label: labels[index],
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () =>
                                  ref.read(selectedTabProvider.notifier).state =
                                      index,
                              child: Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: active
                                      ? p.elevated
                                      : Colors.transparent,
                                  border: active
                                      ? Border.all(color: p.primary)
                                      : null,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: HugeIcon(
                                    icon: icons[index],
                                    color: active ? p.primary : p.secondary,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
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

class _WorkoutPill extends StatelessWidget {
  const _WorkoutPill({required this.controller, this.onOpen});
  final WorkoutSessionController? controller;
  final VoidCallback? onOpen;
  String _format(Duration d) =>
      '${(d.inMinutes).toString().padLeft(2, '0')}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    Widget content() {
      final title =
          controller?.current.exercise.name ?? 'Jalón al pecho en polea';
      final elapsed = controller == null
          ? '24:15'
          : _format(controller!.elapsed);
      final remaining = controller == null
          ? '01:12'
          : _format(controller!.remainingRest);
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
        child: Material(
          color: p.card,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onOpen,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(color: p.primary, width: 1.5),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .08),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: p.success,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: p.text,
                          ),
                        ),
                        Text(
                          'Entreno activo · $elapsed',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: p.secondary),
                        ),
                      ],
                    ),
                  ),
                  if (controller == null || controller!.hasRest)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: p.primary.withValues(alpha: .12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedTimer01,
                            size: 14,
                            color: p.primary,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            remaining,
                            style: TextStyle(
                              color: p.primary,
                              fontFamily: 'Space Mono',
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(width: 8),
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedArrowUp01,
                    size: 16,
                    color: p.secondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return controller == null
        ? content()
        : AnimatedBuilder(animation: controller!, builder: (_, _) => content());
  }
}

class _HistoryPreview extends StatelessWidget {
  const _HistoryPreview({required this.summaries});
  final List<WorkoutSummary> summaries;
  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      children: [
        Text('Historial', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 20),
        for (final summary in summaries) ...[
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
                  summary.routineName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  '${summary.completedSets} ${summary.completedSets == 1 ? 'serie' : 'series'} · ${summary.volume.toStringAsFixed(1)} kg de volumen',
                  style: TextStyle(color: p.secondary),
                ),
                const SizedBox(height: 8),
                Text(
                  'Guardado durante esta vista previa',
                  style: TextStyle(fontSize: 12, color: p.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _PreviewPage extends ConsumerWidget {
  const _PreviewPage({
    required this.title,
    required this.icon,
    required this.showControls,
    this.onReplay,
  });
  final String title;
  final List<List<dynamic>> icon;
  final bool showControls;
  final VoidCallback? onReplay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.gains;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          if (showControls) ...[
            const SizedBox(height: 28),
            Text('Vista previa', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Prueba los estados de Inicio y los temas del diseño.',
              style: TextStyle(color: p.secondary),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final state in HomePreview.values)
                  ChoiceChip(
                    label: Text(switch (state) {
                      HomePreview.populated => 'Con rutinas',
                      HomePreview.empty => 'Sin rutinas',
                      HomePreview.workoutMinimized => 'Entreno minimizado',
                    }),
                    selected: ref.watch(homePreviewProvider) == state,
                    onSelected: (_) {
                      ref.read(homePreviewProvider.notifier).state = state;
                      ref.read(selectedTabProvider.notifier).state = 0;
                    },
                  ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Modo oscuro'),
              value: ref.watch(previewThemeProvider) == ThemeMode.dark,
              onChanged: (value) =>
                  ref.read(previewThemeProvider.notifier).state = value
                  ? ThemeMode.dark
                  : ThemeMode.light,
            ),
            TextButton(
              onPressed: onReplay,
              child: const Text('Volver a ver la bienvenida'),
            ),
          ] else
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    HugeIcon(icon: icon, size: 48, color: p.muted),
                    const SizedBox(height: 16),
                    Text(
                      'Próximamente',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Esta sección se construirá en la siguiente etapa.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: p.secondary),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
