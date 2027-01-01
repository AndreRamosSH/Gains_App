import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../onboarding/presentation/onboarding_flow.dart';
import '../domain/user_profile.dart';

/// Perfil activo del usuario; inicia en `null` hasta completar el onboarding.
final profileProvider = StateNotifierProvider<ProfileStore, UserProfile?>(
  (ref) => ProfileStore(),
);

/// Preferencias y ajustes de la app en memoria.
final userSettingsProvider =
    StateNotifierProvider<UserSettingsStore, UserSettings>(
      (ref) => UserSettingsStore(),
    );

class ProfileStore extends StateNotifier<UserProfile?> {
  ProfileStore([super.initial]);

  void setProfile(UserProfile profile) {
    state = profile;
  }

  void setFromOnboarding(OnboardingProfile profile) {
    state = UserProfile.fromOnboarding(profile);
  }

  void updateProfile({
    String? name,
    String? avatar,
    int? age,
    int? heightCm,
    double? weightKg,
    double? targetWeightKg,
    int? trainingDays,
  }) {
    final current = state;
    if (current == null) return;
    state = current.copyWith(
      name: name?.trim().isEmpty == true ? current.name : name?.trim(),
      avatar: avatar,
      age: age,
      heightCm: heightCm,
      weightKg: weightKg,
      targetWeightKg: targetWeightKg,
      trainingDays: trainingDays,
    );
  }

  void clearProfile() {
    state = null;
  }
}

class UserSettingsStore extends StateNotifier<UserSettings> {
  UserSettingsStore([UserSettings? initial])
    : super(initial ?? const UserSettings());

  void setWeightUnit(WeightUnit unit) {
    state = state.copyWith(weightUnit: unit);
  }

  void toggleWeightUnit() {
    state = state.copyWith(
      weightUnit: state.weightUnit == WeightUnit.kg
          ? WeightUnit.lb
          : WeightUnit.kg,
    );
  }

  void setRestTimerSeconds(int seconds) {
    final clamped = seconds.clamp(0, 600);
    state = state.copyWith(restTimerSeconds: clamped);
  }

  void setAutoStartRest(bool enabled) {
    state = state.copyWith(autoStartRest: enabled);
  }

  void setHapticFeedback(bool enabled) {
    state = state.copyWith(hapticFeedback: enabled);
  }

  void setPreviewEmptyData(bool enabled) {
    state = state.copyWith(previewEmptyData: enabled);
  }

  void togglePreviewEmptyData() {
    state = state.copyWith(previewEmptyData: !state.previewEmptyData);
  }

  void reset() {
    state = const UserSettings();
  }
}
