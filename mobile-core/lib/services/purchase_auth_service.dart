import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../state/session.dart';
import '../widgets/pin_entry_sheet.dart';
import '../widgets/purchase_loading_overlay.dart';
import 'api_client.dart';
import 'ios_native_bridge.dart';
import 'transaction_pin_service.dart';
import 'biometric_service.dart';

class PurchaseAuthService {
  // auto: chooser/fallback, pin: force pin sheet, biometric: try biometric first
  static const String methodAuto = 'auto';
  static const String methodPin = 'pin';
  static const String methodBiometric = 'biometric';

  static bool _isVerifyingFlow = false;

  static Future<bool> authorizePin({
    required BuildContext context,
    String reason = 'purchase',
    String preferredMethod = methodAuto,
  }) async {
    if (_isVerifyingFlow) return false;
    _isVerifyingFlow = true;

    try {
      final session = context.read<SessionController>();
      final token = (session.token ?? '').trim();
      if (token.isEmpty) {
        PurchaseLoadingOverlay.hide();
        return false;
      }

      final service = TransactionPinService(token: token);

      // Check if user has set up a transaction PIN first; if not, route directly to setup
      final pinStatus = await service.statusOrNull();
      if (!context.mounted) return false;
      if (pinStatus != null && !pinStatus.isSet) {
        final setupSuccess = await _setupFlow(
          context: context,
          service: service,
          reason: reason,
          pinLength: pinStatus.pinLength,
        );
        if (!setupSuccess) {
          PurchaseLoadingOverlay.hide();
        }
        return setupSuccess;
      }

      final success = await _verifyFlow(
        context: context,
        service: service,
        reason: reason,
        pinLength: pinStatus?.pinLength ?? 4, 
        preferredMethod: preferredMethod,
      );
      if (!success) {
        PurchaseLoadingOverlay.hide();
      }
      return success;
    } catch (_) {
      PurchaseLoadingOverlay.hide();
      return false;
    } finally {
      _isVerifyingFlow = false;
    }
  }

  static bool _isShowingSetupPin = false;

  static Future<bool> setupPin({
    required BuildContext context,
    String reason = 'account security',
    int pinLength = 4,
  }) async {
    if (_isShowingSetupPin) return false;
    _isShowingSetupPin = true;
    
    try {
      final session = context.read<SessionController>();
      final token = (session.token ?? '').trim();
      if (token.isEmpty) return false;

      final service = TransactionPinService(token: token);
      return await _setupFlow(
        context: context,
        service: service,
        reason: reason,
        pinLength: pinLength,
      );
    } finally {
      _isShowingSetupPin = false;
    }
  }

  static Future<bool> _setupFlow({
    required BuildContext context,
    required TransactionPinService service,
    required String reason,
    required int pinLength,
  }) async {
    final first = await _requestPinInput(
      context: context,
      title: 'Create Purchase PIN',
      subtitle: 'Set your $pinLength-digit PIN for $reason.',
      confirmLabel: 'Continue',
      pinLength: pinLength,
    );
    if (first == null || !context.mounted) return false;

    final second = await _requestPinInput(
      context: context,
      title: 'Confirm Purchase PIN',
      subtitle: 'Re-enter your $pinLength-digit PIN.',
      confirmLabel: 'Save PIN',
      pinLength: pinLength,
    );
    if (second == null || !context.mounted) return false;
    if (first != second) {
      _showSnack(context, 'PIN mismatch. Please try again.');
      return false;
    }

    try {
      await service.setup(pin: first, confirmPin: second);
      if (!context.mounted) return false;
      _showSnack(context, 'Purchase PIN created successfully.');
      return true;
    } on ApiException catch (e) {
      if (e.statusCode == 409) {
        // Another device/session may have already set it. Re-run verification.
        return _verifyFlow(
          context: context,
          service: service,
          reason: reason,
          pinLength: pinLength,
          preferredMethod: methodAuto,
        );
      }
      _showSnack(context, _friendlyError(e.message, e.statusCode));
      return false;
    } catch (e) {
      _showSnack(context, _friendlyError(e.toString()));
      return false;
    }
  }

