import 'package:drift/drift.dart';

/// Respaldo para plataformas sin FFI (como Flutter Web).
QueryExecutor openInMemoryExecutor() {
  throw UnsupportedError(
    'GainsDatabase.inMemory() requiere dart:ffi (entorno nativo / tests VM).',
  );
}
