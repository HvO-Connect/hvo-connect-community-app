import 'package:flutter/foundation.dart';

class AppLogger {
  static bool enabled = !kReleaseMode;

  // 0 = off, 1 = error, 2 = warn, 3 = info, 4 = debug
  static int level = !kReleaseMode ? 4 : 1;

  static void init({bool enableInRelease = false, int minLevel = 1}) {
    enabled = enableInRelease || !kReleaseMode;
    level = minLevel;
  }

  static void d(String message, {String tag = 'DEBUG'}) {
    if (!enabled || level < 4) return;
    debugPrint('D/$tag: $message');
  }

  static void i(String message, {String tag = 'INFO'}) {
    if (!enabled || level < 3) return;
    debugPrint('I/$tag: $message');
  }

  static void w(String message, {String tag = 'WARN'}) {
    if (!enabled || level < 2) return;
    debugPrint('W/$tag: $message');
  }

  static void e(String message, {String tag = 'ERROR', Object? error, StackTrace? stack}) {
    if (!enabled || level < 1) return;
    debugPrint('E/$tag: $message');
    if (error != null) debugPrint('E/$tag: error: $error');
    if (stack != null) debugPrint('E/$tag: stack: $stack');
  }
}
