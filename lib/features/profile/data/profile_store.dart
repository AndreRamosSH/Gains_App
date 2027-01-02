import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/database/gains_database.dart';
import '../../onboarding/presentation/onboarding_flow.dart';
import '../domain/user_profile.dart';

/// Perfil activo del usuario; inicia en `null` hasta hidratar desde Drift o
/// completar el onboarding.
final profileProvider = StateNotifierProvider<ProfileStore, UserProfile?>(
  (ref) => ProfileStore(null, ref.watch(gainsDatabaseProvider)),
);

/// Preferencias y ajustes de la app respaldados por Drift (`UserSettingsTable`).
final userSettingsProvider =
    StateNotifierProvider<UserSettingsStore, UserSettings>(
      (ref) => UserSettingsStore(null, ref.watch(gainsDatabaseProvider)),
    );

class ProfileStore extends StateNotifier<UserProfile?> {
  ProfileStore([super.initial, GainsDatabase? database]) : _db = database;

  final GainsDatabase? _db;
  Future<void> _writeQueue = Future<void>.value();

  /// Espera a que concluyan todas las escrituras pendientes en Drift.
  Future<void> flush() => _writeQueue;

  /// Hidrata el perfil desde `UserProfiles` (`id = 1`). Es idempotente.
  Future<void> hydrate() async {
    final db = _db;
    if (db == null) return;
    await _writeQueue;
    if (!mounted) return;
    final row = await (db.select(
      db.userProfiles,
    )..where((t) => t.id.equals(1))).getSingleOrNull();
    if (!mounted) return;
    if (row == null) {
      state = null;
      return;
    }
    state = UserProfile(
      name: row.name,
      avatar: row.avatar,
      age: row.age,
      heightCm: row.heightCm,
      weightKg: row.weightKg,
      targetWeightKg: row.targetWeightKg,
      trainingDays: row.trainingDays,
      membershipExpiry: row.membershipExpiry,
    );
  }

  Future<void> setProfile(UserProfile profile) {
    state = profile;
    return _persistProfile(profile);
  }

  Future<void> setFromOnboarding(OnboardingProfile profile) {
    final next = UserProfile.fromOnboarding(profile);
    state = next;
    return _persistProfile(next);
  }

  Future<void> updateProfile({
    String? name,
    String? avatar,
    int? age,
    int? heightCm,
    double? weightKg,
    double? targetWeightKg,
    int? trainingDays,
    String? membershipExpiry,
  }) {
    final current = state;
    if (current == null) return Future<void>.value();
    final trimmedName = name?.trim();
    final trimmedExpiry = membershipExpiry?.trim();
    final updated = current.copyWith(
      name: trimmedName == null || trimmedName.isEmpty
          ? current.name
          : trimmedName,
      avatar: avatar,
      age: age,
      heightCm: heightCm,
      weightKg: weightKg,
      targetWeightKg: targetWeightKg,
      trainingDays: trainingDays,
      membershipExpiry: trimmedExpiry == null || trimmedExpiry.isEmpty
          ? current.membershipExpiry
          : trimmedExpiry,
    );
    state = updated;
    return _persistProfile(updated);
  }

  Future<void> clearProfile() {
    state = null;
    return _enqueueWrite((db) async {
      await db.delete(db.userProfiles).go();
    });
  }

  Future<void> _persistProfile(UserProfile profile) =>
      _enqueueWrite((db) async {
        await db
            .into(db.userProfiles)
            .insertOnConflictUpdate(
              UserProfilesCompanion(
                id: const Value(1),
                name: Value(profile.name),
                avatar: Value(profile.avatar),
                age: Value(profile.age),
                heightCm: Value(profile.heightCm),
                weightKg: Value(profile.weightKg),
                targetWeightKg: Value(profile.targetWeightKg),
                trainingDays: Value(profile.trainingDays),
                membershipExpiry: Value(profile.membershipExpiry),
                updatedAt: Value(DateTime.now()),
              ),
            );
      });

  Future<void> _enqueueWrite(Future<void> Function(GainsDatabase db) action) {
    final db = _db;
    if (db == null) return Future<void>.value();
    final next = _writeQueue.then((_) async {
      if (!mounted) return;
      try {
        await action(db);
      } catch (_) {
        if (!mounted) return;
        rethrow;
      }
    });
    _writeQueue = next.catchError((Object _) {});
    return next;
  }
}

class UserSettingsStore extends StateNotifier<UserSettings> {
  UserSettingsStore([UserSettings? initial, GainsDatabase? database])
    : _db = database,
      super(initial ?? const UserSettings());

  final GainsDatabase? _db;
  Future<void> _writeQueue = Future<void>.value();

  /// Espera a que concluyan todas las escrituras pendientes en Drift.
  Future<void> flush() => _writeQueue;

