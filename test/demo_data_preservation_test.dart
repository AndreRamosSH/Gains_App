import 'package:flutter_test/flutter_test.dart';
import 'package:gains/core/database/gains_database.dart';
import 'package:gains/features/history/data/history_store.dart';
import 'package:gains/features/workout/domain/workout_session.dart';

void main() {
  test(
    'cargar demo conserva sesiones y pesajes reales en memoria y Drift',
    () async {
      final db = GainsDatabase.inMemory();
      addTearDown(db.close);
      final today = DateTime(2027, 1, 14, 8);
      final history = WorkoutHistoryStore(database: db, now: () => today);
      final weights = BodyWeightLogStore(database: db, now: () => today);
      addTearDown(history.dispose);
      addTearDown(weights.dispose);

      await history.addSession(
        WorkoutSummary(
          id: 'real-session',
          routineName: 'Rutina real',
          duration: const Duration(minutes: 35),
          completedSets: 3,
          volume: 1200,
          exercises: const [],
          completedAt: today,
        ),
      );
      await weights.addEntry(weightKg: 82.3, date: today, note: 'Peso real');
      final realWeightId = weights.state.single.id;

      await history.loadDemoData();
      await weights.loadDemoData();
      await history.loadDemoData();
      await weights.loadDemoData();

      expect(history.state.where((s) => s.id == 'real-session'), hasLength(1));
      expect(history.state, hasLength(12));
      expect(weights.state.where((e) => e.id == realWeightId), hasLength(1));
      expect(
        weights.state.firstWhere((e) => e.id == realWeightId).weightKg,
        82.3,
      );
      expect(weights.state, hasLength(8));

      final recoveredHistory = WorkoutHistoryStore(database: db);
      final recoveredWeights = BodyWeightLogStore(database: db);
      addTearDown(recoveredHistory.dispose);
      addTearDown(recoveredWeights.dispose);
      await recoveredHistory.hydrate();
      await recoveredWeights.hydrate();
      expect(recoveredHistory.state, hasLength(12));
      expect(
        recoveredHistory.state
            .singleWhere((s) => s.id == 'real-session')
            .routineName,
        'Rutina real',
      );
      expect(recoveredWeights.state, hasLength(8));
      expect(
        recoveredWeights.state.singleWhere((e) => e.id == realWeightId).note,
        'Peso real',
      );
    },
  );
}
