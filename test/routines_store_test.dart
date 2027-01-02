import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gains/features/routines/data/routines_store.dart';
import 'package:gains/features/routines/domain/routine_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'arranca vacío y loadDemoRoutines carga catálogo con IDs válidos y únicos',
    () async {
      final raw = await rootBundle.loadString(
        'assets/catalog/exercises_es.json',
      );
      final catalog = (jsonDecode(raw) as List<dynamic>)
          .map((e) => Exercise.fromJson(e as Map<String, dynamic>))
          .toList();
      final ids = catalog.map((e) => e.id).toSet();
      expect(catalog, hasLength(106));
      expect(ids, hasLength(106));

      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(routinesProvider), isEmpty);

      await container.read(routinesProvider.notifier).loadDemoRoutines();
      final demoRoutines = container.read(routinesProvider);
      expect(demoRoutines, hasLength(4));

      for (final routine in demoRoutines) {
        final exercises = routine.exercises.map((e) => e.exercise.id).toList();
        expect(
          exercises.toSet(),
          hasLength(exercises.length),
          reason: routine.name,
        );
        expect(ids.containsAll(exercises), isTrue, reason: routine.name);
      }
    },
  );
  test(
    'guardar ediciones reemplaza la rutina, eliminar no afecta a otras y clearAll limpia',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final store = container.read(routinesProvider.notifier);
      expect(container.read(routinesProvider), isEmpty);

      await store.loadDemoRoutines();
      final original = container.read(routinesProvider).first;
      final initialCount = container.read(routinesProvider).length;

      await store.save(original.copyWith(name: 'Rutina editada'));
      expect(container.read(routinesProvider).length, initialCount);
      expect(container.read(routinesProvider).first.name, 'Rutina editada');

      await store.remove(original.id);
      expect(container.read(routinesProvider).length, initialCount - 1);
      expect(
        container
            .read(routinesProvider)
            .any((routine) => routine.id == original.id),
        isFalse,
      );

      await store.clearAll();
      expect(container.read(routinesProvider), isEmpty);
    },
  );
}
