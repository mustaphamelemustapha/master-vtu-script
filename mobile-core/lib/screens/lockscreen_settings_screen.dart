import 'dart:io' show Platform;
import '../config.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../state/session.dart';
import '../services/biometric_service.dart';
import '../services/ios_native_bridge.dart';
import '../widgets/android_native_subpage.dart';
import '../widgets/concentric_circles_bg.dart';
import '../widgets/glass_card.dart';
import '../widgets/ios_native_subpage.dart';

import '../utils/fast_route.dart';
import '../services/api_client.dart';
import '../services/transaction_pin_service.dart';
import '../widgets/pin_entry_sheet.dart';
import 'change_pin_screen.dart';
import 'set_pin_screen.dart';

class LockscreenSettingsScreen extends StatefulWidget {
  const LockscreenSettingsScreen({super.key});
  static const String route = '/lockscreen-settings';

  @override
  State<LockscreenSettingsScreen> createState() => _LockscreenSettingsScreenState();
}

class _LockscreenSettingsScreenState extends State<LockscreenSettingsScreen> {
  bool _biometricEnabled = false;
  bool _txAuthEnabled = false;
  bool _biometricBusy = false;
  String _biometricLabel = 'Biometrics';

  @override
  void initState() {
    super.initState();
    _loadBiometricState();
  }

  Future<void> _loadBiometricState() async {
    final bioEnabled = await BiometricService.isAppLockEnabled;
    final txEnabled = await BiometricService.isTransactionAuthEnabled;
    final label = await BiometricService.getBiometricLabel();
    if (!mounted) return;
    setState(() {
      _biometricEnabled = bioEnabled;
      _txAuthEnabled = txEnabled;
      _biometricLabel = label;
    });
  }

  Future<void> _openSwiftUISecuritySheet() async {
    final res = await IosNativeBridge.showSecuritySheet(
      appLock: _biometricEnabled,
      txAuth: _txAuthEnabled,
      biometricLabel: _biometricLabel,
      primaryHex: AppConfig.primaryHex,
    );
    if (res == null || !mounted) return;
    final nextAppLock = res['appLock'] ?? _biometricEnabled;
    final nextTxAuth = res['txAuth'] ?? _txAuthEnabled;
    if (nextAppLock != _biometricEnabled) {
      await _toggleBiometric(nextAppLock);
    }
    await BiometricService.setTransactionAuthEnabled(nextTxAuth);
    if (mounted) {
      setState(() => _txAuthEnabled = nextTxAuth);
    }
  }

