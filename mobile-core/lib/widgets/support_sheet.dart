import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../services/ios_native_bridge.dart';

class SupportSheet {
  static Future<void> show(
    BuildContext context, {
    String? appName,
    String? whatsapp,
    String? email,
    String? phone,
  }) async {
    final effectiveApp = (appName ?? AppConfig.appName).trim();
    final effectiveWa = (whatsapp ?? AppConfig.supportWhatsApp).trim();
    final effectiveEmail = (email ?? AppConfig.supportEmail).trim();
    final effectivePhone = (phone ?? AppConfig.supportPhone).trim();

    if (IosNativeBridge.isIos) {
      final shown = await IosNativeBridge.showSupportSheet(
        appName: effectiveApp,
        whatsapp: effectiveWa,
        email: effectiveEmail,
        phone: effectivePhone,
      );
      if (shown) return;
    }

    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _AndroidSupportSheetBody(
        appName: effectiveApp,
        whatsapp: effectiveWa,
        email: effectiveEmail,
        phone: effectivePhone,
      ),
    );
  }
}

class _AndroidSupportSheetBody extends StatelessWidget {
  final String appName;
  final String whatsapp;
  final String email;
  final String phone;

  const _AndroidSupportSheetBody({
    required this.appName,
    required this.whatsapp,
    required this.email,
    required this.phone,
  });

  Future<void> _open(BuildContext context, Uri uri) async {
    HapticFeedback.lightImpact();
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open support link.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final bg = isDark ? const Color(0xFF131B2E) : const Color(0xFFF2F2F7);
    final cardBg = isDark ? const Color(0xFF1C2538) : Colors.white;

    final cleanWa = whatsapp.replaceAll(RegExp(r'[^0-9]'), '');
    final normWa = cleanWa.startsWith('0') ? '234${cleanWa.substring(1)}' : cleanWa;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black26,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Done'),
                  ),
                  Text(
                    'Help & Support',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(width: 64),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFF25D366).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.support_agent_rounded,
                        color: Color(0xFF25D366),
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$appName Support',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.white : const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Fast assistance via WhatsApp, phone, or email',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.white60 : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    if (normWa.isNotEmpty)
                      ListTile(
                        leading: const Icon(Icons.chat_rounded, color: Color(0xFF25D366)),
                        title: const Text(
                          'Chat on WhatsApp',
                          style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF16A34A)),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.of(context).pop();
                          _open(context, Uri.parse('https://wa.me/$normWa'));
                        },
                      ),
                    if (normWa.isNotEmpty && (phone.isNotEmpty || email.isNotEmpty))
                      Divider(height: 1, indent: 56, color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
                    if (phone.isNotEmpty)
                      ListTile(
                        leading: Icon(Icons.phone_rounded, color: primary),
                        title: Text(
                          'Call $phone',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.of(context).pop();
                          final digits = phone.replaceAll(RegExp(r'[^0-9+]'), '');
                          _open(context, Uri.parse('tel:$digits'));
                        },
                      ),
                    if (phone.isNotEmpty && email.isNotEmpty)
                      Divider(height: 1, indent: 56, color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
                    if (email.isNotEmpty)
                      ListTile(
                        leading: Icon(Icons.email_rounded, color: primary),
                        title: Text(
                          email,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.of(context).pop();
                          _open(context, Uri.parse('mailto:$email'));
                        },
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
