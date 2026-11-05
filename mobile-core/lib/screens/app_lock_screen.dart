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
    final bioEnabled = await BiometricService.isAppLockEnabled;
    final availability = await BiometricService.getAvailability();
    if (bioEnabled && availability.ready) {
      if (mounted) {
        setState(() {
          _hasBiometrics = true;
        });
      }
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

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
                      // Top Section: MELE DATA Logo & Header
                      Column(
                        children: [
                          const SizedBox(height: 48),
                          
                          // Official MELE DATA Logo Card
                          Center(
                            child: Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                                borderRadius: BorderRadius.circular(20),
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
                                    width: 46,
                                    height: 46,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Main Title
                          Text(
                            '${AppConfig.appName} is locked',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              fontSize: 22,
                              color: isDark ? Colors.white : const Color(0xFF0F172A),
                              letterSpacing: -0.4,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          
                          // Subtitle or Error Message
                          if (_errorMessage != null)
                            Text(
                              _errorMessage!,
                              style: GoogleFonts.plusJakartaSans(
                                color: const Color(0xFFEF4444),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            )
                          else
                            Text(
                              'Enter your PIN to unlock.',
                              style: GoogleFonts.plusJakartaSans(
                                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),

                          const SizedBox(height: 32),

                          // Clean PIN Indicator Dots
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
                                  margin: const EdgeInsets.symmetric(horizontal: 10),
                                  width: active ? 16 : 14,
                                  height: active ? 16 : 14,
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

                      // Tactile Keypad Section
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _KeypadButton(number: '1', onTap: () => _handleKeyPress('1')),
                                _KeypadButton(number: '2', onTap: () => _handleKeyPress('2')),
                                _KeypadButton(number: '3', onTap: () => _handleKeyPress('3')),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _KeypadButton(number: '4', onTap: () => _handleKeyPress('4')),
                                _KeypadButton(number: '5', onTap: () => _handleKeyPress('5')),
                                _KeypadButton(number: '6', onTap: () => _handleKeyPress('6')),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _KeypadButton(number: '7', onTap: () => _handleKeyPress('7')),
                                _KeypadButton(number: '8', onTap: () => _handleKeyPress('8')),
                                _KeypadButton(number: '9', onTap: () => _handleKeyPress('9')),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Biometric Action button
                                _KeypadIconButton(
                                  icon: Icons.fingerprint_rounded,
                                  color: theme.colorScheme.primary,
                                  onTap: _hasBiometrics ? _triggerBiometrics : null,
                                ),
                                _KeypadButton(number: '0', onTap: () => _handleKeyPress('0')),
                                // Backspace Button with Long-press clear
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
                        padding: const EdgeInsets.symmetric(vertical: 24),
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
                              fontSize: 14,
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

// Clean Tactile Keypad Button with Real Material Ripple & Subtle Card Border
class _KeypadButton extends StatelessWidget {
  const _KeypadButton({
    required this.number,
    required this.onTap,
  });

  final String number;
  final VoidCallback onTap;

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
          width: 76,
          height: 76,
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
                fontSize: 28,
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

// Clean Keypad Icon Button (For Backspace & Biometrics)
class _KeypadIconButton extends StatelessWidget {
  const _KeypadIconButton({
    required this.icon,
    this.color,
    this.onTap,
    this.onLongPress,
  });

  final IconData icon;
  final Color? color;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
        splashColor: isDark ? Colors.white12 : Colors.black12,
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
              size: 24,
              color: color ?? (isDark ? Colors.white70 : const Color(0xFF64748B)),
            ),
          ),
        ),
      ),
    );
  }
}
