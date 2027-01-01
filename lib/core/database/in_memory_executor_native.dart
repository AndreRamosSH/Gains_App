import 'package:drift/drift.dart';
import 'package:drift/native.dart';

/// Crea una base de datos SQLite en memoria usando FFI nativo (ideal para pruebas).
QueryExecutor openInMemoryExecutor() => NativeDatabase.memory();
