import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';

/// Reads the system clipboard and returns a normalized 11-digit Nigerian phone
/// number (`070...`, `080...`, `081...`, `090...`, `091...`) if one is present,
/// or `null` otherwise.
Future<String?> detectClipboardNigerianPhone() async {
  // On iOS 16+, reading UIPasteboard automatically triggers a system "Allow Paste"
  // alert on every screen open. Skip auto-read on iOS; users can paste natively.
  if (!kIsWeb && Platform.isIOS) return null;
  try {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final raw = (data?.text ?? '').trim();
    if (raw.isEmpty || raw.length > 40) return null;

    var digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('234') && digits.length == 13) {
      digits = '0${digits.substring(3)}';
    } else if (digits.length == 10 &&
        RegExp(r'^[789][01]\d{8}$').hasMatch(digits)) {
      digits = '0$digits';
    }

    if (digits.length == 11 &&
        RegExp(r'^0[789][01]\d{8}$').hasMatch(digits)) {
      return digits;
    }
    return null;
  } catch (_) {
    return null;
  }
}
