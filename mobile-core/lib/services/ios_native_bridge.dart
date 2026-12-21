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

  static Future<bool> showFundWalletSheet({
    required String appName,
    required String primaryHex,
    required List<Map<String, dynamic>> accounts,
  }) async {
    if (!isIos || accounts.isEmpty) return false;
    try {
      final res = await _channel.invokeMethod<bool>('showFundWalletSheet', {
        'appName': appName,
        'primaryHex': primaryHex,
        'accounts': accounts,
      });
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> showPurchaseConfirmSheet({
    required String title,
    required String amount,
    String subtitle = '',
    required String primaryHex,
    List<Map<String, String>> rows = const [],
    String biometricLabel = '',
  }) async {
    if (!isIos) return false;
    try {
      final res = await _channel.invokeMethod<bool>('showPurchaseConfirmSheet', {
        'title': title,
        'amount': amount,
        'subtitle': subtitle,
        'primaryHex': primaryHex,
        'rows': rows,
        'biometricLabel': biometricLabel,
      });
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<String?> showStatePickerSheet({
    required List<String> states,
    String? selected,
    required String primaryHex,
  }) async {
    if (!isIos || states.isEmpty) return null;
    try {
      final res = await _channel.invokeMethod<String>('showStatePickerSheet', {
        'states': states,
        'selected': selected,
        'primaryHex': primaryHex,
      });
      return res;
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, bool>?> showSecuritySheet({
    required bool appLock,
    required bool txAuth,
    required String biometricLabel,
    required String primaryHex,
  }) async {
    if (!isIos) return null;
    try {
      final res = await _channel.invokeMapMethod<String, bool>('showSecuritySheet', {
        'appLock': appLock,
        'txAuth': txAuth,
        'biometricLabel': biometricLabel,
        'primaryHex': primaryHex,
      });
      return res;
    } catch (_) {
      return null;
    }
  }

  static Future<String?> showPinEntrySheet({
    required String title,
    String subtitle = '',
    int pinLength = 4,
    bool showForgot = false,
    bool hasBiometrics = false,
    String biometricLabel = 'Face ID',
    String errorMessage = '',
    required String primaryHex,
    String logoAsset = '',
  }) async {
    if (!isIos) return null;
    try {
      final res = await _channel.invokeMethod<String>('showPinEntrySheet', {
        'title': title,
        'subtitle': subtitle,
        'pinLength': pinLength,
        'showForgot': showForgot,
        'hasBiometrics': hasBiometrics,
        'biometricLabel': biometricLabel,
        'errorMessage': errorMessage,
        'primaryHex': primaryHex,
        'logoAsset': logoAsset,
      });
      return res;
    } catch (_) {
      return null;
    }
  }

  static Future<String?> showAppLock({
    required String appName,
    required bool hasBiometrics,
    required String biometricLabel,
    String errorMessage = '',
    required String primaryHex,
    String logoAsset = '',
  }) async {
    if (!isIos) return null;
    try {
      final res = await _channel.invokeMethod<String>('showAppLock', {
        'appName': appName,
        'hasBiometrics': hasBiometrics,
        'biometricLabel': biometricLabel,
        'errorMessage': errorMessage,
        'primaryHex': primaryHex,
        'logoAsset': logoAsset,
      });
      return res;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> Function(String pin)? _appLockPinVerifier;
  static Future<String?> Function(String phone)? _phoneLookupHandler;
  static Future<dynamic> Function(String phone, String password)? _passwordLoginHandler;
  static Future<dynamic> Function(Map<String, dynamic> payload)? _signupSubmitHandler;
  static bool _handlerRegistered = false;

  static void _ensureHandlerRegistered() {
    if (!_handlerRegistered && isIos) {
      _handlerRegistered = true;
      _channel.setMethodCallHandler((call) async {
        final args = call.arguments as Map?;
        switch (call.method) {
          case 'verifyAppLockPin':
            final pin = (args?['pin'] ?? '').toString();
            final fn = _appLockPinVerifier;
            if (fn == null) return false;
            try {
              return await fn(pin);
            } catch (_) {
              return false;
            }
          case 'lookupPhoneNumber':
            final phone = (args?['phone'] ?? '').toString();
            final fn = _phoneLookupHandler;
            if (fn == null) return null;
            try {
              return await fn(phone);
            } catch (e) {
              return e.toString();
            }
          case 'verifyPasswordLogin':
            final phone = (args?['phone'] ?? '').toString();
            final password = (args?['password'] ?? '').toString();
            final fn = _passwordLoginHandler;
            if (fn == null) return 'Unable to sign in right now.';
            try {
              return await fn(phone, password);
            } catch (e) {
              return e.toString();
            }
          case 'submitSignupWizard':
            final fn = _signupSubmitHandler;
            if (fn == null) return 'Unable to register right now.';
            try {
              final map = args?.map((k, v) => MapEntry(k.toString(), v)) ?? <String, dynamic>{};
              return await fn(map);
            } catch (e) {
              return e.toString();
            }
        }
        return null;
      });
    }
  }

  static void setAppLockPinVerifier(Future<bool> Function(String pin)? verifier) {
    _appLockPinVerifier = verifier;
    _ensureHandlerRegistered();
  }

  static void setPhoneLookupHandler(Future<String?> Function(String phone)? handler) {
    _phoneLookupHandler = handler;
    _ensureHandlerRegistered();
  }

  static void setPasswordLoginHandler(
    Future<dynamic> Function(String phone, String password)? handler,
  ) {
    _passwordLoginHandler = handler;
    _ensureHandlerRegistered();
  }

  static void setSignupSubmitHandler(
    Future<dynamic> Function(Map<String, dynamic> payload)? handler,
  ) {
    _signupSubmitHandler = handler;
    _ensureHandlerRegistered();
  }

  static Future<String?> showSignupWizard({
    required String phone,
    required List<String> states,
    required String primaryHex,
    String logoAsset = '',
  }) async {
    if (!isIos) return null;
    try {
      final res = await _channel.invokeMethod<String>('showSignupWizard', {
        'phone': phone,
        'states': states,
        'primaryHex': primaryHex,
        'logoAsset': logoAsset,
      });
      return res;
    } catch (_) {
      return null;
    }
  }

  static Future<String?> showWelcomePhone({
    required String appName,
    required String tagline,
    String initialPhone = '',
    required String primaryHex,
    String logoAsset = '',
    String supportWhatsApp = '',
    String supportEmail = '',
    String supportPhone = '',
  }) async {
    if (!isIos) return null;
    try {
      final res = await _channel.invokeMethod<String>('showWelcomePhone', {
        'appName': appName,
        'tagline': tagline,
        'initialPhone': initialPhone,
        'primaryHex': primaryHex,
        'logoAsset': logoAsset,
        'supportWhatsApp': supportWhatsApp,
        'supportEmail': supportEmail,
        'supportPhone': supportPhone,
      });
      return res;
    } catch (_) {
      return null;
    }
  }

  static Future<String?> showPasswordLogin({
    required String phone,
    String firstName = '',
    required String primaryHex,
    String logoAsset = '',
  }) async {
    if (!isIos) return null;
    try {
      final res = await _channel.invokeMethod<String>('showPasswordLogin', {
        'phone': phone,
        'firstName': firstName,
        'primaryHex': primaryHex,
        'logoAsset': logoAsset,
      });
      return res;
    } catch (_) {
      return null;
    }
  }

  static Future<String?> showThemePickerSheet({
    required String currentMode, // system | light | dark
    required String appName,
    required String primaryHex,
    bool isDark = false,
  }) async {
    if (!isIos) return null;
    try {
      final res = await _channel.invokeMethod<String>('showThemePickerSheet', {
        'currentMode': currentMode,
        'appName': appName,
        'primaryHex': primaryHex,
        'isDark': isDark,
      });
      return res;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> showInsufficientFundsSheet({
    required String shortfallFormatted,
    required String primaryHex,
    bool isDark = false,
  }) async {
    if (!isIos) return false;
    try {
      final res = await _channel.invokeMethod<bool>('showInsufficientFundsSheet', {
        'shortfallFormatted': shortfallFormatted,
        'primaryHex': primaryHex,
        'isDark': isDark,
      });
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> showProcessingOverlay({
    required String title,
    required String primaryHex,
    bool isDark = false,
  }) async {
    if (!isIos) return;
    try {
      await _channel.invokeMethod('showProcessingOverlay', {
        'title': title,
        'primaryHex': primaryHex,
        'isDark': isDark,
      });
    } catch (_) {}
  }

  static Future<void> hideProcessingOverlay() async {
    if (!isIos) return;
    try {
      await _channel.invokeMethod('hideProcessingOverlay');
    } catch (_) {}
  }

  static Future<bool> showReceiptSheet({
    required String appName,
    required String title,
    required String subtitle,
    required String amount,
    required String status, // success | pending | failed | refunded
    required String primaryHex,
    required List<Map<String, String>> rows,
    String token = '',
    String logoAsset = '',
  }) async {
    if (!isIos) return false;
    try {
      final res = await _channel.invokeMethod<bool>('showReceiptSheet', {
        'appName': appName,
        'title': title,
        'subtitle': subtitle,
        'amount': amount,
        'status': status,
        'primaryHex': primaryHex,
        'rows': rows,
        'token': token,
        'logoAsset': logoAsset,
      });
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<String?> showReceiptSheetWithAction({
    required String appName,
    required String title,
    required String subtitle,
    required String amount,
    required String status,
    required String primaryHex,
    required List<Map<String, String>> rows,
    String token = '',
    String logoAsset = '',
    bool canRebuy = false,
    bool canReport = false,
  }) async {
    if (!isIos) return null;
    try {
      final res = await _channel.invokeMethod<String>('showReceiptSheetWithAction', {
        'appName': appName,
        'title': title,
        'subtitle': subtitle,
        'amount': amount,
        'status': status,
        'primaryHex': primaryHex,
        'rows': rows,
        'token': token,
        'logoAsset': logoAsset,
        'canRebuy': canRebuy,
        'canReport': canReport,
      });
      return res;
    } catch (_) {
      return null;
    }
  }

  static Future<String?> showOnboarding({
    required String appName,
    required String tagline,
    required String primaryHex,
    String logoAsset = '',
  }) async {
    if (!isIos) return null;
    try {
      final res = await _channel.invokeMethod<String>('showOnboarding', {
        'appName': appName,
        'tagline': tagline,
        'primaryHex': primaryHex,
        'logoAsset': logoAsset,
      });
      return res;
    } catch (_) {
      return null;
    }
  }
}