  static Future<bool> _verifyFlow({
    required BuildContext context,
    required TransactionPinService service,
    required String reason,
    required int pinLength,
    required String preferredMethod,
  }) async {
    // 1. Check for Biometric Payment configuration (OPay-style direct Face ID / Touch ID)
    final bioEnabled = await BiometricService.isTransactionAuthEnabled;
    final savedPin = await BiometricService.getPin();
    final availability = await BiometricService.getAvailability();

    if (bioEnabled &&
        availability.ready &&
        savedPin != null &&
        savedPin.length == pinLength &&
        preferredMethod != methodPin &&
        context.mounted) {
      final success = await BiometricService.authenticate(
        reason: 'Confirm your $reason with ${availability.label}',
      );
      if (success) {
        try {
          if (context.mounted) {
            PurchaseLoadingOverlay.show(context, title: 'Verifying ${availability.label}...');
          }
          await service.verify(savedPin);
          PurchaseLoadingOverlay.hide();
          IosNativeBridge.haptic('success');
          return true;
        } on ApiException catch (e) {
          PurchaseLoadingOverlay.hide();
          if (e.statusCode == 404 || e.message.toLowerCase().contains('not set')) {
            await BiometricService.deletePin();
            return _setupFlow(context: context, service: service, reason: reason, pinLength: pinLength);
          }
          final isValidationError = e.statusCode == 400 ||
              e.statusCode == 401 ||
              e.statusCode == 403 ||
              e.statusCode == 422 ||
              e.statusCode == 423 ||
              e.statusCode == 429;
          if (isValidationError) {
            await BiometricService.deletePin();
          } else {
            if (context.mounted) {
              _showSnack(context, _friendlyError(e.message, e.statusCode));
            }
            return false;
          }
        } catch (e) {
          PurchaseLoadingOverlay.hide();
          if (context.mounted) {
            _showSnack(context, _friendlyError(e.toString()));
          }
          return false;
        }
      }
      // Biometric cancelled or failed — fall back smoothly to manual PIN entry
    }

    // 3. Manual PIN entry
    if (!context.mounted) return false;
    final pin = await _requestPinInput(
      context: context,
      title: (bioEnabled && availability.ready && savedPin == null) 
          ? 'Enable Biometric PIN' 
          : 'Enter Purchase PIN',
      subtitle: (bioEnabled && availability.ready && savedPin == null)
          ? 'Verify your PIN once to enable biometric purchases.'
          : 'Authorize this $reason with your PIN.',
      confirmLabel: 'Verify',
      pinLength: pinLength,
      hasBiometrics: bioEnabled && availability.ready && savedPin != null && savedPin.length == pinLength,
      biometricLabel: availability.label,
      biometricPin: savedPin,
      onForgotPin: () async {
        try {
          await service.requestReset();
          _showSnack(context, 'Reset link sent to your email.');
        } catch (e) {
          _showSnack(context, 'Unable to request reset: $e');
        }
      },
      onSubmit: (value) async {
        try {
          await service.verify(value);
          return null;
        } on ApiException catch (e) {
          if (e.statusCode == 404 || e.message.toLowerCase().contains('not set')) {
             Navigator.of(context).pop('PIN_NOT_SET');
             return null;
          }
          return _friendlyError(e.message, e.statusCode);
        } catch (e) {
          return _friendlyError(e.toString());
        }
      },
    );

    if (pin == null || !context.mounted) return false;
    
    if (pin == 'PIN_NOT_SET') {
      return _setupFlow(context: context, service: service, reason: reason, pinLength: pinLength);
    }

    // 4. Sync PIN for future biometric use
    if (bioEnabled && availability.ready) {
      await BiometricService.savePin(pin);
    }
    IosNativeBridge.haptic('success');
    
    return true;
  }

