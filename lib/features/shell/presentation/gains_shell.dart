import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../design_system/gains_theme.dart';
import '../../home/presentation/home_screen.dart';

final selectedTabProvider = StateProvider<int>((ref) => 0);
final homePreviewProvider = StateProvider<HomePreview>(
  (ref) => HomePreview.populated,
);
final previewThemeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);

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
                          preview: preview,
                          name: name,
                          currentWeight: currentWeight,
                          targetWeight: targetWeight,
                          trainingDays: trainingDays,
                          femaleAvatar: femaleAvatar,
                          onCreateRoutine: () =>
                              ref.read(selectedTabProvider.notifier).state = 1,
                          onOpenProfile: () =>
                              ref.read(selectedTabProvider.notifier).state = 4,
                        )
                      : _PreviewPage(
                          title: labels[selected],
                          icon: icons[selected],
                          showControls: selected == 4,
                          onReplay: onReplay,
                        ),
                ),
                if (selected == 0 && preview == HomePreview.workoutMinimized)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 56),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: p.card,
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
                                  'Jalón al pecho en polea',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: p.text,
                                  ),
                                ),
                                Text(
                                  'Entreno activo · 24:15',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: p.secondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: p.primary.withValues(alpha: .12),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              HugeIcon(icon: HugeIcons.strokeRoundedTimer01, size: 14, color: p.primary),
                              const SizedBox(width: 3),
                              Text('01:12', style: TextStyle(color: p.primary, fontFamily: 'Space Mono', fontSize: 11, fontWeight: FontWeight.bold)),
                            ]),
                          ),
                          const SizedBox(width: 8),
                          HugeIcon(icon: HugeIcons.strokeRoundedArrowUp01, size: 16, color: p.secondary),
                        ],
                      ),
                    ),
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
                                child: Center(child: HugeIcon(
                                  icon: icons[index],
                                  color: active ? p.primary : p.secondary,
                                  size: 24,
                                )),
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
