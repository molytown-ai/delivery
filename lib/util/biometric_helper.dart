import 'package:flutter/services.dart';

class BiometricHelper {
  static const MethodChannel _channel = MethodChannel('com.sixamtech/biometric');

  static Future<bool> isAvailable() async {
    try {
      final result = await _channel.invokeMethod<bool>('isAvailable');
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> authenticate() async {
    try {
      final result = await _channel.invokeMethod<bool>('authenticate');
      return result ?? false;
    } catch (_) {
      return false;
    }
  }
}
