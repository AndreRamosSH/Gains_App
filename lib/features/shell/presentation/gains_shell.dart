import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../design_system/gains_coachmark.dart';
import '../../../design_system/gains_dialogs.dart';
import '../../../design_system/gains_theme.dart';
import '../../history/data/history_store.dart';
import '../../history/presentation/history_screen.dart';
import '../../home/presentation/home_screen.dart';
import '../../profile/data/profile_store.dart';
import '../../progress/presentation/progress_screen.dart';
import '../../routines/data/routines_store.dart';
import '../../routines/domain/routine_models.dart';
import '../../routines/presentation/routine_screens.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../workout/data/active_workout_draft_store.dart';
import '../../workout/data/active_workout_provider.dart';
import '../../workout/domain/workout_session.dart';
import '../../workout/presentation/workout_screen.dart';

export '../../workout/data/active_workout_provider.dart';

final selectedTabProvider = StateProvider<int>((ref) => 0);
final homePreviewProvider = StateProvider<HomePreview>(
  (ref) => HomePreview.populated,
);

/// Tema activo de la app, sincronizado bidireccionalmente con
/// `userSettingsProvider.themeMode` para persistirlo en Drift (`UserSettingsTable`).
final previewThemeProvider =
    StateNotifierProvider<PreviewThemeNotifier, ThemeMode>((ref) {
      final initial = ref.read(userSettingsProvider.select((s) => s.themeMode));
      final notifier = PreviewThemeNotifier(
        initial,
        (mode) => ref.read(userSettingsProvider.notifier).setThemeMode(mode),
      );
      ref.listen<ThemeMode>(
        userSettingsProvider.select((s) => s.themeMode),
        (_, next) => notifier.syncFromSettings(next),
      );
      return notifier;
    });

class PreviewThemeNotifier extends StateController<ThemeMode> {
  PreviewThemeNotifier(super.state, this._onPersist);

  final Future<void> Function(ThemeMode mode) _onPersist;

  @override
  set state(ThemeMode value) {
    if (super.state == value) return;
    super.state = value;
    _onPersist(value);
  }

  /// Sincroniza el estado local cuando `userSettingsProvider` cambia (p. ej.
  /// tras `hydrate()` desde Drift o `reset()`), sin reescribir la BD.
  void syncFromSettings(ThemeMode value) {
    if (super.state == value) return;
    super.state = value;
  }
}

