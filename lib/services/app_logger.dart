import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

final appLog = Logger('CarbuSimul');

bool _initialized = false;

void setupAppLogger() {
  if (_initialized) return;
  _initialized = true;
  Logger.root.level = kDebugMode ? Level.ALL : Level.WARNING;
  Logger.root.onRecord.listen((rec) {
    if (kDebugMode) {
      debugPrint('[${rec.level.name}] ${rec.loggerName}: ${rec.message}');
      if (rec.error != null) debugPrint('  ${rec.error}');
      if (rec.stackTrace != null) debugPrint('${rec.stackTrace}');
    }
  });

  FlutterError.onError = (details) {
    appLog.severe(
      'FlutterError: ${details.exceptionAsString()}',
      details.exception,
      details.stack,
    );
    FlutterError.presentError(details);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    appLog.severe('PlatformDispatcher uncaught', error, stack);
    return true;
  };
}
