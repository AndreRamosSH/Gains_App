import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design_system/gains_theme.dart';
import '../features/onboarding/presentation/onboarding_flow.dart';
import '../features/shell/presentation/gains_shell.dart';

class GainsApp extends ConsumerStatefulWidget {
  const GainsApp({super.key});

  @override
  ConsumerState<GainsApp> createState() => _GainsAppState();
}

class _GainsAppState extends ConsumerState<GainsApp> {
  OnboardingProfile? _profile;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Gains',
    debugShowCheckedModeBanner: false,
    theme: GainsTheme.light,
    darkTheme: GainsTheme.dark,
    themeMode: ref.watch(previewThemeProvider),
    home: _profile == null
        ? OnboardingFlow(
            onCompleted: (profile) {
              ref.read(selectedTabProvider.notifier).state = 0;
              setState(() => _profile = profile);
            },
          )
        : GainsShell(
            name: _profile!.name,
            currentWeight: _profile!.weightKg,
            targetWeight: _profile!.targetWeightKg,
            trainingDays: _profile!.trainingDays,
            femaleAvatar: _profile!.avatar == 'Femenino',
            onReplay: () => setState(() => _profile = null),
          ),
  );
}
