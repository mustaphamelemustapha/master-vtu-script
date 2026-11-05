import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../services/api_client.dart';
import '../services/purchase_auth_service.dart';
import '../services/request_id.dart';
import '../services/services_service.dart';
import '../state/session.dart';
import '../widgets/epic_purchase_summary.dart';
import '../widgets/epic_receipt_modal.dart';
import '../widgets/insufficient_funds_sheet.dart';
import '../widgets/purchase_loading_overlay.dart';
import '../utils/balance_util.dart';
import 'cable_screen.dart';

class CableDetailsScreen extends StatefulWidget {
  final CableProvider provider;

  const CableDetailsScreen({super.key, required this.provider});

  @override
  State<CableDetailsScreen> createState() => _CableDetailsScreenState();
}

class _CableDetailsScreenState extends State<CableDetailsScreen> {
  final TextEditingController _smartcardCtrl = TextEditingController();
  
  List<Map<String, dynamic>> _packages = [];
  bool _packagesLoading = false;
  Map<String, dynamic>? _selectedPackage;

  bool _verifying = false;
  bool _verificationChecked = false;
  bool _verificationOk = false;
  String _verifiedCustomerName = '';
  String? _error;

  String? _activeRequestId;
  bool _loading = false;

  static List<Map<String, dynamic>> _getDefaultPackages(String providerId) {
    final clean = providerId.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    if (clean.contains('gotv')) {
      return [
        {'code': '1', 'name': 'GOtv Max', 'amount': 8500.0, 'provider': 'gotv'},
        {'code': '2', 'name': 'GOtv Jolli', 'amount': 5800.0, 'provider': 'gotv'},
        {'code': '3', 'name': 'GOtv Jinja', 'amount': 3900.0, 'provider': 'gotv'},
        {'code': '4', 'name': 'GOtv Smallie', 'amount': 1900.0, 'provider': 'gotv'},
        {'code': '5', 'name': 'GOtv Supa', 'amount': 11400.0, 'provider': 'gotv'},
        {'code': '6', 'name': 'GOtv Supa Plus', 'amount': 15700.0, 'provider': 'gotv'},
      ];
    } else if (clean.contains('dstv')) {
      return [
        {'code': 'dstv-padi', 'name': 'DStv Padi', 'amount': 4400.0, 'provider': 'dstv'},
        {'code': 'dstv-yanga', 'name': 'DStv Yanga', 'amount': 6000.0, 'provider': 'dstv'},
        {'code': 'dstv-confam', 'name': 'DStv Confam', 'amount': 11000.0, 'provider': 'dstv'},
        {'code': 'dstv-compact', 'name': 'DStv Compact', 'amount': 19000.0, 'provider': 'dstv'},
        {'code': 'dstv-compact-plus', 'name': 'DStv Compact Plus', 'amount': 30000.0, 'provider': 'dstv'},
        {'code': 'dstv-premium', 'name': 'DStv Premium', 'amount': 44000.0, 'provider': 'dstv'},
      ];
    } else if (clean.contains('star')) {
      return [
        {'code': 'nova', 'name': 'Nova Bouquet', 'amount': 1700.0, 'provider': 'startimes'},
        {'code': 'basic', 'name': 'Basic Bouquet', 'amount': 3300.0, 'provider': 'startimes'},
        {'code': 'smart', 'name': 'Smart Bouquet', 'amount': 4500.0, 'provider': 'startimes'},
        {'code': 'classic', 'name': 'Classic Bouquet', 'amount': 5000.0, 'provider': 'startimes'},
        {'code': 'super', 'name': 'Super Bouquet', 'amount': 9000.0, 'provider': 'startimes'},
      ];
    } else if (clean.contains('show')) {
      return [
        {'code': 'showmax-mobile', 'name': 'Showmax Mobile', 'amount': 1600.0, 'provider': 'showmax'},
        {'code': 'showmax-standard', 'name': 'Showmax Standard', 'amount': 3200.0, 'provider': 'showmax'},
        {'code': 'showmax-pro', 'name': 'Showmax Pro', 'amount': 4500.0, 'provider': 'showmax'},
      ];
    }
    return [
      {'code': '1', 'name': 'Standard Package', 'amount': 3500.0, 'provider': providerId},
    ];
  }

