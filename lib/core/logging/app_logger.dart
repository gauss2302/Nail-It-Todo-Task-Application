import 'package:flutter/foundation.dart';

/// Centralized logging. Prefer [debugPrint] in debug; extend for crash reporting in prod.
abstract class AppLogger {
  void debug(String message, [Object? error, StackTrace? stackTrace]);
  void info(String message);
  void warning(String message, [Object? error]);
  void error(String message, [Object? error, StackTrace? stackTrace]);
}

class DefaultAppLogger implements AppLogger {
  const DefaultAppLogger();

  @override
  void debug(String message, [Object? error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      debugPrint('[DEBUG] $message');
      if (error != null) debugPrint('$error');
      if (stackTrace != null) debugPrint('$stackTrace');
    }
  }

  @override
  void info(String message) {
    if (kDebugMode) debugPrint('[INFO] $message');
  }

  @override
  void warning(String message, [Object? error]) {
    if (kDebugMode) {
      debugPrint('[WARN] $message');
      if (error != null) debugPrint('$error');
    }
  }

  @override
  void error(String message, [Object? err, StackTrace? stackTrace]) {
    debugPrint('[ERROR] $message');
    if (err != null) debugPrint('$err');
    if (stackTrace != null) debugPrint('$stackTrace');
  }
}
