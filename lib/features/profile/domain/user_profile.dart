import 'package:flutter/material.dart';

import '../../onboarding/presentation/onboarding_flow.dart';

/// Factor de conversión exacto de kilogramos a libras.
const double kKgToLbFactor = 2.2046226218;

/// Unidad de peso preferida por el usuario.
enum WeightUnit { kg, lb }

extension WeightUnitX on WeightUnit {
  String get label => switch (this) {
    WeightUnit.kg => 'kg',
    WeightUnit.lb => 'lb',
  };

  String get fullName => switch (this) {
    WeightUnit.kg => 'Kilogramos (kg)',
    WeightUnit.lb => 'Libras (lb)',
  };
}

/// Convierte kilogramos a libras.
double kgToLb(double kg) => kg * kKgToLbFactor;

/// Convierte libras a kilogramos.
double lbToKg(double lb) => lb / kKgToLbFactor;

/// Convierte un peso almacenado en kg hacia [unit].
double convertWeight(double weightKg, WeightUnit unit) =>
    unit == WeightUnit.kg ? weightKg : kgToLb(weightKg);

/// Convierte un peso mostrado en [unit] de vuelta a kg para almacenamiento.
double weightToKg(double displayValue, WeightUnit unit) =>
    unit == WeightUnit.kg ? displayValue : lbToKg(displayValue);

/// Formatea únicamente el número de peso convertido a [unit].
String formatWeightValue(
  double weightKg,
  WeightUnit unit, {
  int decimals = 1,
  bool trimTrailingZero = true,
}) {
  final converted = convertWeight(weightKg, unit);
  final fixed = converted.toStringAsFixed(decimals);
  if (trimTrailingZero && decimals > 0) {
    final normalized = fixed
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
    return normalized == '-0' ? '0' : normalized;
  }
  return fixed == '-0.0' || fixed == '-0' ? '0' : fixed;
}

/// Formatea un peso corto con su unidad (p. ej. `78 kg`, `172 lb`).
String formatWeight(
  double weightKg,
  WeightUnit unit, {
  int decimals = 1,
  bool trimTrailingZero = true,
}) =>
    '${formatWeightValue(weightKg, unit, decimals: decimals, trimTrailingZero: trimTrailingZero)} ${unit.label}';

/// Formatea un volumen total con separador de miles (p. ej. `4,250 kg`).
String formatVolume(double volumeKg, WeightUnit unit) {
  final rounded = convertWeight(volumeKg, unit).round();
  return '${_withThousands(rounded)} ${unit.label}';
}

/// Formatea un volumen de forma compacta para tarjetas/ejes (p. ej. `4.3k kg`).
String formatVolumeCompact(double volumeKg, WeightUnit unit) {
  final converted = convertWeight(volumeKg, unit);
  if (converted.abs() >= 1000) {
    final thousands = (converted / 1000).toStringAsFixed(1);
    final clean = thousands.endsWith('.0')
        ? thousands.substring(0, thousands.length - 2)
        : thousands;
    return '${clean}k ${unit.label}';
  }
  return '${converted.round()} ${unit.label}';
}

/// Formatea el tiempo de descanso en formato `m:ss` (p. ej. `1:30`).
String formatRestClock(int seconds) {
  final safe = seconds < 0 ? 0 : seconds;
  final minutes = safe ~/ 60;
  final rem = safe % 60;
  return '$minutes:${rem.toString().padLeft(2, '0')}';
}

/// Formatea el descanso de forma corta en español (p. ej. `90 s`, `2 min`).
String formatRestLabel(int seconds) {
  final safe = seconds < 0 ? 0 : seconds;
  if (safe >= 60 && safe % 60 == 0) {
    return '${safe ~/ 60} min';
  }
  return '$safe s';
}

String _withThousands(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return negative ? '-$buffer' : buffer.toString();
}

/// Perfil de usuario persistido localmente, compatible con [OnboardingProfile].
@immutable
class UserProfile {
  const UserProfile({
    required this.name,
    required this.avatar,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.targetWeightKg,
    required this.trainingDays,
    this.membershipExpiry = '',
  });

  factory UserProfile.fromOnboarding(
    OnboardingProfile profile, {
    String membershipExpiry = '',
  }) => UserProfile(
    name: profile.name,
    avatar: profile.avatar,
    age: profile.age,
    heightCm: profile.heightCm,
    weightKg: profile.weightKg,
    targetWeightKg: profile.targetWeightKg,
    trainingDays: profile.trainingDays,
    membershipExpiry: membershipExpiry,
  );

  static const empty = UserProfile(
    name: '',
    avatar: 'Masculino',
    age: 25,
    heightCm: 170,
    weightKg: 70,
    targetWeightKg: 70,
    trainingDays: 4,
    membershipExpiry: '',
  );

  static const demo = UserProfile(
    name: 'André',
    avatar: 'Masculino',
    age: 23,
    heightCm: 176,
    weightKg: 78.0,
    targetWeightKg: 70.0,
    trainingDays: 4,
    membershipExpiry: '28 OCT',
  );

