import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BeneficiaryService {
  static const String _storageKey = 'saved_beneficiaries_v1';

  static Future<List<Map<String, dynamic>>> list({String? service}) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.trim().isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final all = decoded
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      if (service == null || service.isEmpty) return all;
      final s = service.toLowerCase();
      return all
          .where((b) => (b['service'] ?? '').toString().toLowerCase() == s)
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> save({
    required String service,
    required String label,
    required String identifier,
    String provider = '',
  }) async {
    final cleanId = identifier.trim();
    final cleanLabel = label.trim();
    if (cleanId.isEmpty || cleanLabel.isEmpty) return list(service: service);

    final prefs = await SharedPreferences.getInstance();
    final all = await list();
    final svc = service.toLowerCase().trim();

    all.removeWhere(
      (b) =>
          (b['service'] ?? '').toString().toLowerCase() == svc &&
          (b['identifier'] ?? '').toString().trim() == cleanId,
    );

    all.insert(0, <String, dynamic>{
      'id': '${svc}_${cleanId}_${DateTime.now().millisecondsSinceEpoch}',
      'service': svc,
      'label': cleanLabel,
      'identifier': cleanId,
      'provider': provider.trim().toLowerCase(),
      'updatedAt': DateTime.now().toIso8601String(),
    });

    await prefs.setString(_storageKey, jsonEncode(all.take(40).toList()));
    return all
        .where((b) => (b['service'] ?? '').toString().toLowerCase() == svc)
        .toList();
  }

  static Future<List<Map<String, dynamic>>> remove({
    required String id,
    String? service,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final all = await list();
    all.removeWhere((b) => (b['id'] ?? '').toString() == id);
    await prefs.setString(_storageKey, jsonEncode(all));
    if (service == null || service.isEmpty) return all;
    final svc = service.toLowerCase().trim();
    return all
        .where((b) => (b['service'] ?? '').toString().toLowerCase() == svc)
        .toList();
  }

  /// Opens a clean cross-platform dialog to name and save a beneficiary.
  static Future<List<Map<String, dynamic>>?> promptAndSave(
    BuildContext context, {
    required String service,
    required String identifier,
    String provider = '',
    String hintLabel = 'e.g. Mom MTN',
  }) async {
    final cleanId = identifier.trim();
    if (cleanId.isEmpty) return null;
    final savedLabel = await showDialog<String>(
      context: context,
      builder: (ctx) => _SaveBeneficiaryDialog(
        identifier: cleanId,
        hintLabel: hintLabel,
      ),
    );
    if (savedLabel == null || savedLabel.trim().isEmpty) return null;
    return save(
      service: service,
      label: savedLabel,
      identifier: cleanId,
      provider: provider,
    );
  }
}

class _SaveBeneficiaryDialog extends StatefulWidget {
  const _SaveBeneficiaryDialog({
    required this.identifier,
    required this.hintLabel,
  });

  final String identifier;
  final String hintLabel;

  @override
  State<_SaveBeneficiaryDialog> createState() => _SaveBeneficiaryDialogState();
}

class _SaveBeneficiaryDialogState extends State<_SaveBeneficiaryDialog> {
  final TextEditingController _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Save Beneficiary'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Save ${widget.identifier} for 1-tap reuse:',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ctrl,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            onSubmitted: (val) {
              final text = val.trim();
              if (text.isNotEmpty) Navigator.pop(context, text);
            },
            decoration: InputDecoration(
              labelText: 'Nickname',
              hintText: widget.hintLabel,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final text = _ctrl.text.trim();
            if (text.isNotEmpty) Navigator.pop(context, text);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
