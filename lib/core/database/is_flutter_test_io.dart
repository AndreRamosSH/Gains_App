import 'dart:io';

/// Devuelve `true` cuando la ejecución ocurre bajo `flutter test` en VM nativa.
bool get isRunningInFlutterTest =>
    Platform.environment.containsKey('FLUTTER_TEST');
