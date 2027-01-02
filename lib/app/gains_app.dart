import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/app_bootstrap.dart';
import '../design_system/gains_theme.dart';
import '../features/history/data/history_store.dart';
import '../features/onboarding/presentation/onboarding_flow.dart';
import '../features/profile/data/profile_store.dart';
import '../features/shell/presentation/gains_shell.dart';

class GainsApp extends ConsumerWidget {
  const GainsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hydration = ref.watch(appHydrationProvider);
    final profile = ref.watch(profileProvider);
    final themeMode = ref.watch(
      userSettingsProvider.select((s) => s.themeMode),
    );
    return MaterialApp(
      title: 'Gains',
      debugShowCheckedModeBanner: false,
      theme: GainsTheme.light,
      darkTheme: GainsTheme.dark,
      themeMode: themeMode,
      home: hydration.isLoading && !hydration.hasValue
          ? const _HydrationPlaceholder()
          : profile == null
          ? OnboardingFlow(
              onCompleted: (completed) {
                ref.read(selectedTabProvider.notifier).state = 0;
                ref.read(profileProvider.notifier).setFromOnboarding(completed);
                if (ref.read(bodyWeightLogProvider).isEmpty) {
                  ref
                      .read(bodyWeightLogProvider.notifier)
                      .addEntry(
                        weightKg: completed.weightKg,
                        note: 'Peso inicial (Onboarding)',
                      );
                }
              },
            )
          : GainsShell(
              name: profile.name,
              currentWeight: profile.weightKg,
              targetWeight: profile.targetWeightKg,
              trainingDays: profile.trainingDays,
              femaleAvatar: profile.isFemaleAvatar,
              onReplay: () =>
                  ref.read(profileProvider.notifier).clearProfile(),
            ),
    );
  }
}

class _HydrationPlaceholder extends StatelessWidget {
  const _HydrationPlaceholder();

  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: context.gains.background);
}