  /// Hidrata las preferencias persistidas desde `UserSettingsTable` (`id = 1`).
  ///
  /// Mantiene `previewEmptyData` intacto en memoria ya que no se persiste.
  Future<void> hydrate() async {
    final db = _db;
    if (db == null) return;
    await _writeQueue;
    if (!mounted) return;
    final row = await (db.select(
      db.userSettingsTable,
    )..where((t) => t.id.equals(1))).getSingleOrNull();
    if (!mounted) return;
    if (row == null) {
      state = UserSettings(previewEmptyData: state.previewEmptyData);
      return;
    }
    state = UserSettings(
      weightUnit: _weightUnitFromDb(row.weightUnit),
      restTimerSeconds: row.restTimerSeconds.clamp(0, 600),
      autoStartRest: row.autoStartRest,
      hapticFeedback: row.hapticFeedback,
      previewEmptyData: state.previewEmptyData,
      themeMode: _themeModeFromDb(row.themeMode),
      coachmarkSeen: row.coachmarkSeen,
      homeCoachmarkSeen: row.homeCoachmarkSeen,
      progressCoachmarkSeen: row.progressCoachmarkSeen,
    );
  }

  Future<void> setWeightUnit(WeightUnit unit) {
    final next = state.copyWith(weightUnit: unit);
    state = next;
    return _persistSettings(next);
  }

  Future<void> toggleWeightUnit() {
    final next = state.copyWith(
      weightUnit: state.weightUnit == WeightUnit.kg
          ? WeightUnit.lb
          : WeightUnit.kg,
    );
    state = next;
    return _persistSettings(next);
  }

  Future<void> setRestTimerSeconds(int seconds) {
    final clamped = seconds.clamp(0, 600);
    final next = state.copyWith(restTimerSeconds: clamped);
    state = next;
    return _persistSettings(next);
  }

  Future<void> setAutoStartRest(bool enabled) {
    final next = state.copyWith(autoStartRest: enabled);
    state = next;
    return _persistSettings(next);
  }

  Future<void> setHapticFeedback(bool enabled) {
    final next = state.copyWith(hapticFeedback: enabled);
    state = next;
    return _persistSettings(next);
  }

  Future<void> setThemeMode(ThemeMode mode) {
    final next = state.copyWith(themeMode: mode);
    state = next;
    return _persistSettings(next);
  }

  Future<void> setCoachmarkSeen(bool seen) {
    final next = state.copyWith(coachmarkSeen: seen);
    state = next;
    return _persistSettings(next);
  }

  Future<void> setHomeCoachmarkSeen(bool seen) {
    final next = state.copyWith(homeCoachmarkSeen: seen);
    state = next;
    return _persistSettings(next);
  }

  Future<void> setProgressCoachmarkSeen(bool seen) {
    final next = state.copyWith(progressCoachmarkSeen: seen);
    state = next;
    return _persistSettings(next);
  }

  /// Marca los 3 pasos del tour guiado como vistos y persiste el cambio.
  Future<void> markAllCoachmarksSeen() {
    final next = state.copyWith(
      homeCoachmarkSeen: true,
      coachmarkSeen: true,
      progressCoachmarkSeen: true,
    );
    state = next;
    return _persistSettings(next);
  }

  /// Reinicia los 3 pasos del tour guiado para poder repetir la guía.
  Future<void> resetTour() {
    final next = state.copyWith(
      homeCoachmarkSeen: false,
      coachmarkSeen: false,
      progressCoachmarkSeen: false,
    );
    state = next;
    return _persistSettings(next);
  }

  void setPreviewEmptyData(bool enabled) {
    state = state.copyWith(previewEmptyData: enabled);
  }

  void togglePreviewEmptyData() {
    state = state.copyWith(previewEmptyData: !state.previewEmptyData);
  }

  Future<void> reset() {
    state = const UserSettings();
    return _enqueueWrite((db) async {
      await db.delete(db.userSettingsTable).go();
    });
  }

  Future<void> _persistSettings(UserSettings settings) =>
      _enqueueWrite((db) async {
        await db
            .into(db.userSettingsTable)
            .insertOnConflictUpdate(
              UserSettingsTableCompanion(
                id: const Value(1),
                weightUnit: Value(_weightUnitToDb(settings.weightUnit)),
                restTimerSeconds: Value(settings.restTimerSeconds),
                autoStartRest: Value(settings.autoStartRest),
                hapticFeedback: Value(settings.hapticFeedback),
                themeMode: Value(_themeModeToDb(settings.themeMode)),
                coachmarkSeen: Value(settings.coachmarkSeen),
                homeCoachmarkSeen: Value(settings.homeCoachmarkSeen),
                progressCoachmarkSeen: Value(settings.progressCoachmarkSeen),
                updatedAt: Value(DateTime.now()),
              ),
            );
      });

  Future<void> _enqueueWrite(Future<void> Function(GainsDatabase db) action) {
    final db = _db;
    if (db == null) return Future<void>.value();
    final next = _writeQueue.then((_) async {
      if (!mounted) return;
      try {
        await action(db);
      } catch (_) {
        if (!mounted) return;
        rethrow;
      }
    });
    _writeQueue = next.catchError((Object _) {});
    return next;
  }
}

String _weightUnitToDb(WeightUnit unit) => switch (unit) {
  WeightUnit.kg => 'kg',
  WeightUnit.lb => 'lb',
};

WeightUnit _weightUnitFromDb(String raw) => switch (raw) {
  'lb' => WeightUnit.lb,
  _ => WeightUnit.kg,
};

String _themeModeToDb(ThemeMode mode) => switch (mode) {
  ThemeMode.light => 'light',
  ThemeMode.dark => 'dark',
  ThemeMode.system => 'system',
};

ThemeMode _themeModeFromDb(String raw) => switch (raw) {
  'dark' => ThemeMode.dark,
  'system' => ThemeMode.system,
  _ => ThemeMode.light,
};
