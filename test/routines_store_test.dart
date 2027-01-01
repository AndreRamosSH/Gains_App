import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gains/features/routines/data/routines_store.dart';
import 'package:gains/features/routines/domain/routine_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'catálogo seleccionado y rutinas de muestra usan IDs válidos y únicos',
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
      for (final routine in container.read(routinesProvider)) {
        final exercises = routine.exercises.map((e) => e.exercise.id).toList();
        expect(
          exercises.toSet(),
          hasLength(exercises.length),
          reason: routine.name,
        );
        expect(ids.containsAll(exercises), isTrue, reason: routine.name);
      }
      container.dispose();
    },
  );
  test(
    'guardar ediciones reemplaza la rutina y eliminar no afecta a otras',
    () {
      final container = ProviderContainer();
      final store = container.read(routinesProvider.notifier);
      final original = container.read(routinesProvider).first;
      final initialCount = container.read(routinesProvider).length;
      store.save(original.copyWith(name: 'Rutina editada'));
      expect(container.read(routinesProvider).length, initialCount);
      expect(container.read(routinesProvider).first.name, 'Rutina editada');
      store.remove(original.id);
      expect(container.read(routinesProvider).length, initialCount - 1);
      expect(
        container
            .read(routinesProvider)
            .any((routine) => routine.id == original.id),
        isFalse,
      );
      container.dispose();
    },
  );
}
