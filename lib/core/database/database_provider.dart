import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'gains_database.dart';

/// Proveedor raíz de [GainsDatabase].
///
/// Cierra la conexión automáticamente al desechar el contenedor de Riverpod.
/// En pruebas puede sobrescribirse con `GainsDatabase.inMemory()`.
final gainsDatabaseProvider = Provider<GainsDatabase>((ref) {
  final db = GainsDatabase();
  ref.onDispose(db.close);
  return db;
});
