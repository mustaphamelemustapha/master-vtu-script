import 'dart:io' show Platform;
import '../config.dart';

import 'package:flutter/material.dart';
import '../utils/fast_route.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/ios_native_bridge.dart';
import '../state/session.dart';
import '../theme/axis_tokens.dart';
import '../widgets/android_native_subpage.dart';
import '../widgets/concentric_circles_bg.dart';
import '../widgets/glass_card.dart';
import '../widgets/ios_native_subpage.dart';
import '../widgets/primary_button.dart';
import '../services/transaction_pin_service.dart';
import '../services/biometric_service.dart';
import '../widgets/pin_entry_sheet.dart';

import 'change_password_screen.dart';
import 'change_pin_screen.dart';
import 'set_pin_screen.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  bool? _isPinSet;

  @override
  void initState() {
    super.initState();
    _fetchPinStatus();
  }

  Future<void> _fetchPinStatus() async {
    final session = context.read<SessionController>();
    final token = session.token ?? '';
    if (token.isNotEmpty) {
      final status = await TransactionPinService(token: token).statusOrNull();
      if (mounted) {
        setState(() => _isPinSet = status?.isSet);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (IosNativeBridge.isIos || Platform.isAndroid) {
      final primaryHex =
          '#${Theme.of(context).colorScheme.primary.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
      final payload = <String, dynamic>{
        'primaryHex': primaryHex,
        'isDark': isDark,
        'isPinSet': _isPinSet ?? true,
      };
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: isDark ? const Color(0xFF0B1120) : const Color(0xFFF2F2F7),
          body: SafeArea(
            bottom: false,
            child: IosNativeBridge.isIos
                ? IosNativeSubpage(
                    viewType: 'com.vtu.native_ios/security_view',
                    payload: payload,
                    onAction: (action, _) {
                      switch (action) {
                        case 'back':
                          Navigator.pop(context);
                          break;
                        case 'changePassword':
                          Navigator.push(context, FastRoute(page: const ChangePasswordScreen()));
                          break;
                        case 'managePin':
                          final pinSet = _isPinSet ?? true;
                          Navigator.push(
                            context,
                            FastRoute(page: pinSet ? const ChangePinScreen() : const SetPinScreen()),
                          );
                          break;
                      }
                    },
                  )
                : AndroidNativeSubpage(
                    viewType: 'com.vtu.native_android/security_view',
                    payload: payload,
                    onAction: (action, _) {
                      switch (action) {
                        case 'back':
                          Navigator.pop(context);
                          break;
                        case 'changePassword':
                          Navigator.push(context, FastRoute(page: const ChangePasswordScreen()));
                          break;
                        case 'managePin':
                          final pinSet = _isPinSet ?? true;
                          Navigator.push(
                            context,
                            FastRoute(page: pinSet ? const ChangePinScreen() : const SetPinScreen()),
                          );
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
                          'Security Center',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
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
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                      child: Text(
                        'Access & Authentication',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                        ),
                      ),
                    ),
                    GlassCard(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        children: [
                          _SecurityTile(
                            icon: Icons.password_rounded,
                            title: 'Change Password',
                            subtitle: 'Update your account login password',
                            onTap: () => Navigator.push(
                              context,
                              FastRoute(page: const ChangePasswordScreen()),
                            ),
                          ),
                          const Divider(height: 1, indent: 64, endIndent: 16),
                          _SecurityTile(
                            icon: Icons.dialpad_rounded,
                            title: _isPinSet == false
                                ? 'Set ${AppConfig.appName} PIN'
                                : 'Change ${AppConfig.appName} PIN',
                            subtitle: _isPinSet == false
                                ? 'Create your 4-digit transaction PIN'
                                : 'Update your 4-digit transaction PIN',
                            onTap: () async {
                              if (_isPinSet == false) {
                                await Navigator.push(
                                  context,
                                  FastRoute(page: const SetPinScreen()),
                                );
                              } else {
                                await Navigator.push(
                                  context,
                                  FastRoute(page: const ChangePinScreen()),
                                );
                              }
                              _fetchPinStatus();
                            },
                          ),
                        ],
                      ),
                    ),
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

class _SecurityTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  const _SecurityTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Theme.of(context).colorScheme.primary),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4.0),
        child: Text(
          subtitle,
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ),
      trailing: trailing ?? const Icon(Icons.chevron_right_rounded, color: Colors.grey),
      onTap: onTap,
    );
  }
}