  final String name;
  final String avatar;
  final int age;
  final int heightCm;
  final double weightKg;
  final double targetWeightKg;
  final int trainingDays;
  final String membershipExpiry;

  bool get isFemaleAvatar => avatar == 'Femenino';

  String get portraitAsset => isFemaleAvatar
      ? 'assets/figma/cat_female_portrait.png'
      : 'assets/figma/cat_male_portrait.png';

  String get readyAsset => isFemaleAvatar
      ? 'assets/figma/cat_female_ready.png'
      : 'assets/figma/cat_male_ready.png';

  OnboardingProfile toOnboarding() => OnboardingProfile(
    name: name,
    avatar: avatar,
    age: age,
    heightCm: heightCm,
    weightKg: weightKg,
    targetWeightKg: targetWeightKg,
    trainingDays: trainingDays,
  );

  UserProfile copyWith({
    String? name,
    String? avatar,
    int? age,
    int? heightCm,
    double? weightKg,
    double? targetWeightKg,
    int? trainingDays,
    String? membershipExpiry,
  }) => UserProfile(
    name: name ?? this.name,
    avatar: avatar ?? this.avatar,
    age: age ?? this.age,
    heightCm: heightCm ?? this.heightCm,
    weightKg: weightKg ?? this.weightKg,
    targetWeightKg: targetWeightKg ?? this.targetWeightKg,
    trainingDays: trainingDays ?? this.trainingDays,
    membershipExpiry: membershipExpiry ?? this.membershipExpiry,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfile &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          avatar == other.avatar &&
          age == other.age &&
          heightCm == other.heightCm &&
          weightKg == other.weightKg &&
          targetWeightKg == other.targetWeightKg &&
          trainingDays == other.trainingDays &&
          membershipExpiry == other.membershipExpiry;

  @override
  int get hashCode => Object.hash(
    name,
    avatar,
    age,
    heightCm,
    weightKg,
    targetWeightKg,
    trainingDays,
    membershipExpiry,
  );
}

/// Preferencias y ajustes locales del usuario.
@immutable
class UserSettings {
  const UserSettings({
    this.weightUnit = WeightUnit.kg,
    this.restTimerSeconds = 90,
    this.autoStartRest = true,
    this.hapticFeedback = true,
    this.previewEmptyData = false,
    this.themeMode = ThemeMode.light,
    this.coachmarkSeen = false,
    this.homeCoachmarkSeen = false,
    this.progressCoachmarkSeen = false,
  }) : assert(restTimerSeconds >= 0);

  final WeightUnit weightUnit;
  final int restTimerSeconds;
  final bool autoStartRest;
  final bool hapticFeedback;
  final bool previewEmptyData;
  final ThemeMode themeMode;
  final bool coachmarkSeen;
  final bool homeCoachmarkSeen;
  final bool progressCoachmarkSeen;

  /// Indica si queda algún paso pendiente del tour guiado de 3 pasos.
  bool get hasPendingTour =>
      !homeCoachmarkSeen || !coachmarkSeen || !progressCoachmarkSeen;

  UserSettings copyWith({
    WeightUnit? weightUnit,
    int? restTimerSeconds,
    bool? autoStartRest,
    bool? hapticFeedback,
    bool? previewEmptyData,
    ThemeMode? themeMode,
    bool? coachmarkSeen,
    bool? homeCoachmarkSeen,
    bool? progressCoachmarkSeen,
  }) => UserSettings(
    weightUnit: weightUnit ?? this.weightUnit,
    restTimerSeconds: restTimerSeconds ?? this.restTimerSeconds,
    autoStartRest: autoStartRest ?? this.autoStartRest,
    hapticFeedback: hapticFeedback ?? this.hapticFeedback,
    previewEmptyData: previewEmptyData ?? this.previewEmptyData,
    themeMode: themeMode ?? this.themeMode,
    coachmarkSeen: coachmarkSeen ?? this.coachmarkSeen,
    homeCoachmarkSeen: homeCoachmarkSeen ?? this.homeCoachmarkSeen,
    progressCoachmarkSeen:
        progressCoachmarkSeen ?? this.progressCoachmarkSeen,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserSettings &&
          runtimeType == other.runtimeType &&
          weightUnit == other.weightUnit &&
          restTimerSeconds == other.restTimerSeconds &&
          autoStartRest == other.autoStartRest &&
          hapticFeedback == other.hapticFeedback &&
          previewEmptyData == other.previewEmptyData &&
          themeMode == other.themeMode &&
          coachmarkSeen == other.coachmarkSeen &&
          homeCoachmarkSeen == other.homeCoachmarkSeen &&
          progressCoachmarkSeen == other.progressCoachmarkSeen;

  @override
  int get hashCode => Object.hash(
    weightUnit,
    restTimerSeconds,
    autoStartRest,
    hapticFeedback,
    previewEmptyData,
    themeMode,
    coachmarkSeen,
    homeCoachmarkSeen,
    progressCoachmarkSeen,
  );
}
