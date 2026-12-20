import 'package:flutter/foundation.dart';

class AppLogger {
  void i(String message) {
    if (kDebugMode) {
      debugPrint('[FieldLog] $message');
    }
  }

  void e(String message, {Object? error, StackTrace? stackTrace}) {
    if (kDebugMode) {
      debugPrint('[FieldLog] $message $error $stackTrace');
    }
  }
}
