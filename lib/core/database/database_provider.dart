import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'gains_database.dart';
import 'is_flutter_test.dart';

/// Proveedor raíz de [GainsDatabase].
///
/// En ejecución bajo `flutter test` abre automáticamente una base en memoria
/// ([GainsDatabase.inMemory]) para evitar `MissingPluginException` en pruebas
/// de widgets; en ejecución normal abre la base persistente (SQLite nativo o
/// Web WASM). Cierra la conexión automáticamente al desechar el contenedor.
final gainsDatabaseProvider = Provider<GainsDatabase>((ref) {
  if (isRunningInFlutterTest) {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final db = GainsDatabase.inMemory();
    ref.onDispose(db.close);
    return db;
  }
  final db = GainsDatabase();
  ref.onDispose(db.close);
  return db;
});
