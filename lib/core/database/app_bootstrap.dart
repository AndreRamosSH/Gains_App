import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/history/data/history_store.dart';
import '../../features/profile/data/profile_store.dart';
import '../../features/profile/domain/user_profile.dart';
import '../../features/routines/data/routines_store.dart';
import '../../features/workout/data/active_workout_draft_store.dart';
import '../../features/workout/data/active_workout_provider.dart';
import 'database_provider.dart';

/// Función lectora de providers compatible con `WidgetRef.read`, `Ref.read` y
/// `ProviderContainer.read`.
typedef ProviderReader = T Function<T>(ProviderListenable<T> provider);

/// Hidrata en paralelo los repositorios respaldados por Drift al arrancar la app.
///
/// Es idempotente: puede consumirse con `ref.watch(appHydrationProvider)` en el
/// arranque de la app o re-ejecutarse invalidándolo en pruebas.
final appHydrationProvider = FutureProvider<void>((ref) async {
  ref.watch(gainsDatabaseProvider);
  await Future.wait<void>([
    ref.read(profileProvider.notifier).hydrate(),
    ref.read(userSettingsProvider.notifier).hydrate(),
    ref.read(routinesProvider.notifier).hydrate(),
    ref.read(bodyWeightLogProvider.notifier).hydrate(),
    ref.read(workoutHistoryProvider.notifier).hydrate(),
  ]);
});

/// Carga el conjunto completo de datos demo bajo demanda desde un [WidgetRef].
///
/// - Si `profileProvider` es `null`, guarda `UserProfile.demo`.
/// - Carga las 4 rutinas demo y las persiste en Drift.
/// - Carga los 8 pesajes demo y los persiste en Drift.
/// - Carga las 11 sesiones demo y las persiste en Drift.
/// - Desactiva `previewEmptyData` para que los datos sean visibles de inmediato.
Future<void> loadDemoDataset(WidgetRef ref) =>
    loadDemoDatasetWithReader(ref.read);

/// Variante de [loadDemoDataset] para [ProviderContainer] (p. ej. pruebas).
Future<void> loadDemoDatasetInContainer(ProviderContainer container) =>
    loadDemoDatasetWithReader(container.read);

/// Implementación compartida de carga demo usando cualquier [ProviderReader].
Future<void> loadDemoDatasetWithReader(ProviderReader read) async {
  final profileNotifier = read(profileProvider.notifier);
  final settingsNotifier = read(userSettingsProvider.notifier);
  final routinesNotifier = read(routinesProvider.notifier);
  final bodyWeightNotifier = read(bodyWeightLogProvider.notifier);
  final historyNotifier = read(workoutHistoryProvider.notifier);

  final pendingWrites = <Future<void>>[
    routinesNotifier.loadDemoRoutines(),
    bodyWeightNotifier.loadDemoData(),
    historyNotifier.loadDemoData(),
  ];
  if (read(profileProvider) == null) {
    pendingWrites.add(profileNotifier.setProfile(UserProfile.demo));
  }
  settingsNotifier.setPreviewEmptyData(false);

  await Future.wait<void>(pendingWrites);
}

/// Limpia por completo Drift (`clearAllData()`) y reinicia los stores en memoria
/// usando un [WidgetRef].
///
/// Si [keepProfile] es `true` y existía un perfil activo, lo conserva y vuelve
/// a persistirlo tras limpiar el resto de tablas.
Future<void> resetAllData(WidgetRef ref, {bool keepProfile = false}) =>
    resetAllDataWithReader(ref.read, keepProfile: keepProfile);

/// Variante de [resetAllData] para [ProviderContainer] (p. ej. pruebas).
Future<void> resetAllDataInContainer(
  ProviderContainer container, {
  bool keepProfile = false,
}) => resetAllDataWithReader(container.read, keepProfile: keepProfile);

/// Implementación compartida de reinicio total usando cualquier [ProviderReader].
Future<void> resetAllDataWithReader(
  ProviderReader read, {
  bool keepProfile = false,
}) async {
  final db = read(gainsDatabaseProvider);
  final profileNotifier = read(profileProvider.notifier);
  final settingsNotifier = read(userSettingsProvider.notifier);
  final routinesNotifier = read(routinesProvider.notifier);
  final bodyWeightNotifier = read(bodyWeightLogProvider.notifier);
  final historyNotifier = read(workoutHistoryProvider.notifier);
  final draftStore = read(activeWorkoutDraftStoreProvider);
  final preservedProfile = keepProfile ? read(profileProvider) : null;

  await Future.wait<void>([
    profileNotifier.flush(),
    settingsNotifier.flush(),
    routinesNotifier.flush(),
    bodyWeightNotifier.flush(),
    historyNotifier.flush(),
    draftStore.flush(),
  ]);

  // Cierra una sesión minimizada antes de borrar sus datos. De otro modo la
  // píldora seguiría visible y permitiría guardar una sesión después del reset.
  final activeWorkout = read(activeWorkoutProvider);
  if (activeWorkout != null) {
    read(activeWorkoutProvider.notifier).state = null;
    activeWorkout.dispose();
  }

  await db.clearAllData();

  await Future.wait<void>([
    historyNotifier.clearHistory(),
    draftStore.clearDraft(),
    routinesNotifier.clearAll(),
    bodyWeightNotifier.clear(),
    settingsNotifier.reset(),
    if (keepProfile && preservedProfile != null)
      profileNotifier.setProfile(preservedProfile)
    else
      profileNotifier.clearProfile(),
  ]);
}
