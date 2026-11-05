import '../config.dart';

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../state/session.dart';
import '../widgets/concentric_circles_bg.dart';
import '../services/biometric_service.dart';
import '../services/transaction_pin_service.dart';

class SlateColors {
  static const Color slate = Color(0xFF64748B);
  static const Color shade50 = Color(0xFFF8FAFC);
  static const Color shade100 = Color(0xFFF1F5F9);
  static const Color shade200 = Color(0xFFE2E8F0);
  static const Color shade300 = Color(0xFFCBD5E1);
  static const Color shade400 = Color(0xFF94A3B8);
  static const Color shade500 = Color(0xFF64748B);
  static const Color shade600 = Color(0xFF475569);
  static const Color shade700 = Color(0xFF334155);
  static const Color shade900 = Color(0xFF0F172A);
}

class AppLockScreen extends StatefulWidget {
  const AppLockScreen({super.key});

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> with SingleTickerProviderStateMixin {
  String _pinCode = '';
  bool _checkingBiometrics = false;
  bool _hasBiometrics = false;
  bool _isVerifyingPin = false;
  String? _errorMessage;

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.didChangeDependencies();
    super.initState();
    
    // Set up shake animation for incorrect PIN feedback
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _shakeAnimation = _ShakeTween(begin: 0.0, end: 24.0)
        .animate(_shakeController);

    _checkAndTriggerBiometrics();
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _checkAndTriggerBiometrics() async {
    final bioEnabled = await BiometricService.isAppLockEnabled;
    final availability = await BiometricService.getAvailability();
    if (bioEnabled && availability.ready) {
      if (mounted) {
        setState(() {
          _hasBiometrics = true;
        });
      }
      // Automatically trigger biometrics without asking
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _triggerBiometrics();
      });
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
        final session = context.read<SessionController>();
        if (session.isAuthenticated) {
          session.unlock();
        } else {
          final ok = await session.loginWithBiometrics();
          if (mounted) {
            if (ok) {
              session.unlock();
            } else {
              setState(() => _errorMessage = 'Session expired. Please sign in again.');
            }
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = 'Biometric authentication failed.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _checkingBiometrics = false;
        });
      }
    }
  }

  void _handleKeyPress(String value) {
    if (_isVerifyingPin || _pinCode.length >= 4) return;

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
      // 1. Instant Local Verification
      final cachedPin = await BiometricService.getPin();
      if (cachedPin != null && cachedPin == _pinCode) {
        if (session.isAuthenticated) {
          if (mounted) session.unlock();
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

  String _getUserGreeting(SessionController session) {
    final user = session.user;
    if (user != null) {
      final name = (user['full_name'] ?? user['name'] ?? user['first_name'] ?? '').toString().trim();
      if (name.isNotEmpty) {
        final firstName = name.split(' ').first;
        return 'Welcome back, $firstName';
      }
    }
    return 'Welcome back';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final session = context.watch<SessionController>();

    return Scaffold(
      body: ConcentricCirclesBg(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          const SizedBox(height: 36),
                          
                          // Hero Logo with Ambient Glow & Security Badge
                          Center(
                            child: Stack(
                              alignment: Alignment.bottomRight,
                              children: [
                                Container(
                                  width: 72,
                                  height: 72,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: isDark
                                          ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                                          : [Colors.white, const Color(0xFFF1F5F9)],
                                    ),
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: primaryColor.withValues(alpha: isDark ? 0.25 : 0.12),
                                        blurRadius: 20,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Hero(
                                      tag: 'axis-logo',
                                      child: Image.asset(
                                        AppConfig.logoAssetPath,
                                        width: 44,
                                        height: 44,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: primaryColor,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isDark ? const Color(0xFF0A0D14) : Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.lock_rounded,
                                    color: Colors.white,
                                    size: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Main Welcome Title
                          Text(
                            _getUserGreeting(session),
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              fontSize: 24,
                              color: isDark ? Colors.white : SlateColors.shade900,
                              letterSpacing: -0.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          
                          // Subtitle or Alert Feedback
                          if (_errorMessage != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFFEF4444).withValues(alpha: 0.25),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    size: 16,
                                    color: Color(0xFFEF4444),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _errorMessage!,
                                    style: GoogleFonts.plusJakartaSans(
                                      color: const Color(0xFFEF4444),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            Text(
                              'Enter your 4-digit PIN to access ${AppConfig.appName}',
                              style: GoogleFonts.plusJakartaSans(
                                color: isDark ? SlateColors.shade400 : SlateColors.shade500,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),

                          const SizedBox(height: 28),

                          // PIN Indicator Dots with Elastic Scaling & Glow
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
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeOutBack,
                                  margin: const EdgeInsets.symmetric(horizontal: 10),
                                  width: active ? 18 : 16,
                                  height: active ? 18 : 16,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: hasError
                                        ? const Color(0xFFEF4444)
                                        : (active
                                            ? primaryColor
                                            : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9))),
                                    border: Border.all(
                                      color: hasError
                                          ? const Color(0xFFEF4444)
                                          : (active
                                              ? primaryColor
                                              : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1))),
                                      width: 2.0,
                                    ),
                                    boxShadow: active
                                        ? [
                                            BoxShadow(
                                              color: (hasError ? const Color(0xFFEF4444) : primaryColor).withValues(alpha: 0.4),
                                              blurRadius: 10,
                                              spreadRadius: 2,
                                            ),
                                          ]
                                        : [],
                                  ),
                                  child: _isVerifyingPin && active
                                      ? const Center(
                                          child: SizedBox(
                                            width: 8,
                                            height: 8,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 1.5,
                                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                            ),
                                          ),
                                        )
                                      : null,
                                );
                              }),
                            ),
                          ),
                        ],
                      ),

                      // Tactile Keypad Section (Apple Pay / PalmPay / Kuda Style)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 36),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _KeypadButton(number: '1', letters: '', onTap: () => _handleKeyPress('1')),
                                _KeypadButton(number: '2', letters: 'A B C', onTap: () => _handleKeyPress('2')),
                                _KeypadButton(number: '3', letters: 'D E F', onTap: () => _handleKeyPress('3')),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _KeypadButton(number: '4', letters: 'G H I', onTap: () => _handleKeyPress('4')),
                                _KeypadButton(number: '5', letters: 'J K L', onTap: () => _handleKeyPress('5')),
                                _KeypadButton(number: '6', letters: 'M N O', onTap: () => _handleKeyPress('6')),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _KeypadButton(number: '7', letters: 'P Q R S', onTap: () => _handleKeyPress('7')),
                                _KeypadButton(number: '8', letters: 'T U V', onTap: () => _handleKeyPress('8')),
                                _KeypadButton(number: '9', letters: 'W X Y Z', onTap: () => _handleKeyPress('9')),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Biometric Action button
                                _KeypadIconButton(
                                  icon: Icons.fingerprint_rounded,
                                  color: primaryColor,
                                  backgroundColor: primaryColor.withValues(alpha: 0.1),
                                  onTap: _hasBiometrics ? _triggerBiometrics : null,
                                ),
                                _KeypadButton(number: '0', letters: '+', onTap: () => _handleKeyPress('0')),
                                // Delete / Backspace button with Long-Press Clear
                                _KeypadIconButton(
                                  icon: Icons.backspace_outlined,
                                  onTap: _handleBackspace,
                                  onLongPress: _handleClearAll,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Bottom Sign Out Action
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: TextButton.icon(
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            context.read<SessionController>().logout();
                          },
                          icon: Icon(
                            Icons.logout_rounded,
                            size: 16,
                            color: isDark ? Colors.white54 : SlateColors.shade500,
                          ),
                          label: Text(
                            'Sign out instead',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white54 : SlateColors.shade500,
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

// Custom Tactile Keypad Button with Real Material Ripple & Letters Subtitle
class _KeypadButton extends StatelessWidget {
  const _KeypadButton({
    required this.number,
    required this.letters,
    required this.onTap,
  });

  final String number;
  final String letters;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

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
        splashColor: theme.colorScheme.primary.withValues(alpha: 0.15),
        highlightColor: theme.colorScheme.primary.withValues(alpha: 0.08),
        child: Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            border: Border.all(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              width: 1.2,
            ),
            boxShadow: isDark
                ? []
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                number,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 27,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : SlateColors.shade900,
                  height: 1.1,
                ),
              ),
              if (letters.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    letters,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.8,
                      color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                    ),
                  ),
                )
              else
                const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

// Custom Tactile Icon Button (For Backspace & Biometric Trigger)
class _KeypadIconButton extends StatelessWidget {
  const _KeypadIconButton({
    required this.icon,
    this.color,
    this.backgroundColor,
    this.onTap,
    this.onLongPress,
  });

  final IconData icon;
  final Color? color;
  final Color? backgroundColor;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (onTap == null) {
      return const SizedBox(width: 76, height: 76);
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
        splashColor: (color ?? theme.colorScheme.primary).withValues(alpha: 0.15),
        highlightColor: (color ?? theme.colorScheme.primary).withValues(alpha: 0.08),
        child: Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: backgroundColor ?? (isDark ? const Color(0xFF1E293B).withValues(alpha: 0.5) : const Color(0xFFF8FAFC)),
            border: Border.all(
              color: isDark ? const Color(0xFF334155).withValues(alpha: 0.6) : const Color(0xFFE2E8F0),
              width: 1.2,
            ),
          ),
          child: Center(
            child: Icon(
              icon,
              size: 26,
              color: color ?? (isDark ? Colors.white70 : SlateColors.shade600),
            ),
          ),
        ),
      ),
    );
  }
}
