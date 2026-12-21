import 'package:flutter/material.dart';
import '../config.dart';
import '../models/promo.dart';
import 'api_client.dart';

class PromoService {
  final String token;
  final ApiClient _apiClient;

  PromoService({required this.token})
      : _apiClient = ApiClient(baseUrl: AppConfig.baseUrl, token: token);

  Future<List<UserPromo>> getMyPromos() async {
    final response = await _apiClient.get('/promos/me');
    
    // ApiClient returns a Map. If it was a list, it's wrapped in {'data': [...]}.
    final List<dynamic> data = response is List ? response : (response['data'] ?? []);
    return data.map((json) => UserPromo.fromJson(json)).toList();
  }

  Future<UserPromo> claimPromo(String code) async {
    // ApiClient.post returns the decoded JSON Map and throws ApiException on error.
    final response = await _apiClient.post(
      '/promos/claim',
      {'code': code},
    );

    return UserPromo.fromJson(response);
  }

  /// Opens a clean dialog to enter and claim a promo code.
  static Future<UserPromo?> promptAndClaim(
    BuildContext context, {
    required String token,
  }) async {
    return showDialog<UserPromo>(
      context: context,
      builder: (ctx) => _ClaimPromoDialog(token: token),
    );
  }
}

class _ClaimPromoDialog extends StatefulWidget {
  const _ClaimPromoDialog({required this.token});
  final String token;

  @override
  State<_ClaimPromoDialog> createState() => _ClaimPromoDialogState();
}

class _ClaimPromoDialogState extends State<_ClaimPromoDialog> {
  final TextEditingController _ctrl = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _ctrl.text.trim().toUpperCase();
    if (code.isEmpty) {
      setState(() => _error = 'Enter a promo code');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final claimed = await PromoService(token: widget.token).claimPromo(code);
      if (mounted) Navigator.pop(context, claimed);
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = e.toString().replaceFirst('ApiException: ', '').trim();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Apply Promo Code'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _ctrl,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            onSubmitted: (_) => _submitting ? null : _submit(),
            decoration: InputDecoration(
              labelText: 'Promo Code',
              hintText: 'e.g. WELCOME50',
              errorText: _error,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: _submitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Text('Apply'),
        ),
      ],
    );
  }
}

