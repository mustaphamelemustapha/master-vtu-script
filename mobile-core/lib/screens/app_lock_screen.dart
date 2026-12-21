import '../config.dart';

import 'dart:io' show Platform;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../state/session.dart';
import '../widgets/android_native_subpage.dart';
import '../widgets/concentric_circles_bg.dart';
import '../services/biometric_service.dart';
import '../services/ios_native_bridge.dart';
import '../services/transaction_pin_service.dart';

class AppLockScreen extends StatefulWidget {
  const AppLockScreen({super.key});

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> with SingleTickerProviderStateMixin {
  String _pinCode = '';
  bool _checkingBiometrics = false;
  bool _hasBiometrics = false;
  bool _hasAutoTriggeredBiometrics = false;
  bool _isVerifyingPin = false;
  bool _nativeLockFallback = false;
  String? _errorMessage;

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    
    // Set up shake animation for incorrect PIN feedback
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _shakeAnimation = _ShakeTween(begin: 0.0, end: 20.0)
        .animate(_shakeController);

    _checkAndTriggerBiometrics();
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _checkAndTriggerBiometrics() async {
    if (_hasAutoTriggeredBiometrics) return;
    _hasAutoTriggeredBiometrics = true;
    debugPrint('[AppLock] Checking biometric availability...');
    bool bioEnabled = false;
    BiometricAvailability availability = const BiometricAvailability(
      supported: false,
      canCheck: false,
      hasEnrolled: false,
    );
    try {
      bioEnabled = await BiometricService.isAppLockEnabled.timeout(
        const Duration(seconds: 2),
        onTimeout: () => false,
      );
      availability = await BiometricService.getAvailability().timeout(
        const Duration(seconds: 2),
        onTimeout: () => const BiometricAvailability(
          supported: false,
          canCheck: false,
          hasEnrolled: false,
        ),
      );
    } catch (e) {
      debugPrint('[AppLock] Biometric check error: $e');
    }
    debugPrint('[AppLock] bioEnabled=$bioEnabled ready=${availability.ready} label=${availability.label}');
    final canUseBio = bioEnabled && availability.ready;
    if (mounted) {
      setState(() {
        _hasBiometrics = availability.ready;
      });
    }
    if (IosNativeBridge.isIos && !_nativeLockFallback) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _presentNativeIosLock(availability.ready, availability.label);
      });
      return;
    }
    if (canUseBio) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _triggerBiometrics();
      });
    }
  }

  Future<void> _presentNativeIosLock(bool canUseBio, String bioLabel) async {
    IosNativeBridge.setAppLockPinVerifier((enteredPin) async {
      _pinCode = enteredPin;
      await _verifyPinCode();
      if (!mounted) return false;
      final session = context.read<SessionController>();
      return !session.isLocked;
    });

    BiometricService.isAuthenticating = true;
    try {
      int nullRetries = 0;
      while (mounted) {
        debugPrint('[AppLock] Calling IosNativeBridge.showAppLock (retry=$nullRetries)...');
        final result = await IosNativeBridge.showAppLock(
          appName: AppConfig.appName,
          hasBiometrics: canUseBio,
          biometricLabel: bioLabel,
          primaryHex: AppConfig.primaryHex,
          logoAsset: AppConfig.logoAssetPath,
        );
        debugPrint('[AppLock] showAppLock returned: $result');
        if (!mounted) return;
        if (result == null) {
          nullRetries++;
          if (nullRetries <= 5) {
            await Future.delayed(const Duration(milliseconds: 250));
            continue;
          }
          // Never leave user stuck on logo + spinner
          setState(() => _nativeLockFallback = true);
          return;
        }
        nullRetries = 0;
        if (result == '__VERIFIED__') {
          BiometricService.lastSuccessfulAuthAt = DateTime.now();
          context.read<SessionController>().unlock();
          return;
        }
        if (result == '__SIGN_OUT__') {
          await context.read<SessionController>().logout();
          return;
        }
        if (result == '__BIOMETRIC_OK__') {
          BiometricService.lastSuccessfulAuthAt = DateTime.now();
          final session = context.read<SessionController>();
          if (session.isAuthenticated && !session.tokenNeedsRefresh) {
            session.unlock();
            return;
          }
          final refreshed = await session.refreshAccessToken();
          if (mounted && refreshed) {
            session.unlock();
            return;
          }
          final ok = await session.loginWithBiometrics();
          if (mounted && ok) {
            session.unlock();
            return;
          }
          continue;
        }
        return;
      }
    } finally {
      BiometricService.isAuthenticating = false;
      IosNativeBridge.setAppLockPinVerifier(null);
    }
  }

  Future<void> _triggerBiometrics() async {
    if (_checkingBiometrics) return;
    setState(() {
      _checkingBiometrics = true;
      _errorMessage = null;
    });

    try {
      final success = await BiometricService.authenticate(
        reason: 'Authenticate to unlock ${AppConfig.appName}',
      );
      if (success && mounted) {
        BiometricService.lastSuccessfulAuthAt = DateTime.now();
        IosNativeBridge.haptic('success');
        final session = context.read<SessionController>();
        if (session.isAuthenticated && !session.tokenNeedsRefresh) {
          session.unlock();
        } else {
          final refreshed = await session.refreshAccessToken();
          if (mounted && refreshed) {
            session.unlock();
            return;
          }
          final ok = await session.loginWithBiometrics();
          if (mounted) {
            if (ok) {
              session.unlock();
            } else {
              setState(() => _errorMessage = 'Please enter your 4-digit PIN to continue.');
            }
          }
        }
      }
    } catch (e) {
      if (mounted) {
        IosNativeBridge.haptic('error');
        setState(() => _errorMessage = 'Biometric authentication failed.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _pinCode = '';
          _checkingBiometrics = false;
        });
      }
    }
  }

  void _handleKeyPress(String value) {
    if (_isVerifyingPin || _pinCode.length >= 4) return;
    HapticFeedback.lightImpact();
    IosNativeBridge.haptic('light');

    setState(() {
      _pinCode += value;
      _errorMessage = null;
    });

    if (_pinCode.length == 4) {
      _verifyPinCode();
    }
  }

  void _handleBackspace() {
    if (_isVerifyingPin || _pinCode.isEmpty) return;
    HapticFeedback.selectionClick();
    IosNativeBridge.haptic('selection');
    setState(() {
      _pinCode = _pinCode.substring(0, _pinCode.length - 1);
      _errorMessage = null;
    });
  }

  void _handleClearAll() {
    if (_isVerifyingPin || _pinCode.isEmpty) return;
    setState(() {
      _pinCode = '';
      _errorMessage = null;
    });
  }

  Future<void> _verifyPinCode() async {
    setState(() {
      _isVerifyingPin = true;
    });

    final session = context.read<SessionController>();
    final token = (session.token ?? '').trim();

    try {
      // 1. Instant Local Verification (with automatic token refresh if needed)
      final cachedPin = await BiometricService.getPin();
      if (cachedPin != null && cachedPin == _pinCode) {
        BiometricService.lastSuccessfulAuthAt = DateTime.now();
        if (session.isAuthenticated && !session.tokenNeedsRefresh) {
          if (mounted) session.unlock();
          return;
        }
        final refreshed = await session.refreshAccessToken();
        if (mounted && refreshed) {
          session.unlock();
          return;
        }
        final ok = await session.loginWithBiometrics();
        if (mounted && ok) {
          session.unlock();
          return;
        }
        final pinOk = await session.loginWithPin(_pinCode);
        if (mounted && pinOk) {
          session.unlock();
          return;
        }
      }

      // 2. Network PIN Authentication
      final pinOk = await session.loginWithPin(_pinCode);
      if (pinOk && mounted) {
        BiometricService.lastSuccessfulAuthAt = DateTime.now();
        await BiometricService.savePin(_pinCode);
        session.unlock();
        return;
      }

      // 3. Fallback verification if session token was still active
      if (token.isNotEmpty) {
        final service = TransactionPinService(token: token);
        await service.verify(_pinCode);
        await BiometricService.savePin(_pinCode);
        if (mounted) {
          BiometricService.lastSuccessfulAuthAt = DateTime.now();
          session.unlock();
          return;
        }
      }

      // If we reach here, PIN was incorrect
      if (mounted) {
        HapticFeedback.heavyImpact();
        setState(() {
          _pinCode = '';
          _isVerifyingPin = false;
          _errorMessage = 'Incorrect PIN, please try again.';
        });
        _shakeController.forward(from: 0.0);
      }
    } catch (e) {
      if (mounted) {
        HapticFeedback.heavyImpact();
        setState(() {
          _pinCode = '';
          _isVerifyingPin = false;
          _errorMessage = 'Incorrect PIN, please try again.';
        });
        _shakeController.forward(from: 0.0);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (Platform.isAndroid) {
      return Scaffold(
        backgroundColor: isDark ? const Color(0xFF0B1120) : const Color(0xFFF2F2F7),
        body: AndroidNativeSubpage(
          viewType: 'com.vtu.native_android/app_lock_view',
          payload: {
            'isDark': isDark,
            'primaryHex': AppConfig.primaryHex,
            'appName': AppConfig.appName,
            'logoAsset': AppConfig.logoAssetPath,
            'hasBiometrics': _hasBiometrics,
            'verifying': _isVerifyingPin,
            'errorMessage': _errorMessage ?? '',
          },
          onAction: (action, args) async {
            final inner = args['args'] is Map
                ? Map<String, dynamic>.from(args['args'] as Map)
                : args;
            switch (action) {
              case 'verifyPin':
                _pinCode = (inner['pin'] ?? '').toString();
                await _verifyPinCode();
                break;
              case 'biometric':
                _triggerBiometrics();
                break;
              case 'signOut':
                await context.read<SessionController>().logout();
                break;
            }
          },
        ),
      );
    }

    if (IosNativeBridge.isIos && !_nativeLockFallback) {
      return Scaffold(
        backgroundColor: isDark ? const Color(0xFF0A0F1D) : const Color(0xFFF8FAFC),
        body: ConcentricCirclesBg(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF131B2E) : Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Image.asset(AppConfig.logoAssetPath, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0F1D) : const Color(0xFFF2F2F7),
      body: ConcentricCirclesBg(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double screenHeight = constraints.maxHeight;
              final bool isCompact = screenHeight < 720;
              final bool isVeryCompact = screenHeight < 620;

              // Responsive dimensions calculated smoothly per device size
              final double topSpacing = isVeryCompact ? 16.0 : (isCompact ? 28.0 : 44.0);
              final double logoSize = isVeryCompact ? 56.0 : (isCompact ? 64.0 : 72.0);
              final double logoImageSize = isVeryCompact ? 36.0 : (isCompact ? 40.0 : 46.0);
              final double logoRadius = isVeryCompact ? 16.0 : 20.0;
              final double headerGap = isVeryCompact ? 10.0 : (isCompact ? 14.0 : 18.0);
              final double titleFontSize = isVeryCompact ? 19.0 : (isCompact ? 21.0 : 22.0);
              final double subtitleFontSize = isVeryCompact ? 13.0 : 14.0;
              final double dotsGap = isVeryCompact ? 16.0 : (isCompact ? 22.0 : 30.0);
              final double buttonSize = isVeryCompact ? 58.0 : (isCompact ? 66.0 : 74.0);
              final double buttonFontSize = isVeryCompact ? 23.0 : (isCompact ? 25.0 : 28.0);
              final double keypadIconSize = isVeryCompact ? 20.0 : (isCompact ? 22.0 : 24.0);
              final double keypadRowGap = isVeryCompact ? 10.0 : (isCompact ? 12.0 : 16.0);
              final double bottomPadding = isVeryCompact ? 12.0 : (isCompact ? 16.0 : 22.0);

              return SingleChildScrollView(
                physics: isCompact ? const BouncingScrollPhysics() : const NeverScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Top Section: Official MELE DATA Logo & Header
                      Column(
                        children: [
                          SizedBox(height: topSpacing),
                          
                          // Official MELE DATA Logo Card
                          Center(
                            child: Container(
                              width: logoSize,
                              height: logoSize,
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                                borderRadius: BorderRadius.circular(logoRadius),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
                                    blurRadius: 16,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Hero(
                                  tag: 'axis-logo',
                                  child: Image.asset(
                                    AppConfig.logoAssetPath,
                                    width: logoImageSize,
                                    height: logoImageSize,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: headerGap),

                          // Main Title
                          Text(
                            '${AppConfig.appName} is locked',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              fontSize: titleFontSize,
                              color: isDark ? Colors.white : const Color(0xFF0F172A),
                              letterSpacing: -0.4,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          
                          // Subtitle or Error Message
                          if (_errorMessage != null)
                            Text(
                              _errorMessage!,
                              style: GoogleFonts.plusJakartaSans(
                                color: const Color(0xFFEF4444),
                                fontSize: subtitleFontSize,
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            )
                          else
                            Text(
                              'Enter your PIN to unlock.',
                              style: GoogleFonts.plusJakartaSans(
                                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                                fontSize: subtitleFontSize,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),

                          SizedBox(height: dotsGap),

                          // Responsive PIN Indicator Dots
                          AnimatedBuilder(
                            animation: _shakeAnimation,
                            builder: (context, child) {
                              return Transform.translate(
                                offset: Offset(_shakeAnimation.value, 0.0),
                                child: child,
                              );
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(4, (index) {
                                final active = index < _pinCode.length;
                                final hasError = _errorMessage != null;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  curve: Curves.easeOutBack,
                                  margin: EdgeInsets.symmetric(horizontal: isVeryCompact ? 8 : 10),
                                  width: active ? (isVeryCompact ? 14 : 16) : (isVeryCompact ? 12 : 14),
                                  height: active ? (isVeryCompact ? 14 : 16) : (isVeryCompact ? 12 : 14),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: hasError
                                        ? const Color(0xFFEF4444)
                                        : (active
                                            ? theme.colorScheme.primary
                                            : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1))),
                                  ),
                                );
                              }),
                            ),
                          ),
                        ],
                      ),

                      // Responsive Tactile Keypad Section (Constrained for tablets/foldables & compact phones)
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 360),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    _KeypadButton(
                                      number: '1',
                                      size: buttonSize,
                                      fontSize: buttonFontSize,
                                      onTap: () => _handleKeyPress('1'),
                                    ),
                                    _KeypadButton(
                                      number: '2',
                                      size: buttonSize,
                                      fontSize: buttonFontSize,
                                      onTap: () => _handleKeyPress('2'),
                                    ),
                                    _KeypadButton(
                                      number: '3',
                                      size: buttonSize,
                                      fontSize: buttonFontSize,
                                      onTap: () => _handleKeyPress('3'),
                                    ),
                                  ],
                                ),
                                SizedBox(height: keypadRowGap),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    _KeypadButton(
                                      number: '4',
                                      size: buttonSize,
                                      fontSize: buttonFontSize,
                                      onTap: () => _handleKeyPress('4'),
                                    ),
                                    _KeypadButton(
                                      number: '5',
                                      size: buttonSize,
                                      fontSize: buttonFontSize,
                                      onTap: () => _handleKeyPress('5'),
                                    ),
                                    _KeypadButton(
                                      number: '6',
                                      size: buttonSize,
                                      fontSize: buttonFontSize,
                                      onTap: () => _handleKeyPress('6'),
                                    ),
                                  ],
                                ),
                                SizedBox(height: keypadRowGap),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    _KeypadButton(
                                      number: '7',
                                      size: buttonSize,
                                      fontSize: buttonFontSize,
                                      onTap: () => _handleKeyPress('7'),
                                    ),
                                    _KeypadButton(
                                      number: '8',
                                      size: buttonSize,
                                      fontSize: buttonFontSize,
                                      onTap: () => _handleKeyPress('8'),
                                    ),
                                    _KeypadButton(
                                      number: '9',
                                      size: buttonSize,
                                      fontSize: buttonFontSize,
                                      onTap: () => _handleKeyPress('9'),
                                    ),
                                  ],
                                ),
                                SizedBox(height: keypadRowGap),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Biometric Action button
                                    _KeypadIconButton(
                                      icon: Icons.fingerprint_rounded,
                                      color: theme.colorScheme.primary,
                                      size: buttonSize,
                                      iconSize: keypadIconSize,
                                      onTap: _hasBiometrics ? _triggerBiometrics : null,
                                    ),
                                    _KeypadButton(
                                      number: '0',
                                      size: buttonSize,
                                      fontSize: buttonFontSize,
                                      onTap: () => _handleKeyPress('0'),
                                    ),
                                    // Backspace Button with Long-press clear
                                    _KeypadIconButton(
                                      icon: Icons.backspace_outlined,
                                      size: buttonSize,
                                      iconSize: keypadIconSize,
                                      onTap: _handleBackspace,
                                      onLongPress: _handleClearAll,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Bottom Sign Out Action
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: bottomPadding),
                        child: TextButton(
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            context.read<SessionController>().logout();
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                          ),
                          child: Text(
                            'Sign out instead',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: isVeryCompact ? 13.0 : 14.0,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// Shake animation tween for incorrect PIN entry feedback
class _ShakeTween extends Tween<double> {
  _ShakeTween({super.begin, super.end});
  @override
  double lerp(double t) {
    return begin! + (end! - begin!) * math.sin(t * 3 * math.pi);
  }
}

// Clean Tactile Keypad Button with Real Material Ripple & Adaptive Size
class _KeypadButton extends StatelessWidget {
  const _KeypadButton({
    required this.number,
    required this.onTap,
    this.size = 74.0,
    this.fontSize = 28.0,
  });

  final String number;
  final VoidCallback onTap;
  final double size;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        customBorder: const CircleBorder(),
        splashColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
        highlightColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            border: Border.all(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Text(
              number,
              style: GoogleFonts.plusJakartaSans(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Clean Keypad Icon Button (For Backspace & Biometrics) with Adaptive Size
class _KeypadIconButton extends StatelessWidget {
  const _KeypadIconButton({
    required this.icon,
    this.color,
    this.onTap,
    this.onLongPress,
    this.size = 74.0,
    this.iconSize = 24.0,
  });

  final IconData icon;
  final Color? color;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (onTap == null) {
      return SizedBox(width: size, height: size);
    }

    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap!();
        },
        onLongPress: onLongPress != null
            ? () {
                HapticFeedback.mediumImpact();
                onLongPress!();
              }
            : null,
        customBorder: const CircleBorder(),
        splashColor: isDark ? Colors.white12 : Colors.black12,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            border: Border.all(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Icon(
              icon,
              size: iconSize,
              color: color ?? (isDark ? Colors.white70 : const Color(0xFF64748B)),
            ),
          ),
        ),
      ),
    );
  }
}