  static Future<bool?> _askAuthMethod(BuildContext context, String reason) {
    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.24),
              ),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.outline.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(alpha: 0.12,),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.fingerprint_rounded,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Authorize $reason',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Use biometrics for quick approval, or continue with your purchase PIN.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          icon: const Icon(Icons.pin_outlined),
                          label: const Text('Use PIN'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          icon: const Icon(Icons.fingerprint_rounded),
                          label: const Text('Use fingerprint'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static Future<String?> _requestPinInput({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String confirmLabel,
    required int pinLength,
    bool hasBiometrics = false,
    String biometricLabel = 'Face ID',
    String? biometricPin,
    VoidCallback? onForgotPin,
    Future<String?> Function(String pin)? onSubmit,
  }) async {
    if (IosNativeBridge.isIos) {
      String errMsg = '';
      while (context.mounted) {
        final entered = await IosNativeBridge.showPinEntrySheet(
          title: title,
          subtitle: subtitle,
          pinLength: pinLength,
          showForgot: onForgotPin != null,
          hasBiometrics: hasBiometrics && (biometricPin != null && biometricPin.length == pinLength),
          biometricLabel: biometricLabel,
          errorMessage: errMsg,
          primaryHex: AppConfig.primaryHex,
          logoAsset: AppConfig.logoAssetPath,
        );
        if (entered == null) return null;
        if (entered == '__FORGOT_PIN__') {
          onForgotPin?.call();
          return null;
        }
        final resolvedPin = (entered == '__BIOMETRIC__' && biometricPin != null)
            ? biometricPin
            : entered;
        if (onSubmit == null) return resolvedPin;
        final validationErr = await onSubmit(resolvedPin);
        if (validationErr == null) return resolvedPin;
        errMsg = validationErr;
        IosNativeBridge.haptic('error');
      }
      return null;
    }
    return PinEntrySheet.show(
      context,
      title: title,
      subtitle: subtitle,
      confirmLabel: confirmLabel,
      pinLength: pinLength,
      onForgotPin: onForgotPin,
      onSubmit: onSubmit,
    );
  }

  static void _showSnack(BuildContext context, String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  static String _friendlyError(String message, [int? statusCode]) {
    final raw = message.trim();
    final lower = raw.toLowerCase();
    if (statusCode == 401) {
      return 'Your session has expired. Please sign in again.';
    }
    if (statusCode == 403 ||
        statusCode == 423 ||
        statusCode == 429) {
      return 'Incorrect PIN, try again.';
    }
    if (lower.contains('incorrect') && lower.contains('pin')) {
      return 'Incorrect PIN, try again.';
    }
    if (lower.contains('locked') || lower.contains('attempt')) {
      return 'Incorrect PIN, try again.';
    }
    if (lower.contains('too many requests') ||
        lower.contains('rate limit') ||
        lower.contains('try again later')) {
      return 'Incorrect PIN, try again.';
    }
    if (lower.contains('timed out') || lower.contains('timeout') || lower.contains('network') || lower.contains('connection')) {
      return 'Network unstable connection, please reconnect and try again.';
    }
    if (raw.startsWith('ApiException(')) {
      final idx = raw.indexOf(':');
      if (idx != -1 && idx + 1 < raw.length) {
        final parsed = raw.substring(idx + 1).trim();
        if (parsed.toLowerCase().contains('incorrect') &&
            parsed.toLowerCase().contains('pin')) {
          return 'Incorrect PIN, try again.';
        }
        if (parsed.toLowerCase().contains('locked') ||
            parsed.toLowerCase().contains('attempt')) {
          return 'Incorrect PIN, try again.';
        }
        if (parsed.toLowerCase().contains('too many requests') ||
            parsed.toLowerCase().contains('rate limit') ||
            parsed.toLowerCase().contains('try again later')) {
          return 'Incorrect PIN, try again.';
        }
        return parsed;
      }
    }
    if (raw.isEmpty) return 'Something went wrong. Please try again.';
    return raw;
  }
}
