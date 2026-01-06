import 'package:flutter/foundation.dart' show kIsWeb;

/// Helper to check if database operations are supported
class DatabaseStub {
  static bool get isSupported => !kIsWeb;
  
  static T handleWeb<T>({
    required T Function() onSupported,
    required T Function() onUnsupported,
  }) {
    if (isSupported) {
      return onSupported();
    } else {
      return onUnsupported();
    }
  }
  
  static Future<T> handleWebAsync<T>({
    required Future<T> Function() onSupported,
    required Future<T> Function() onUnsupported,
  }) async {
    if (isSupported) {
      return await onSupported();
    } else {
      return await onUnsupported();
    }
  }
}
