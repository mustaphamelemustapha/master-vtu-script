import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class IosNativeBridge {
  static const MethodChannel _channel = MethodChannel('com.vtu.native_ios/swiftui');

  static bool get isIos => !kIsWeb && Platform.isIOS;

  static Future<void> haptic([String style = 'light']) async {
    if (!isIos) return;
    try {
      await _channel.invokeMethod('haptic', {'style': style});
    } catch (_) {}
  }

  static Future<bool> showSupportSheet({
    required String appName,
    required String whatsapp,
    required String email,
    required String phone,
  }) async {
    if (!isIos) return false;
    try {
      final res = await _channel.invokeMethod<bool>('showSupportSheet', {
        'appName': appName,
        'whatsapp': whatsapp,
        'email': email,
        'phone': phone,
      });
      return res ?? false;
    } catch (_) {
      return false;
    }
  }
}
