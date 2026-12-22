import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../config.dart';
import '../state/session.dart';
import '../services/api_client.dart';
import '../services/ios_native_bridge.dart';
import '../widgets/android_native_subpage.dart';
import '../widgets/ios_native_subpage.dart';

class OpayFundScreen extends StatefulWidget {
  const OpayFundScreen({super.key});

  @override
  State<OpayFundScreen> createState() => _OpayFundScreenState();
}

class _OpayFundScreenState extends State<OpayFundScreen> {
  static String get _callbackUrl => 'https://${AppConfig.supportDomain}/payment/callback';

  String _amountText = '';
  String _stage = 'input'; // input | connecting | checkout | verifying | success
  String _checkoutUrl = '';
  String _reference = '';
  String _errorMessage = '';
  String _creditedAmount = '';

  double get _parsedAmount =>
      double.tryParse(_amountText.replaceAll(',', '').trim()) ?? 0;

  Future<void> _startPayment() async {
    final amount = _parsedAmount;
    if (amount < 100) {
      setState(() {
        _errorMessage = 'Minimum funding amount is ₦100.';
      });
      return;
    }

    setState(() {
      _stage = 'connecting';
      _errorMessage = '';
      _checkoutUrl = '';
      _reference = '';
    });

    try {
      final session = context.read<SessionController>();
      final client = ApiClient(baseUrl: AppConfig.baseUrl, token: session.token);
      final res = await client.post('/wallet/fund', {
        'amount': amount,
        'channels': ['bank'],
        'callback_url': _callbackUrl,
      });

      final rawData = res['data'];
      final data = rawData is Map
          ? Map<String, dynamic>.from(rawData)
          : res;
      final authUrl = (data['authorization_url'] ?? '').toString().trim();
      final ref = (data['reference'] ?? '').toString().trim();

      if (authUrl.isEmpty || ref.isEmpty) {
        throw ApiException(502, 'Could not initialize OPay checkout URL.');
      }

      if (!mounted) return;
      setState(() {
        _checkoutUrl = authUrl;
        _reference = ref;
        _stage = 'checkout';
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _stage = 'input';
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _stage = 'input';
        _errorMessage = 'Unable to connect to OPay right now. Please try again.';
      });
    }
  }

  Future<void> _verifyPayment({bool fromClose = false}) async {
    if (_reference.isEmpty) {
      if (mounted) {
        setState(() {
          _stage = 'input';
          _checkoutUrl = '';
        });
      }
      return;
    }

    setState(() {
      _stage = 'verifying';
      _errorMessage = '';
    });

    try {
      final session = context.read<SessionController>();
      final client = ApiClient(baseUrl: AppConfig.baseUrl, token: session.token);
      final res = await client.get('/wallet/paystack/verify?reference=$_reference');
      final status = (res['status'] ?? '').toString().toLowerCase();
      if (status == 'success') {
        if (!mounted) return;
        final amt = _parsedAmount;
        setState(() {
          _creditedAmount = amt == amt.roundToDouble()
              ? amt.toInt().toString()
              : amt.toStringAsFixed(2);
          _stage = 'success';
          _checkoutUrl = '';
        });
        return;
      }
      if (!mounted) return;
      setState(() {
        _stage = 'input';
        _checkoutUrl = '';
        _errorMessage = fromClose
            ? 'Payment not completed yet. If you were debited, your wallet updates automatically.'
            : 'Payment verification pending. Please check your history in a moment.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _stage = 'input';
        _checkoutUrl = '';
        _errorMessage = fromClose
            ? 'Checkout closed before confirmation.'
            : 'Could not verify payment right now. Your wallet updates automatically once confirmed.';
      });
    }
  }

  void _handleAction(String action, Map<String, dynamic> args) {
    final inner = args['args'] is Map
        ? Map<String, dynamic>.from(args['args'] as Map)
        : args;
    switch (action) {
      case 'back':
      case 'done':
        Navigator.pop(context, _stage == 'success');
        break;
      case 'amountChanged':
        final next = (inner['amount'] ?? '').toString();
        setState(() {
          _amountText = next;
          _errorMessage = '';
        });
        break;
      case 'submit':
        final rawAmt = (inner['amount'] ?? '').toString();
        if (rawAmt.isNotEmpty) {
          _amountText = rawAmt;
        }
        _startPayment();
        break;
      case 'verifyCheckout':
        _verifyPayment(fromClose: false);
        break;
      case 'cancelCheckout':
        _verifyPayment(fromClose: true);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryHex =
        '#${Theme.of(context).colorScheme.primary.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';

    final payload = <String, dynamic>{
      'primaryHex': primaryHex,
      'isDark': isDark,
      'amount': _amountText,
      'stage': _stage,
      'checkoutUrl': _checkoutUrl,
      'callbackUrl': _callbackUrl,
      'reference': _reference,
      'errorMessage': _errorMessage,
      'creditedAmount': _creditedAmount,
    };

    if (IosNativeBridge.isIos) {
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor:
              isDark ? const Color(0xFF0B1120) : const Color(0xFFF2F2F7),
          body: SafeArea(
            bottom: false,
            child: IosNativeSubpage(
              viewType: 'com.vtu.native_ios/opay_fund_view',
              payload: payload,
              onAction: _handleAction,
            ),
          ),
        ),
      );
    }

    if (Platform.isAndroid) {
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor:
              isDark ? const Color(0xFF0B1120) : const Color(0xFFF2F2F7),
          body: SafeArea(
            bottom: false,
            child: AndroidNativeSubpage(
              viewType: 'com.vtu.native_android/opay_fund_view',
              payload: payload,
              onAction: _handleAction,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Fund Wallet (OPay)')),
      body: const Center(child: Text('OPay funding is available on iOS & Android.')),
    );
  }
}
