import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design_system/gains_theme.dart';
import '../features/onboarding/presentation/onboarding_flow.dart';
import '../features/profile/data/profile_store.dart';
import '../features/shell/presentation/gains_shell.dart';

class GainsApp extends ConsumerWidget {
  const GainsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    return MaterialApp(
      title: 'Gains',
      debugShowCheckedModeBanner: false,
      theme: GainsTheme.light,
      darkTheme: GainsTheme.dark,
      themeMode: ref.watch(previewThemeProvider),
      home: profile == null
          ? OnboardingFlow(
              onCompleted: (completed) {
                ref.read(selectedTabProvider.notifier).state = 0;
                ref.read(profileProvider.notifier).setFromOnboarding(completed);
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