  @override
  void initState() {
    super.initState();
    final initial = _getDefaultPackages(widget.provider.id);
    _packages = initial;
    if (initial.isNotEmpty) {
      _selectedPackage = initial.first;
    }
    _smartcardCtrl.addListener(_clearVerification);
    _loadPackages();
  }

  @override
  void dispose() {
    _smartcardCtrl.removeListener(_clearVerification);
    _smartcardCtrl.dispose();
    super.dispose();
  }

  void _clearVerification() {
    if (_verificationChecked || _verificationOk) {
      setState(() {
        _verificationChecked = false;
        _verificationOk = false;
        _verifiedCustomerName = '';
        _error = null;
      });
    }
  }

  Future<void> _loadPackages() async {
    final token = (context.read<SessionController>().token ?? '').trim();
    if (token.isEmpty) {
      if (mounted) setState(() => _packagesLoading = false);
      return;
    }

    if (_packages.isEmpty) {
      setState(() {
        _packagesLoading = true;
      });
    }

    try {
      final data = await ServicesService(token: token).getCablePackages(provider: widget.provider.id);
      final raw = data['packages'];
      final list = <Map<String, dynamic>>[];
      if (raw is List) {
        for (final item in raw) {
          if (item is Map) {
            list.add(item.map((k, v) => MapEntry(k.toString(), v)));
          }
        }
      }
      if (!mounted) return;
      if (list.isNotEmpty) {
        setState(() {
          _packages = list;
          if (_selectedPackage == null || !list.any((p) => p['code'] == _selectedPackage!['code'])) {
            _selectedPackage = list.first;
          }
        });
      }
    } catch (e) {
      // Keep existing packages
    } finally {
      if (mounted) setState(() => _packagesLoading = false);
    }
  }