class GainsShell extends ConsumerStatefulWidget {
  const GainsShell({
    super.key,
    this.name = '',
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
  ConsumerState<GainsShell> createState() => _GainsShellState();
}

enum _ShellCoachmarkStep { home, progress }

class _GainsShellState extends ConsumerState<GainsShell>
    with WidgetsBindingObserver {
  final GlobalKey _shellStackKey = GlobalKey();
  final GlobalKey _trainTabKey = GlobalKey();
  final GlobalKey _progressTabKey = GlobalKey();

  WorkoutSessionController? _observedController;
  VoidCallback? _draftListener;
  WorkoutSessionController? _ownedController;
  ProviderContainer? _providerContainer;
  bool _recoveryChecked = false;
  bool _recoveryDialogOpen = false;
  _ShellCoachmarkStep? _desiredCoachmarkStep;
  _ShellCoachmarkStep? _measuredCoachmarkStep;
  Rect? _coachmarkTargetRect;
  bool _coachmarkMeasureScheduled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkInterruptedWorkout();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _providerContainer = ProviderScope.containerOf(context, listen: false);
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    _scheduleCoachmarkMeasure(_desiredCoachmarkStep);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _detachDraftListener();
    final controller = _ownedController;
    _ownedController = null;
    if (controller != null) {
      final container = _providerContainer;
      Future<void>.microtask(() {
        if (container != null) {
          try {
            if (identical(container.read(activeWorkoutProvider), controller)) {
              container.read(activeWorkoutProvider.notifier).state = null;
            }
          } catch (_) {
            // El ProviderContainer ya fue desechado.
          }
        }
        controller.dispose();
      });
    }
    super.dispose();
  }

  void _attachDraftListener(
    WorkoutSessionController controller, {
    bool owned = true,
  }) {
    _detachDraftListener();
    final draftStore = ref.read(activeWorkoutDraftStoreProvider);
    var lastRevision = controller.stateRevision;
    void onSessionChanged() {
      if (controller.isFinished) return;
      final currentRevision = controller.stateRevision;
      if (currentRevision == lastRevision) return;
      lastRevision = currentRevision;
      unawaited(draftStore.saveDraft(controller));
    }

    controller.addListener(onSessionChanged);
    _observedController = controller;
    _draftListener = onSessionChanged;
    if (owned) {
      _ownedController = controller;
    }
  }

  void _detachDraftListener([WorkoutSessionController? target]) {
    final controller = _observedController;
    final listener = _draftListener;
    if (controller == null || listener == null) return;
    if (target != null && !identical(controller, target)) return;
    controller.removeListener(listener);
    _observedController = null;
    _draftListener = null;
  }

  Future<void> _checkInterruptedWorkout() async {
    if (_recoveryChecked || !mounted) return;
    _recoveryChecked = true;
    if (ref.read(activeWorkoutProvider) != null) return;

    final draftStore = ref.read(activeWorkoutDraftStoreProvider);
    final draft = await draftStore.loadDraft();
    if (!mounted || draft == null) return;
    if (ref.read(activeWorkoutProvider) != null) return;

    final restored = draft.restoreController();
    if (restored == null) {
      await draftStore.clearDraft();
      return;
    }

    _attachDraftListener(restored);
    ref.read(activeWorkoutProvider.notifier).state = restored;

    if (mounted) {
      setState(() => _recoveryDialogOpen = true);
    }
    final bool resume;
    try {
      resume = await showGainsConfirmDialog(
        context,
        dialogKey: const ValueKey('interrupted-workout-confirm-dialog'),
        title: 'Entrenamiento interrumpido',
        message:
            'Tienes una sesión sin terminar de ${restored.routineName}. ¿Quieres retomarla?',
        confirmLabel: 'Reanudar',
        cancelLabel: 'Descartar',
        variant: GainsConfirmVariant.primary,
        barrierDismissible: false,
      );
    } finally {
      if (mounted) {
        setState(() => _recoveryDialogOpen = false);
      }
    }

    if (!mounted) return;

    if (resume) {
      final effectiveFemaleAvatar =
          ref.read(profileProvider)?.isFemaleAvatar ?? widget.femaleAvatar;
      await _showWorkout(restored, effectiveFemaleAvatar);
    } else {
      _detachDraftListener(restored);
      await draftStore.clearDraft();
      if (!mounted) return;
      if (identical(ref.read(activeWorkoutProvider), restored)) {
        ref.read(activeWorkoutProvider.notifier).state = null;
      }
      if (identical(_ownedController, restored)) {
        _ownedController = null;
      }
      restored.dispose();
    }
  }

  Future<void> _showWorkout(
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
    if (!mounted) return;
    if (result is WorkoutSummary || result == false) {
      final draftStore = ref.read(activeWorkoutDraftStoreProvider);
      try {
        if (result is WorkoutSummary) {
          // Primero confirma el historial. El borrador permite recuperar el
          // entrenamiento si falla esta escritura o se interrumpe la app.
          await ref.read(workoutHistoryProvider.notifier).addSession(result);
        }
        await draftStore.clearDraft();
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudo guardar el entrenamiento. La sesión sigue disponible para reintentar.',
            ),
          ),
        );
        return;
      }
      if (!mounted) return;
      _detachDraftListener(controller);
      if (identical(_ownedController, controller)) {
        _ownedController = null;
      }
      if (identical(ref.read(activeWorkoutProvider), controller)) {
        ref.read(activeWorkoutProvider.notifier).state = null;
      }
      controller.dispose();
      if (result is WorkoutSummary) {
        ref.read(selectedTabProvider.notifier).state = 3;
      } else {
        ref.read(selectedTabProvider.notifier).state = 0;
      }
    } else {
      ref.read(selectedTabProvider.notifier).state = 0;
    }
  }

  Future<void> _startRoutine(Routine routine, bool femaleAvatar) async {
    final active = ref.read(activeWorkoutProvider);
    if (active != null) {
      final resume = await showGainsConfirmDialog(
        context,
        dialogKey: const ValueKey('active-workout-confirm-dialog'),
        title: 'Entrenamiento activo',
        message:
            'Ya tienes una sesión en curso. Puedes continuarla antes de iniciar otra.',
        cancelLabel: 'Cancelar',
        confirmLabel: 'Continuar',
        variant: GainsConfirmVariant.primary,
      );
      if (resume && mounted) {
        await _showWorkout(active, femaleAvatar);
      }
      return;
    }
    if (routine.exercises.isEmpty) return;
    final records = ref.read(personalRecordsProvider);
    final prByExerciseId = <String, double>{
      for (final record in records) record.exerciseId: record.weightKg,
    };
    final prByExerciseName = <String, double>{
      for (final record in records) record.exerciseName: record.weightKg,
    };
    final session = WorkoutSessionController(
      routineId: routine.id,
      routineName: routine.name,
      exercises: [
        for (final item in routine.exercises)
          () {
            final existingPr =
                prByExerciseId[item.exercise.id] ??
                prByExerciseName[item.exercise.name];
            return WorkoutExercise(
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
              previousWeight: existingPr != null && existingPr > 0
                  ? existingPr
                  : null,
            );
          }(),
      ],
    );
    _attachDraftListener(session);
    ref.read(activeWorkoutProvider.notifier).state = session;
    unawaited(ref.read(activeWorkoutDraftStoreProvider).saveDraft(session));
    await _showWorkout(session, femaleAvatar);
  }

  Future<void> _openRoutine(Routine routine, bool femaleAvatar) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (pageContext) => RoutineDetailScreen(
          routineId: routine.id,
          onStart: (selected) {
            Navigator.pop(pageContext);
            _startRoutine(selected, femaleAvatar);
          },
        ),
      ),
    );
  }

  Future<void> _createRoutine() async {
    final result = await Navigator.of(context).push<Routine>(
      MaterialPageRoute(builder: (_) => const RoutineEditorScreen()),
    );
    if (result != null && mounted) {
      ref.read(routinesProvider.notifier).save(result);
      ref.read(homePreviewProvider.notifier).state = HomePreview.populated;
    }
  }

  void _scheduleCoachmarkMeasure(_ShellCoachmarkStep? step) {
    if (_coachmarkMeasureScheduled) return;
    _coachmarkMeasureScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _coachmarkMeasureScheduled = false;
      if (!mounted) return;
      final desired = _desiredCoachmarkStep;
      if (desired == null) {
        if (_coachmarkTargetRect != null || _measuredCoachmarkStep != null) {
          setState(() {
            _coachmarkTargetRect = null;
            _measuredCoachmarkStep = null;
          });
        }
        return;
      }
      final targetKey = desired == _ShellCoachmarkStep.home
          ? _trainTabKey
          : _progressTabKey;
      final nextRect = measureCoachmarkTarget(targetKey, _shellStackKey);
      if (nextRect == null) return;
      if (_measuredCoachmarkStep != desired ||
          coachmarkRectChanged(_coachmarkTargetRect, nextRect)) {
        setState(() {
          _measuredCoachmarkStep = desired;
          _coachmarkTargetRect = nextRect;
        });
      }
    });
  }

  Widget _buildCoachmarkOverlay(_ShellCoachmarkStep step, Rect targetRect) {
    return switch (step) {
      _ShellCoachmarkStep.home => GainsCoachmarkOverlay(
        overlayKey: const ValueKey('home-coachmark-overlay'),
        spotlightKey: const ValueKey('home-coachmark-spotlight'),
        tooltipKey: const ValueKey('home-coachmark-tooltip'),
        skipKey: const ValueKey('home-coachmark-skip'),
        nextKey: const ValueKey('home-coachmark-next'),
        targetRect: targetRect,
        stepLabel: '1 DE 3',
        title: 'Organiza tus rutinas',
        description:
            'Crea tus rutinas y elige ejercicios del catálogo desde Entrenar para empezar tus sesiones.',
        nextLabel: 'Siguiente',
        onNext: () => unawaited(
          ref.read(userSettingsProvider.notifier).setHomeCoachmarkSeen(true),
        ),
        onSkip: () => unawaited(
          ref.read(userSettingsProvider.notifier).markAllCoachmarksSeen(),
        ),
      ),
      _ShellCoachmarkStep.progress => GainsCoachmarkOverlay(
        overlayKey: const ValueKey('progress-coachmark-overlay'),
        spotlightKey: const ValueKey('progress-coachmark-spotlight'),
        tooltipKey: const ValueKey('progress-coachmark-tooltip'),
        skipKey: const ValueKey('progress-coachmark-skip'),
        nextKey: const ValueKey('progress-coachmark-next'),
        targetRect: targetRect,
        stepLabel: '3 DE 3',
        title: 'Sigue tu progreso offline',
        description:
            'Consulta tu asistencia, volumen semanal, peso corporal y récords guardados en tu dispositivo.',
        nextLabel: 'Finalizar',
        onNext: () => unawaited(
          ref
              .read(userSettingsProvider.notifier)
              .setProgressCoachmarkSeen(true),
        ),
        onSkip: () => unawaited(
          ref.read(userSettingsProvider.notifier).markAllCoachmarksSeen(),
        ),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<WorkoutSessionController?>(activeWorkoutProvider, (
      previous,
      next,
    ) {
      if (previous != null &&
          next == null &&
          identical(_ownedController, previous)) {
        _detachDraftListener(previous);
        _ownedController = null;
      }
    });
    final selected = ref.watch(selectedTabProvider);
    final preview = ref.watch(homePreviewProvider);
    final routines = ref.watch(routinesProvider);
    final session = ref.watch(activeWorkoutProvider);
    final profile = ref.watch(profileProvider);
    final settings = ref.watch(userSettingsProvider);
    final stats = ref.watch(workoutStatsProvider);
    final records = ref.watch(personalRecordsProvider);
    final effectiveName = profile?.name ?? widget.name;
    final effectiveCurrentWeight = profile?.weightKg ?? widget.currentWeight;
    final effectiveTargetWeight =
        profile?.targetWeightKg ?? widget.targetWeight;
    final effectiveTrainingDays = profile?.trainingDays ?? widget.trainingDays;
    final effectiveFemaleAvatar =
        profile?.isFemaleAvatar ?? widget.femaleAvatar;
    final homeRoutines = routines.take(3).toList();
    final _ShellCoachmarkStep? activeCoachmarkStep =
        session == null && !_recoveryDialogOpen
        ? switch (selected) {
            0 when !settings.homeCoachmarkSeen => _ShellCoachmarkStep.home,
            2 when !settings.progressCoachmarkSeen =>
              _ShellCoachmarkStep.progress,
            _ => null,
          }
        : null;
    _desiredCoachmarkStep = activeCoachmarkStep;
    _scheduleCoachmarkMeasure(activeCoachmarkStep);
    final p = context.gains;
    return Stack(
      key: _shellStackKey,
      children: [
        Scaffold(
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 393),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    Expanded(
                      child: switch (selected) {
                        0 => HomeScreen(
                          preview: homeRoutines.isEmpty
                              ? HomePreview.empty
                              : preview,
                          name: effectiveName,
                          currentWeight: effectiveCurrentWeight,
                          targetWeight: effectiveTargetWeight,
                          trainingDays: effectiveTrainingDays,
                          femaleAvatar: effectiveFemaleAvatar,
                          weightUnit: settings.weightUnit,
                          weeklyAttendance: stats.weeklyAttendance,
                          latestRecord: records.isEmpty ? null : records.first,
                          isDataEmpty: settings.previewEmptyData,
                          routines: homeRoutines,
                          onOpenRoutine: (routine) =>
                              _openRoutine(routine, effectiveFemaleAvatar),
                          onStartRoutine: (routine) =>
                              _startRoutine(routine, effectiveFemaleAvatar),
                          onCreateRoutine: _createRoutine,
                          onOpenProfile: () =>
                              ref.read(selectedTabProvider.notifier).state = 4,
                        ),
                        1 => TrainingScreen(
                          femaleAvatar: effectiveFemaleAvatar,
                          onOpenRoutine: (routine) =>
                              _openRoutine(routine, effectiveFemaleAvatar),
                          onStartRoutine: (routine) =>
                              _startRoutine(routine, effectiveFemaleAvatar),
                          onCreateRoutine: _createRoutine,
                        ),
                        2 => const ProgressScreen(),
                        3 => HistoryScreen(
                          onStartTraining: () =>
                              ref.read(selectedTabProvider.notifier).state = 1,
                        ),
                        _ => SettingsScreen(
                          onReplay: widget.onReplay,
                          onOpenHomePreview: () {
                            if (!ref
                                .read(userSettingsProvider)
                                .homeCoachmarkSeen) {
                              unawaited(
                                ref
                                    .read(userSettingsProvider.notifier)
                                    .setHomeCoachmarkSeen(true),
                              );
                            }
                            ref.read(selectedTabProvider.notifier).state = 0;
                          },
                        ),
                      },
                    ),
                    if (session != null ||
                        (selected == 0 &&
                            preview == HomePreview.workoutMinimized))
                      _WorkoutPill(
                        controller: session,
                        onOpen: session == null
                            ? null
                            : () => _showWorkout(session, effectiveFemaleAvatar),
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
                          children: List.generate(GainsShell.labels.length, (
                            index,
                          ) {
                            final active = index == selected;
                            final tabKey = switch (index) {
                              1 => _trainTabKey,
                              2 => _progressTabKey,
                              _ => null,
                            };
                            return Tooltip(
                              message: GainsShell.labels[index],
                              excludeFromSemantics: true,
                              child: Semantics(
                                selected: active,
                                button: true,
                                label: GainsShell.labels[index],
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () {
                                    if (index == 1 &&
                                        activeCoachmarkStep ==
                                            _ShellCoachmarkStep.home) {
                                      unawaited(
                                        ref
                                            .read(userSettingsProvider.notifier)
                                            .setHomeCoachmarkSeen(true),
                                      );
                                    } else if (index == 2 &&
                                        activeCoachmarkStep ==
                                            _ShellCoachmarkStep.progress) {
                                      unawaited(
                                        ref
                                            .read(userSettingsProvider.notifier)
                                            .setProgressCoachmarkSeen(true),
                                      );
                                    }
                                    ref
                                            .read(selectedTabProvider.notifier)
                                            .state =
                                        index;
                                  },
                                  child: Container(
                                    key: tabKey,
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
                                        icon: GainsShell.icons[index],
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
        ),
        if (activeCoachmarkStep != null &&
            _measuredCoachmarkStep == activeCoachmarkStep &&
            _coachmarkTargetRect != null)
          Positioned.fill(
            child: _buildCoachmarkOverlay(
              activeCoachmarkStep,
              _coachmarkTargetRect!,
            ),
          ),
      ],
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
