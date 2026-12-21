import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../screens/airtime_screen.dart';
import '../screens/cable_screen.dart';
import '../screens/data_screen.dart';
import '../screens/electricity_screen.dart';
import '../state/session.dart';
import '../widgets/support_sheet.dart';

class RebuyHelper {
  static String _txType(Map<String, dynamic> tx) {
    final raw = (tx['tx_type'] ?? tx['service_type'] ?? tx['type'] ?? tx['category'] ?? '')
        .toString()
        .toLowerCase()
        .trim();
    if (raw.contains('data')) return 'data';
    if (raw.contains('airtime') || raw.contains('vtu')) return 'airtime';
    if (raw.contains('elect') || raw.contains('power') || raw.contains('disco')) return 'electricity';
    if (raw.contains('cable') || raw.contains('tv') || raw.contains('dstv') || raw.contains('gotv') || raw.contains('startimes')) {
      return 'cable';
    }
    final title = (tx['title'] ?? tx['description'] ?? '').toString().toLowerCase();
    if (title.contains('data')) return 'data';
    if (title.contains('airtime')) return 'airtime';
    if (title.contains('electric') || title.contains('meter')) return 'electricity';
    if (title.contains('cable') || title.contains('dstv') || title.contains('gotv')) return 'cable';
    return raw;
  }

  static bool canRebuy(Map<String, dynamic> tx) {
    final t = _txType(tx);
    return t == 'data' || t == 'airtime' || t == 'electricity' || t == 'cable';
  }

  static Future<void> buyAgain(BuildContext context, Map<String, dynamic> tx) async {
    final meta = tx['meta'] is Map
        ? Map<String, dynamic>.from(tx['meta'] as Map)
        : <String, dynamic>{};
    final t = _txType(tx);
    final phone = (tx['phone'] ??
            tx['phone_number'] ??
            tx['recipient'] ??
            meta['phone'] ??
            meta['phone_number'] ??
            '')
        .toString()
        .trim();
    final network = (tx['network'] ?? meta['network'] ?? tx['provider'] ?? meta['provider'] ?? '')
        .toString()
        .trim()
        .toLowerCase();
    final amountRaw = (tx['amount'] ?? meta['amount'] ?? '').toString().replaceAll(RegExp(r'[^0-9.]'), '');

    Widget? target;
    if (t == 'data') {
      final planCode = (meta['plan_code'] ?? meta['planCode'] ?? tx['plan_code'] ?? '').toString().trim();
      target = DataScreen(
        initialPhone: phone.isNotEmpty ? phone : null,
        initialNetwork: network.isNotEmpty ? network : null,
        initialPlanCode: planCode.isNotEmpty ? planCode : null,
      );
    } else if (t == 'airtime') {
      target = AirtimeScreen(
        initialPhone: phone.isNotEmpty ? phone : null,
        initialNetwork: network.isNotEmpty ? network : null,
        initialAmount: amountRaw.isNotEmpty ? amountRaw : null,
      );
    } else if (t == 'electricity') {
      final meter = (tx['meter_number'] ?? meta['meter_number'] ?? meta['meter'] ?? tx['recipient'] ?? '')
          .toString()
          .trim();
      final disco = (meta['disco'] ?? tx['network'] ?? tx['provider'] ?? '').toString().trim().toLowerCase();
      target = ElectricityScreen(
        initialDiscoId: disco.isNotEmpty ? disco : null,
        initialMeterNumber: meter.isNotEmpty ? meter : null,
        initialAmount: amountRaw.isNotEmpty ? amountRaw : null,
      );
    } else if (t == 'cable') {
      final smartcard = (tx['smartcard'] ??
              meta['smartcard_number'] ??
              meta['smartcard'] ??
              meta['iuc'] ??
              tx['recipient'] ??
              '')
          .toString()
          .trim();
      final provider = (meta['provider'] ?? tx['network'] ?? tx['provider'] ?? '').toString().trim().toLowerCase();
      target = CableScreen(
        initialProviderId: provider.isNotEmpty ? provider : null,
        initialSmartcard: smartcard.isNotEmpty ? smartcard : null,
      );
    }

    if (target == null || !context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => target!),
    );
  }

  static Future<void> reportIssue(
    BuildContext context, {
    required String title,
    required String amount,
    required String status,
    required String reference,
    String? details,
  }) async {
    final session = context.read<SessionController>();
    final wa = session.supportWhatsApp.trim().isNotEmpty
        ? session.supportWhatsApp.trim()
        : AppConfig.supportWhatsApp;
    final digits = wa.replaceAll(RegExp(r'\D'), '');
    final normalized = digits.startsWith('0') && digits.length >= 11
        ? '234${digits.substring(1)}'
        : digits;

    final buffer = StringBuffer()
      ..writeln('Hello ${AppConfig.appName} Support, I need help with a transaction:')
      ..writeln('• Service: $title')
      ..writeln('• Amount: $amount')
      ..writeln('• Status: ${status.toUpperCase()}')
      ..writeln('• Reference: $reference');
    if (details != null && details.trim().isNotEmpty) {
      buffer.writeln('• Details: ${details.trim()}');
    }

    if (normalized.isNotEmpty) {
      final uri = Uri.parse(
        'https://wa.me/$normalized?text=${Uri.encodeComponent(buffer.toString())}',
      );
      try {
        final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (ok) return;
      } catch (_) {}
    }

    if (!context.mounted) return;
    await SupportSheet.show(
      context,
      appName: AppConfig.appName,
      whatsapp: wa,
      email: session.supportEmail.isNotEmpty ? session.supportEmail : AppConfig.supportEmail,
      phone: session.supportPhone.isNotEmpty ? session.supportPhone : AppConfig.supportPhone,
    );
  }
}