  Future<void> _toggleBiometric(bool value) async {
    if (_biometricBusy) return;
    final session = context.read<SessionController>();
    
    // If they want to disable it
    if (!value) {
      setState(() => _biometricBusy = true);
      try {
        await BiometricService.setAppLockEnabled(false);
        await BiometricService.deletePin();
        await session.disableBiometrics();
        if (!mounted) return;
        setState(() => _biometricEnabled = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Biometric unlock disabled.')),
        );
      } finally {
        if (mounted) setState(() => _biometricBusy = false);
      }
      return;
    }

    setState(() => _biometricBusy = true);
    try {
      final availability = await BiometricService.getAvailability();
      if (!availability.ready) {
        String message = 'Biometric unlock is not available on this device.';
        if (!availability.supported) {
          message = 'This device does not support biometrics or device screen lock.';
        } else if (!availability.canCheck || !availability.hasEnrolled) {
          message = 'No fingerprint/face is set. Add one in your phone settings, then try again.';
        } else if (availability.error != null && availability.error!.trim().isNotEmpty) {
          message = availability.error!.trim();
        }
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
        return;
      }

      final authenticated = await BiometricService.authenticate(
        reason: 'Authenticate to enable biometric unlock',
      );
      if (authenticated) {
        if (!mounted) return;
        final token = (session.token ?? '').trim();
        if (token.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Session expired. Please log in again.')),
          );
          return;
        }

        final pinService = TransactionPinService(token: token);

        try {
          final status = await pinService.status();
          if (!status.isSet) {
            if (!mounted) return;
            await showDialog(
              context: context,
              builder: (context) {
                return AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  title: const Text('Setup PIN first'),
                  content: const Text(
                    'You need a transaction PIN before you can use biometric unlock.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          FastRoute(page: const SetPinScreen()),
                        );
                      },
                      child: const Text('Create PIN'),
                    ),
                  ],
                );
              },
            );
            return;
          }
        } catch (e) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Unable to verify PIN status: ${e.toString()}')),
          );
          return;
        }

        if (!mounted) return;

        final pin = await PinEntrySheet.show(
          context,
          title: 'Enter Transaction PIN',
          subtitle: 'Verify your PIN to secure biometric unlock.',
          confirmLabel: 'Verify',
          pinLength: 4,
          onSubmit: (val) async {
            try {
              await pinService.verify(val);
              return null; // success
            } on ApiException catch (e) {
              if (e.statusCode == 401 || e.statusCode == 403 || e.statusCode == 423 || e.statusCode == 429) {
                return 'Incorrect PIN, try again.';
              }
              return e.message;
            } catch (e) {
              return e.toString();
            }
          },
        );

        if (pin == null) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Biometric activation cancelled.')),
          );
          return;
        }

        await BiometricService.savePin(pin);
        await BiometricService.setAppLockEnabled(true);
        await session.enableBiometrics();
        await session.setSecurityPreference('max');
        
        if (!mounted) return;
        setState(() => _biometricEnabled = true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$_biometricLabel unlock enabled.')),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Biometric verification was not completed. Try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _biometricBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final session = context.watch<SessionController>();
    final isAppLockEnabled = session.securityPreference == 'max';
    final primaryColor = theme.colorScheme.primary;

    if (IosNativeBridge.isIos || Platform.isAndroid) {
      final primaryHex =
          '#${primaryColor.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
      final payload = <String, dynamic>{
        'primaryHex': primaryHex,
        'isDark': isDark,
        'appLockEnabled': _biometricEnabled,
        'txAuthEnabled': _txAuthEnabled,
        'biometricLabel': _biometricLabel,
        'busy': _biometricBusy,
      };
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: isDark ? const Color(0xFF0B1120) : const Color(0xFFF2F2F7),
          body: SafeArea(
            bottom: false,
            child: IosNativeBridge.isIos
                ? IosNativeSubpage(
                    viewType: 'com.vtu.native_ios/lockscreen_view',
                    payload: payload,
                    onAction: (action, args) async {
                      switch (action) {
                        case 'back':
                          Navigator.pop(context);
                          break;
                        case 'toggleAppLock':
                          await _toggleBiometric(args['enabled'] == true);
                          break;
                        case 'toggleTxAuth':
                          final next = args['enabled'] == true;
                          await BiometricService.setTransactionAuthEnabled(next);
                          if (mounted) setState(() => _txAuthEnabled = next);
                          break;
                        case 'managePin':
                          Navigator.push(context, FastRoute(page: const ChangePinScreen()));
                          break;
                      }
                    },
                  )
                : AndroidNativeSubpage(
                    viewType: 'com.vtu.native_android/lockscreen_view',
                    payload: payload,
                    onAction: (action, args) async {
                      switch (action) {
                        case 'back':
                          Navigator.pop(context);
                          break;
                        case 'toggleAppLock':
                          await _toggleBiometric(args['enabled'] == true);
                          break;
                        case 'toggleTxAuth':
                          final next = args['enabled'] == true;
                          await BiometricService.setTransactionAuthEnabled(next);
                          if (mounted) setState(() => _txAuthEnabled = next);
                          break;
                        case 'managePin':
                          Navigator.push(context, FastRoute(page: const ChangePinScreen()));
                          break;
                      }
                    },
                  ),
          ),
        ),
      );
    }

    return Scaffold(
      body: ConcentricCirclesBg(
        child: SafeArea(
          child: Column(
            children: [
              // Custom App Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E293B) : Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Icon(
                          Icons.chevron_left_rounded,
                          size: 24,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Center(
                        child: Text(
                          'Lockscreen',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 40), // Balance the back button
                  ],
                ),
              ),
              
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  children: [
                    // Setting Card 1: Master Lock Screen Toggle
                    GlassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Require unlock to open ${AppConfig.appName}',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          ),
                          Switch.adaptive(
                            value: isAppLockEnabled,
                            onChanged: (val) async {
                              final newPref = val ? 'max' : 'smart';
                              await session.setSecurityPreference(newPref);
                              if (!val) {
                                await BiometricService.setAppLockEnabled(false);
                                if (mounted) setState(() => _biometricEnabled = false);
                              } else {
                                final availability = await BiometricService.getAvailability();
                                if (availability.ready) {
                                  await BiometricService.setAppLockEnabled(true);
                                  if (mounted) setState(() => _biometricEnabled = true);
                                }
                              }
                            },
                            activeColor: primaryColor,
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 12, right: 12, top: 12, bottom: 24),
                      child: Text(
                        'Lock ${AppConfig.appName} every time you leave or minimize it. Unlock with $_biometricLabel or your transaction PIN.',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: isDark ? const Color(0xFF94A3B8) : Colors.black54,
                        ),
                      ),
                    ),

                    // Setting Card 2 (Biometrics)
                    GlassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Unlock with $_biometricLabel',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          ),
                          Switch.adaptive(
                            value: _biometricEnabled,
                            onChanged: _biometricBusy ? null : (val) async {
                              await _toggleBiometric(val);
                            },
                            activeColor: primaryColor,
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 12, right: 12, top: 12, bottom: 24),
                      child: Text(
                        'Use $_biometricLabel to unlock instantly instead of typing your 4-digit PIN.',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: isDark ? const Color(0xFF94A3B8) : Colors.black54,
                        ),
                      ),
                    ),

                    // Setting Card 3 (Pay with Biometrics)
                    GlassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Pay with $_biometricLabel',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          ),
                          Switch.adaptive(
                            value: _txAuthEnabled,
                            onChanged: _biometricBusy
                                ? null
                                : (val) async {
                                    if (val && !_biometricEnabled) {
                                      await _toggleBiometric(true);
                                    }
                                    await BiometricService.setTransactionAuthEnabled(val);
                                    if (mounted) {
                                      setState(() => _txAuthEnabled = val);
                                    }
                                  },
                            activeColor: primaryColor,
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 12, right: 12, top: 12),
                      child: Text(
                        'Confirm data, airtime, and bill purchases directly with $_biometricLabel.',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: isDark ? const Color(0xFF94A3B8) : Colors.black54,
                        ),
                      ),
                    ),
                    if (IosNativeBridge.isIos) ...[
                      const SizedBox(height: 24),
                      OutlinedButton.icon(
                        onPressed: _openSwiftUISecuritySheet,
                        icon: const Icon(Icons.tune_rounded),
                        label: const Text('Open Native iOS Security Sheet'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