  Future<void> _verifySmartcard() async {
    final token = (context.read<SessionController>().token ?? '').trim();
    if (token.isEmpty) return;

    final smartcard = _smartcardCtrl.text.trim();
    if (smartcard.length < 5) {
      setState(() => _error = 'Enter a valid number to verify.');
      return;
    }

    setState(() {
      _verifying = true;
      _verificationChecked = false;
      _verificationOk = false;
      _verifiedCustomerName = '';
      _error = null;
    });

    try {
      final res = await ServicesService(token: token).verifyCable(
        provider: widget.provider.id,
        smartcardNumber: smartcard,
      );
      final ok = res['ok'] == true;
      setState(() {
        _verificationChecked = true;
        _verificationOk = ok;
        _verifiedCustomerName = ok ? (res['customer_name'] ?? '').toString().trim() : '';
        if (!ok) {
          _error = (res['message'] ?? 'Unable to verify.').toString();
        }
      });
    } catch (e) {
      final msg = e is ApiException ? e.message : e.toString();
      setState(() {
        _verificationChecked = true;
        _verificationOk = false;
        _error = msg.isNotEmpty ? msg : 'Unable to verify number right now.';
      });
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  String get _smartcardLabel {
    final id = widget.provider.id;
    if (id == 'gotv') return 'Enter Decoder Number (IUC)';
    if (id == 'showmax') return 'Enter Customer ID';
    return 'Enter Smart Card Number';
  }

  double get _selectedAmount {
    final raw = _selectedPackage?['amount'];
    if (raw == null) return 0;
    double val = (raw is num) ? raw.toDouble() : double.tryParse(raw.toString()) ?? 0;
    if (val >= 50000) val = val / 100.0;
    return val;
  }
  
  String get _selectedPackageCode => (_selectedPackage?['code'] ?? '').toString();
  String get _selectedPackageName => (_selectedPackage?['name'] ?? '').toString();

  Color _getProviderColor(String id) {
    if (id == 'dstv') return const Color(0xFF0073C5);
    if (id == 'gotv') return const Color(0xFF00A859);
    if (id == 'startimes') return const Color(0xFFFFA500);
    if (id == 'showmax') return const Color(0xFFE50914);
    return Theme.of(context).primaryColor;
  }

  Widget _buildProviderIcon(String id) {
    if (id == 'dstv') {
      return Image.asset('assets/images/dstv.png', width: 48, height: 48, errorBuilder: (c,e,s) => const Icon(Icons.tv, color: Color(0xFF0073C5)));
    } else if (id == 'gotv') {
      return Image.asset('assets/images/gotv.png', width: 48, height: 48, errorBuilder: (c,e,s) => const Icon(Icons.tv, color: Color(0xFF00A859)));
    } else if (id == 'startimes') {
      return Image.asset('assets/images/startimes.png', width: 48, height: 48, errorBuilder: (c,e,s) => const Icon(Icons.tv, color: Color(0xFFFFA500)));
    } else if (id == 'showmax') {
      return Image.asset('assets/images/showmax.png', width: 48, height: 48, errorBuilder: (c,e,s) => const Icon(Icons.tv, color: Color(0xFFE50914)));
    }
    return const Icon(Icons.live_tv_rounded, size: 48, color: Colors.blueAccent);
  }

  void _openPlanPicker(BuildContext context) {
    if (_packages.isEmpty) {
      final defaults = _getDefaultPackages(widget.provider.id);
      if (defaults.isNotEmpty) {
        setState(() {
          _packages = defaults;
          _selectedPackage = defaults.first;
        });
      } else {
        _loadPackages();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Loading plans, please wait...'), duration: Duration(seconds: 1)),
        );
        return;
      }
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        String query = '';
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filtered = _packages.where((pkg) {
              final name = (pkg['name'] ?? pkg['code'] ?? '').toString().toLowerCase();
              return name.contains(query.toLowerCase());
            }).toList();

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.75,
              ),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E2638) : Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white24 : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Select ${widget.provider.name} Plan',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  if (_packages.length > 5)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF0F141E) : const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: TextField(
                          decoration: InputDecoration(
                            icon: Icon(Icons.search, size: 20, color: isDark ? Colors.white38 : Colors.grey),
                            hintText: 'Search packages...',
                            hintStyle: TextStyle(fontSize: 14, color: isDark ? Colors.white30 : Colors.grey),
                            border: InputBorder.none,
                          ),
                          onChanged: (val) {
                            setModalState(() => query = val);
                          },
                        ),
                      ),
                    ),
                  const Divider(height: 1),
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: filtered.length,
                      separatorBuilder: (context, index) => Divider(
                        height: 1,
                        indent: 20,
                        endIndent: 20,
                        color: isDark ? Colors.white10 : Colors.grey.shade100,
                      ),
                      itemBuilder: (context, idx) {
                        final pkg = filtered[idx];
                        final isSelected = _selectedPackage?['code'] == pkg['code'];
                        final rawAmt = pkg['amount'];
                        double amt = (rawAmt is num) ? rawAmt.toDouble() : (double.tryParse(rawAmt?.toString() ?? '0') ?? 0);
                        if (amt >= 50000) amt = amt / 100.0;

                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _selectedPackage = pkg;
                            });
                            Navigator.pop(context);
                          },
                          leading: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? Theme.of(context).primaryColor
                                  : (isDark ? Colors.white10 : Colors.grey.shade200),
                            ),
                            child: Icon(
                              isSelected ? Icons.check : Icons.tv_rounded,
                              size: 18,
                              color: isSelected ? Colors.white : (isDark ? Colors.white54 : Colors.grey),
                            ),
                          ),
                          title: Text(
                            (pkg['name'] ?? pkg['code'] ?? '').toString(),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          trailing: Text(
                            amt > 0 ? '₦${amt.toStringAsFixed(0)}' : '',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showSummaryModal() {
    FocusScope.of(context).unfocus();

    if (_selectedPackage == null) {
      setState(() => _error = 'Please select a plan.');
      return;
    }
    if (!_verificationOk) {
      setState(() => _error = 'Please verify your number first.');
      return;
    }
    
    final amount = _selectedAmount;
    final balance = getUserBalance(context);
    if (balance < amount) {
      InsufficientFundsSheet.show(context, shortfall: amount - balance);
      return;
    }

    final smartcard = _smartcardCtrl.text.trim();
    final providerColor = _getProviderColor(widget.provider.id);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EpicPurchaseSummary(
        title: 'Confirm Cable TV',
        subtitle: 'Review your cable subscription details',
        amount: amount.toStringAsFixed(2),
        primaryColor: providerColor,
        headerIcon: Icons.tv_rounded,
        items: [
          SummaryItem(label: 'Provider', value: widget.provider.name, icon: Icons.live_tv_rounded),
          SummaryItem(label: 'Smartcard / IUC', value: smartcard, icon: Icons.credit_card_rounded),
          if (_verifiedCustomerName.isNotEmpty)
            SummaryItem(label: 'Customer Name', value: _verifiedCustomerName, icon: Icons.person_rounded),
          SummaryItem(label: 'Package', value: _selectedPackageName, icon: Icons.subscriptions_rounded),
        ],
        onProceedPin: () {
          Navigator.pop(context);
          _submit(authMethod: PurchaseAuthService.methodPin);
        },
        onProceedBiometric: () {
          Navigator.pop(context);
          _submit(authMethod: PurchaseAuthService.methodBiometric);
        },
      ),
    );
  }

  String _resolveResultStatus(Map<String, dynamic> payload) {
    final s = (payload['status'] ?? '').toString().trim().toLowerCase();
    if (payload['success'] == true || s == 'success' || s == 'successful' || s == 'delivered' || s == 'completed' || s == 'order_completed') return 'success';
    if (s == 'pending' || s == 'processing' || s == 'queued' || s == 'order_received' || s == 'order_onhold') return 'pending';
    return 'failed';
  }

  String _resultSubtitle(String status, Map<String, dynamic> payload) {
    final msg = (payload['message'] ?? payload['detail'] ?? '').toString().trim();
    if (msg.isNotEmpty) return msg;
    if (status == 'success') return 'Cable order completed successfully.';
    if (status == 'pending') return 'Cable request received and currently processing.';
    return 'Cable order failed.';
  }

  Future<void> _submit({
    String authMethod = PurchaseAuthService.methodAuto,
  }) async {
    if (_loading) return;
    final token = (context.read<SessionController>().token ?? '').trim();
    if (token.isEmpty) return;

    final smartcard = _smartcardCtrl.text.trim();
    final packageCode = _selectedPackageCode;
    final amount = _selectedAmount;
    final sessionUser = context.read<SessionController>().user;
    final phoneRaw = (sessionUser?['phone_number'] ?? sessionUser?['phone'] ?? '').toString().trim();
    final phone = phoneRaw.isNotEmpty ? phoneRaw : '08012345678';

    final authorized = await PurchaseAuthService.authorizePin(
      context: context,
      reason: 'cable subscription',
      preferredMethod: authMethod,
    );
    if (!mounted || !authorized) return;

    setState(() { _loading = true; _error = null; });
    PurchaseLoadingOverlay.show(context, title: 'Processing order');

    try {
      _activeRequestId ??= buildRequestId("cable");
      final res = await ServicesService(token: token).purchaseCable(
        provider: widget.provider.id,
        smartcardNumber: smartcard,
        phoneNumber: phone,
        packageCode: packageCode,
        amount: amount,
        customerName: _verifiedCustomerName.isNotEmpty ? _verifiedCustomerName : null,
        clientRequestId: _activeRequestId,
      );
      final status = _resolveResultStatus(res);
      if (!mounted) return;
      PurchaseLoadingOverlay.hide();
      _showResult(
        status: status,
        subtitle: _resultSubtitle(status, res),
        reference: (res['reference'] ?? '').toString(),
        amount: amount,
      );
      if (status != 'pending') _activeRequestId = null;
    } catch (e) {
      if (!mounted) return;
      final message = e is ApiException ? e.message : e.toString();
      PurchaseLoadingOverlay.hide();
      final lowerMsg = message.toLowerCase();
      final isPending = lowerMsg.contains('pending') || lowerMsg.contains('timeout') || lowerMsg.contains('timed out') || lowerMsg.contains('network') || lowerMsg.contains('connection');
      _showResult(
        status: isPending ? 'pending' : 'failed',
        subtitle: isPending ? 'Order submitted. Renewal is in progress.' : message,
        reference: _activeRequestId ?? 'AXIS-CABLE-${DateTime.now().millisecondsSinceEpoch}',
        amount: amount,
      );
      if (!isPending) _activeRequestId = null;
    } finally {
      PurchaseLoadingOverlay.hide();
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showResult({
    required String status,
    required String subtitle,
    required String reference,
    required double amount,
  }) {
    if (status != 'failed') context.read<SessionController>().refreshBalance();
    final ok = status == 'success';
    final isSuccess = status.toLowerCase() != 'failed';
    final userName = context.read<SessionController>().user?['full_name'] ?? 'User';
    
    final Map<String, String> details = {
      'Date & Time': DateTime.now().toString().substring(0, 16),
      'Sender': userName,
      'Transaction Type': 'Cable Subscription',
      'Cable Provider': widget.provider.name.toUpperCase(),
      'Smartcard / IUC': _smartcardCtrl.text.trim(),
      if (_verifiedCustomerName.isNotEmpty) 'Customer Name': _verifiedCustomerName,
      'Package': _selectedPackageName.isNotEmpty ? _selectedPackageName : _selectedPackageCode,
      'Amount': '₦${amount.toStringAsFixed(2)}',
      'Reference': reference,
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EpicReceiptModal(
        isSuccess: ok,
        title: 'Cable Subscription',
        amount: '₦${amount.toStringAsFixed(2)}',
        primaryColor: _getProviderColor(widget.provider.id),
        details: details,
        onSave: () {
          showDialog(
            context: context,
            builder: (context) => Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(horizontal: 20),
              child: EpicShareableReceipt(
                ok: ok,
                title: 'Cable Subscription',
                amount: '₦${amount.toStringAsFixed(2)}',
                details: details,
                primaryColor: _getProviderColor(widget.provider.id),
              ),
            ),
          );
        },
      ),
    ).then((_) {
      if (isSuccess && mounted) {
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final userFullName = context.read<SessionController>().user?['full_name']?.toString() ?? 'User';
    final balance = getUserBalance(context);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F141E) : const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: isDark ? Colors.white : Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Bill Details',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 16),
                    // Logo and Name
                    _buildProviderIcon(widget.provider.id),
                    const SizedBox(height: 12),
                    Text(
                      widget.provider.name.toUpperCase(),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Select Plan
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Select Plan',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? Colors.white54 : Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          _openPlanPicker(context);
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E2638) : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.shade300,
                              width: 1.2,
                            ),
                          ),
                          child: _packagesLoading && _packages.isEmpty
                            ? const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)))
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      _selectedPackage != null
                                          ? '${_selectedPackage!['name'] ?? _selectedPackage!['code']} (${_selectedAmount > 0 ? '₦${_selectedAmount.toStringAsFixed(0)}' : ''})'
                                          : 'Select Plan',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: _selectedPackage != null ? FontWeight.w600 : FontWeight.normal,
                                        color: _selectedPackage != null
                                            ? (isDark ? Colors.white : Colors.black87)
                                            : (isDark ? Colors.white54 : Colors.grey),
                                      ),
                                    ),
                                  ),
                                  Icon(Icons.keyboard_arrow_down, color: isDark ? Colors.white54 : Colors.black54),
                                ],
                              ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Buy From (Wallet)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Buy from',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? Colors.white54 : Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E2638) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.withValues(alpha: 0.1),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Theme.of(context).primaryColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Center(
                              child: Text(
                                'M',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  userFullName.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDark ? Colors.white : Colors.black87,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Wallet Balance: ₦${balance.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? Colors.white70 : Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
                    
                    // Smartcard Input
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _smartcardLabel,
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? Colors.white54 : Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E2638) : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _error != null
                              ? Colors.red
                              : (isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.shade300),
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: TextField(
                                controller: _smartcardCtrl,
                                keyboardType: TextInputType.number,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : Colors.black,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Enter smartcard / IUC number',
                                  hintStyle: TextStyle(
                                    color: isDark ? Colors.white24 : Colors.grey.shade400,
                                    fontWeight: FontWeight.normal,
                                  ),
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  errorBorder: InputBorder.none,
                                  disabledBorder: InputBorder.none,
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                                ),
                              ),
                            ),
                          ),
                          // Verify Button
                          GestureDetector(
                            onTap: _verifying ? null : _verifySmartcard,
                            child: Container(
                              margin: const EdgeInsets.all(6),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: Theme.of(context).primaryColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: _verifying
                                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Text(
                                      'Verify',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _error!,
                            style: const TextStyle(color: Colors.red, fontSize: 13),
                          ),
                        ),
                      ),
                      
                    if (_verificationChecked && _verificationOk)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _verifiedCustomerName.isNotEmpty ? _verifiedCustomerName : 'Verified',
                            style: const TextStyle(color: Colors.green, fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),

                    const SizedBox(height: 24),
                    
                    // Amount
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Amount',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? Colors.white54 : Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E2638) : const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.tag, color: isDark ? Colors.white38 : Colors.grey.shade400, size: 20),
                          const SizedBox(width: 16),
                          Text(
                            _selectedAmount > 0 ? _selectedAmount.toStringAsFixed(2) : '0.0',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 48),
                  ],
                ),
              ),
            ),
            
            // Continue Button
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _showSummaryModal,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? Colors.white10 : Colors.grey.shade300,
                    foregroundColor: isDark ? Colors.white : Colors.black54,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
