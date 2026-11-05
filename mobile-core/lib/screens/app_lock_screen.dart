import '../config.dart';

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../state/session.dart';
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
    final session = context.watch<SessionController>();
    final user = session.user ?? session.lastUser;

    final name = (user?['full_name'] ?? user?['name'] ?? user?['first_name'] ?? '').toString().trim();
    final firstName = name.isNotEmpty ? name.split(' ').first : '';
    final profileImageUrl = (user?['profile_picture'] ?? user?['avatar_url'] ?? user?['photo'] ?? '').toString().trim();
    final initials = name.isNotEmpty
        ? name.split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join().toUpperCase()
        : 'MD';

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B1120) : Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top Section: Avatar / Logo & Greeting
                    Column(
                      children: [
                        const SizedBox(height: 32),
                        
                        // Clean User Avatar (or Brand Icon fallback)
                        Center(
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                              image: profileImageUrl.isNotEmpty
                                  ? DecorationImage(
                                      image: NetworkImage(profileImageUrl),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                            ),
                            child: profileImageUrl.isNotEmpty
                                ? null
                                : Center(
                                    child: name.isNotEmpty
                                        ? Text(
                                            initials,
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w800,
                                              color: theme.colorScheme.primary,
                                            ),
                                          )
                                        : Image.asset(
                                            AppConfig.logoAssetPath,
                                            width: 36,
                                            height: 36,
                                            fit: BoxFit.contain,
                                          ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Title
                        Text(
                          firstName.isNotEmpty ? 'Welcome back, $firstName' : 'Welcome back',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 22,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                            letterSpacing: -0.4,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        
                        // Subtitle
                        Text(
                          'Enter your 4-digit PIN',
                          style: GoogleFonts.plusJakartaSans(
                            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 28),

                        // PIN Indicator Dots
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
                                margin: const EdgeInsets.symmetric(horizontal: 10),
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: hasError
                                      ? const Color(0xFFEF4444)
                                      : (active
                                          ? (isDark ? Colors.white : const Color(0xFF0F172A))
                                          : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1))),
                                ),
                              );
                            }),
                          ),
                        ),

                        // Clean inline error feedback
                        if (_errorMessage != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Text(
                              _errorMessage!,
                              style: GoogleFonts.plusJakartaSans(
                                color: const Color(0xFFEF4444),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                        else if (_isVerifyingPin)
                          const Padding(
                            padding: EdgeInsets.only(top: 14),
                            child: SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF64748B)),
                              ),
                            ),
                          ),
                      ],
                    ),

                    // Clean Flat Fintech Keypad (Kuda / Revolut / PalmPay Style)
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
                              // Biometric Button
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

                    // Bottom Sign Out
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

// Authentic Minimalist Keypad Button (Flat, soft, tactile - zero AI clutter)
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
        splashColor: isDark ? Colors.white12 : Colors.black12,
        highlightColor: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.04),
        child: Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
          ),
          child: Center(
            child: Text(
              number,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 26,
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

// Authentic Keypad Icon Button (For Backspace & Biometrics)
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
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
          ),
          child: Center(
            child: Icon(
              icon,
              size: 24,
              color: color ?? (isDark ? Colors.white70 : const Color(0xFF475569)),
            ),
          ),
        ),
      ),
    );
  }
}
