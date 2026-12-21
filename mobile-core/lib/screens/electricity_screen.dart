import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../config.dart';
import '../services/api_client.dart';
import '../services/beneficiary_service.dart';
import '../services/ios_native_bridge.dart';
import '../services/purchase_auth_service.dart';
import '../services/request_id.dart';
import '../services/services_service.dart';
import '../services/transactions_service.dart';
import '../state/session.dart';
import '../utils/balance_util.dart';
import '../widgets/android_native_subpage.dart';
import '../widgets/ios_native_electricity_view.dart';
import '../widgets/purchase_loading_overlay.dart';
import '../widgets/purchase_result_sheet.dart';
import 'electricity_meter_screen.dart';
import 'history_screen.dart';
import '../widgets/dynamic_brand_loader.dart';


class ElectricityProvider {
  final String discoId;
  final String name;
  final String type; // prepaid or postpaid
  final String imagePath;

  ElectricityProvider({
    required this.discoId,
    required this.name,
    this.type = 'prepaid',
    required this.imagePath,
  });

  ElectricityProvider copyWith({
    String? discoId,
    String? name,
    String? type,
    String? imagePath,
  }) {
    return ElectricityProvider(
      discoId: discoId ?? this.discoId,
      name: name ?? this.name,
      type: type ?? this.type,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}

class ElectricityScreen extends StatefulWidget {
  final String? initialDiscoId;
  final String? initialMeterNumber;
  final String? initialAmount;
  const ElectricityScreen({
    super.key,
    this.initialDiscoId,
    this.initialMeterNumber,
    this.initialAmount,
  });

  @override
  State<ElectricityScreen> createState() => _ElectricityScreenState();
}

class _ElectricityScreenState extends State<ElectricityScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  List<ElectricityProvider> _allProviders = [];
  List<ElectricityProvider> _filteredProviders = [];
  bool _loading = true;

  // iOS unified SwiftUI flow state
  int _iosStep = 0;
  ElectricityProvider? _iosSelectedDisco;
  String _iosMeterType = 'prepaid';
  String _iosMeterNumber = '';
  bool _iosVerifying = false;
  String _iosCustomerName = '';
  String _iosCustomerAddress = '';
  String _iosAmount = '2000';
  String _iosPhone = '';
  bool _iosSubmitting = false;
  String _iosError = '';
  String? _iosRequestId;
  List<Map<String, dynamic>> _beneficiaries = [];

  Future<void> _loadBeneficiaries() async {
    final list = await BeneficiaryService.list(service: 'electricity');
    if (mounted) setState(() => _beneficiaries = list);
  }

  Future<void> _saveCurrentBeneficiary() async {
    final meter = _iosMeterNumber.replaceAll(RegExp(r'\D'), '');
    if (meter.length < 6) return;
    final discoId = _iosSelectedDisco?.discoId ?? '';
    final updated = await BeneficiaryService.promptAndSave(
      context,
      service: 'electricity',
      identifier: meter,
      provider: '$discoId|$_iosMeterType',
      hintLabel: _iosCustomerName.isNotEmpty ? _iosCustomerName : 'e.g. Home Meter',
    );
    if (updated != null && mounted) {
      setState(() => _beneficiaries = updated);
    }
  }

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(_onSearch);
    final user = context.read<SessionController>().user;
    final phone = (user?['phone_number'] ?? user?['phone'] ?? '').toString().trim();
    if (phone.isNotEmpty) _iosPhone = phone;
    if (widget.initialMeterNumber != null && widget.initialMeterNumber!.isNotEmpty) {
      _iosMeterNumber = widget.initialMeterNumber!;
    }
    if (widget.initialAmount != null && widget.initialAmount!.isNotEmpty) {
      _iosAmount = widget.initialAmount!;
    }
    _loadCatalog();
    _loadBeneficiaries();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _getDiscoImage(String disco) {
    switch (disco.toLowerCase()) {
      case 'ikeja': return 'assets/images/discos/ikeja.jpeg';
      case 'eko': return 'assets/images/discos/eco.png';
      case 'abuja': return 'assets/images/discos/abuja.png';
      case 'kano': return 'assets/images/discos/kano.jpeg';
      case 'ibadan': return 'assets/images/discos/ibadan.jpeg';
      case 'enugu': return 'assets/images/discos/enugu.jpeg';
      case 'portharcourt': return 'assets/images/discos/portharcout.jpeg';
      case 'kaduna': return 'assets/images/discos/kaduna.jpeg';
      case 'jos': return 'assets/images/discos/jos.jpg';
      case 'aba': return 'assets/images/discos/aba.jpeg';
      case 'benin': return 'assets/images/discos/benin.webp';
      case 'yola': return 'assets/images/discos/yedc.jpeg';
      default: return '';
    }
  }

  String _formatDiscoName(String disco) {
    final mapping = {
      'ikeja': 'Ikeja Electric',
      'eko': 'Eko Electric',
      'abuja': 'Abuja Electric',
      'kano': 'Kano Electric',
      'ibadan': 'Ibadan Electric',
      'enugu': 'Enugu Electric',
      'portharcourt': 'Port Harcourt Electric',
      'kaduna': 'Kaduna Electric',
      'jos': 'Jos Electric',
      'aba': 'Aba Electric',
      'benin': 'Benin Electric',
      'yola': 'Yola Electric',
    };
    final key = disco.toLowerCase();
    if (mapping.containsKey(key)) return mapping[key]!;
    if (disco.isNotEmpty) {
      return '${disco[0].toUpperCase()}${disco.substring(1)} Electric';
    }
    return 'Electricity';
  }

  Future<void> _loadCatalog() async {
    final token = (context.read<SessionController>().token ?? '').trim();
    if (token.isEmpty) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    
    try {
      final data = await ServicesService(token: token).getCatalog();
      final raw = data['electricity_discos'];
      
      List<ElectricityProvider> providers = [];
      if (raw is List && raw.isNotEmpty) {
        for (var e in raw) {
          final disco = e.toString().trim().toLowerCase();
          if (disco.isNotEmpty) {
            providers.add(ElectricityProvider(
              discoId: disco,
              name: _formatDiscoName(disco),
              type: 'prepaid',
              imagePath: _getDiscoImage(disco),
            ));
          }
        }
      }
      
      // If backend failed to return discos, provide fallbacks
      if (providers.isEmpty) {
        final fallbacks = ['aba', 'abuja', 'benin', 'eko', 'enugu', 'ibadan', 'ikeja', 'jos', 'kaduna', 'kano', 'portharcourt', 'yola'];
        for (var disco in fallbacks) {
          providers.add(ElectricityProvider(
            discoId: disco,
            name: _formatDiscoName(disco),
            type: 'prepaid',
            imagePath: _getDiscoImage(disco),
          ));
        }
      }

      // Sort alphabetically like screenshot
      providers.sort((a, b) => a.name.compareTo(b.name));

      if (mounted) {
        setState(() {
          _allProviders = providers;
          _filteredProviders = providers;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _onSearch() {
    final query = _searchCtrl.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredProviders = _allProviders;
      } else {
        _filteredProviders = _allProviders.where((p) {
          return p.name.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  void _selectProvider(ElectricityProvider provider) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ElectricityMeterScreen(provider: provider),
      ),
    );
  }

  Future<void> _iosVerifyMeter() async {
    final disco = _iosSelectedDisco;
    if (disco == null || _iosVerifying) return;
    final token = (context.read<SessionController>().token ?? '').trim();
    if (token.isEmpty) return;

    final meterNumber = _iosMeterNumber.replaceAll(RegExp(r'\D'), '');
    if (meterNumber.length < 5) {
      setState(() => _iosError = 'Enter a valid meter number.');
      return;
    }

    setState(() {
      _iosVerifying = true;
      _iosError = '';
    });

    try {
      final res = await ServicesService(token: token).verifyElectricity(
        disco: disco.discoId,
        meterType: _iosMeterType,
        meterNumber: meterNumber,
      );
      if (!mounted) return;
      if (res['ok'] == true) {
        setState(() {
          _iosCustomerName = (res['customer_name'] ?? '').toString().trim();
          _iosCustomerAddress = (res['address'] ?? '').toString().trim();
          _iosError = '';
          _iosStep = 2;
        });
      } else {
        setState(() {
          _iosError = (res['message'] ?? 'Unable to verify meter number.').toString();
        });
      }
    } catch (e) {
      final msg = e is ApiException ? e.message : e.toString();
      if (!mounted) return;
      setState(() {
        _iosError = msg.isNotEmpty ? msg : 'Unable to verify meter number right now.';
      });
    } finally {
      if (mounted) setState(() => _iosVerifying = false);
    }
  }

  String _formatTokenGroups(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return raw;
    final buf = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buf.write(' ');
      buf.write(digits[i]);
    }
    return buf.toString();
  }

  Future<void> _iosPurchaseElectricity() async {
    final disco = _iosSelectedDisco;
    if (disco == null || _iosSubmitting) return;
    final token = (context.read<SessionController>().token ?? '').trim();
    if (token.isEmpty) return;

    final amount = double.tryParse(_iosAmount.replaceAll(',', '').trim()) ?? 0;
    if (amount < 500) {
      setState(() => _iosError = 'Minimum electricity purchase is ₦500.');
      return;
    }
    final phone = _iosPhone.replaceAll(RegExp(r'\D'), '').trim();
    if (phone.length < 10) {
      setState(() => _iosError = 'Enter a valid phone number (min 10 digits) to receive your token.');
      return;
    }

    final authorized = await PurchaseAuthService.authorizePin(
      context: context,
      reason: 'electricity purchase',
      preferredMethod: PurchaseAuthService.methodAuto,
    );
    if (!mounted || !authorized) return;

    setState(() {
      _iosSubmitting = true;
      _iosError = '';
    });
    PurchaseLoadingOverlay.show(context, title: 'Processing order');

    try {
      _iosRequestId ??= buildRequestId('electricity');
      final res = await ServicesService(token: token).purchaseElectricity(
        disco: disco.discoId,
        meterType: _iosMeterType,
        meterNumber: _iosMeterNumber,
        phoneNumber: phone,
        amount: amount,
        clientRequestId: _iosRequestId,
      );

      final rawStatus = (res['status'] ?? 'failed').toString().toLowerCase();
      String status = (rawStatus == 'success' || rawStatus == 'completed' || rawStatus == 'delivered')
          ? 'success'
          : ((rawStatus == 'pending' || rawStatus == 'processing') ? 'pending' : 'failed');

      String tokenStr = '';
      if (res['token'] != null && res['token'].toString().trim().isNotEmpty) {
        tokenStr = res['token'].toString().trim();
      } else if (res['meta'] is Map && res['meta']['token'] != null) {
        tokenStr = res['meta']['token'].toString().trim();
      } else if (res['data'] is Map && res['data']['token'] != null) {
        tokenStr = res['data']['token'].toString().trim();
      }
      if (tokenStr.isEmpty) {
        final fullText = '${res['response']} ${res['api_response']} ${res['message']}';
        final match = RegExp(r'\b(\d{4}[ -]?\d{4}[ -]?\d{4}[ -]?\d{4}[ -]?\d{4})\b').firstMatch(fullText);
        if (match != null) tokenStr = match.group(1) ?? '';
      }

      final txRef = (res['reference'] ?? _iosRequestId ?? '').toString().trim();
      if ((status == 'pending' || tokenStr.isEmpty) && status != 'failed' && txRef.isNotEmpty) {
        for (int i = 0; i < 4; i++) {
          await Future.delayed(const Duration(seconds: 2));
          if (!mounted) break;
          try {
            final latest = await TransactionsService(token: token).getTransactions(forceRefresh: true);
            final match = latest.firstWhere(
              (t) => (t['reference'] ?? '').toString() == txRef || (t['external_reference'] ?? '').toString() == txRef,
              orElse: () => null,
            );
            if (match != null) {
              final mStatus = (match['status'] ?? '').toString().toLowerCase();
              final mMeta = match['meta'] is Map ? match['meta'] : {};
              final mToken = (mMeta['token'] ?? match['token'] ?? '').toString().trim();
              if (mStatus == 'success' || mToken.isNotEmpty) {
                status = 'success';
                if (mToken.isNotEmpty) tokenStr = mToken;
                break;
              }
            }
          } catch (_) {}
        }
      }

      if (!mounted) return;
      PurchaseLoadingOverlay.hide();

      if (status != 'failed') {
        ApiClient.invalidate('/transactions/me');
        ApiClient.invalidate('/wallet/me');
        context.read<SessionController>().refreshBalance();
        _iosRequestId = null;
      }

      final primaryHex =
          '#${Theme.of(context).colorScheme.primary.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
      final userName = (context.read<SessionController>().user?['full_name'] ?? 'User').toString();
      final amountFormatted = amount.toStringAsFixed(2).replaceAllMapped(
            RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
            (m) => '${m[1]},',
          );
      final isSuccess = status != 'failed';

      if (IosNativeBridge.isIos) {
        await IosNativeBridge.showReceiptSheet(
          appName: AppConfig.appName,
          title: status == 'success'
              ? 'Electricity Token'
              : (status == 'pending' ? 'Order Pending' : 'Order Failed'),
          subtitle: status == 'success'
              ? 'Your electricity token purchase was successful.'
              : (status == 'pending'
                  ? 'Order submitted. Pending confirmation.'
                  : (res['message'] ?? 'Transaction failed').toString()),
          amount: '₦$amountFormatted',
          status: status,
          primaryHex: primaryHex,
          token: tokenStr.isNotEmpty ? _formatTokenGroups(tokenStr) : '',
          logoAsset: AppConfig.logoAssetPath,
          rows: [
            {'label': 'Provider', 'value': disco.name},
            {'label': 'Meter Type', 'value': _iosMeterType.toUpperCase()},
            {'label': 'Meter Number', 'value': _iosMeterNumber},
            if (_iosCustomerName.isNotEmpty) {'label': 'Customer', 'value': _iosCustomerName},
            if (_iosCustomerAddress.isNotEmpty) {'label': 'Address', 'value': _iosCustomerAddress},
            {'label': 'Sender', 'value': userName},
            {'label': 'Phone', 'value': phone},
            {'label': 'Reference', 'value': txRef.isNotEmpty ? txRef : '—'},
          ],
        );
      } else if (mounted) {
        await showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => PurchaseResultSheet(
            status: status,
            title: status == 'success'
                ? 'Electricity Token'
                : (status == 'pending' ? 'Order Pending' : 'Order Failed'),
            subtitle: status == 'success'
                ? 'Your electricity token purchase was successful.'
                : (status == 'pending'
                    ? 'Order submitted. Pending confirmation.'
                    : (res['message'] ?? 'Transaction failed').toString()),
            fields: [
              ReceiptField(label: 'Amount', value: '₦$amountFormatted'),
              ReceiptField(label: 'Provider', value: disco.name),
              ReceiptField(label: 'Meter Type', value: _iosMeterType.toUpperCase()),
              ReceiptField(label: 'Meter Number', value: _iosMeterNumber),
              if (tokenStr.isNotEmpty)
                ReceiptField(label: 'Token', value: _formatTokenGroups(tokenStr)),
              if (_iosCustomerName.isNotEmpty)
                ReceiptField(label: 'Customer', value: _iosCustomerName),
              ReceiptField(label: 'Reference', value: txRef.isNotEmpty ? txRef : '—'),
            ],
          ),
        );
      }
      if (isSuccess && mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;
      PurchaseLoadingOverlay.hide();
      final msg = e is ApiException ? e.message : e.toString();
      setState(() => _iosError = msg.isNotEmpty ? msg : 'Unable to complete purchase.');
    } finally {
      PurchaseLoadingOverlay.hide();
      if (mounted) setState(() => _iosSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (IosNativeBridge.isIos || Platform.isAndroid) {
      final primaryHex =
          '#${Theme.of(context).colorScheme.primary.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
      final walletBal = getUserBalance(context);
      final balStr = walletBal.toStringAsFixed(2);
      final parts = balStr.split('.');
      final intPart = parts[0].replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
      final formattedBal = '₦$intPart.${parts[1]}';

      final payload = <String, dynamic>{
        'primaryHex': primaryHex,
        'isDark': isDark,
        'walletBalance': formattedBal,
        'step': _iosStep,
        'loadingCatalog': _loading,
        'discos': _allProviders
            .map((p) => {
                  'id': p.discoId,
                  'name': p.name,
                  'imagePath': p.imagePath,
                })
            .toList(),
        'selectedDiscoId': _iosSelectedDisco?.discoId ?? '',
        'selectedDiscoName': _iosSelectedDisco?.name ?? '',
        'selectedDiscoImage': _iosSelectedDisco?.imagePath ?? '',
        'meterType': _iosMeterType,
        'meterNumber': _iosMeterNumber,
        'verifying': _iosVerifying,
        'customerName': _iosCustomerName,
        'customerAddress': _iosCustomerAddress,
        'amount': _iosAmount,
        'phone': _iosPhone,
        'submitting': _iosSubmitting,
        'errorMessage': _iosError,
        'beneficiaries': _beneficiaries,
      };

      void handleElectricityAction(String action, Map<String, dynamic> args) {
        switch (action) {
          case 'back':
            Navigator.pop(context);
            break;
          case 'stepBack':
            setState(() {
              _iosError = '';
              _iosStep = (_iosStep - 1).clamp(0, 2);
            });
            break;
          case 'openHistory':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryScreen(isTab: false)),
            );
            break;
          case 'selectDisco':
            final id = (args['id'] ?? '').toString();
            final match = _allProviders.where((p) => p.discoId == id).toList();
            if (match.isNotEmpty) {
              setState(() {
                _iosSelectedDisco = match.first;
                _iosError = '';
                _iosCustomerName = '';
                _iosCustomerAddress = '';
                _iosStep = 1;
              });
            }
            break;
          case 'meterTypeChanged':
            setState(() {
              _iosMeterType = (args['meterType'] ?? 'prepaid').toString();
              _iosError = '';
            });
            break;
          case 'meterChanged':
            setState(() {
              _iosMeterNumber = (args['meterNumber'] ?? '').toString();
              _iosError = '';
            });
            break;
          case 'verifyMeter':
            _iosVerifyMeter();
            break;
          case 'amountChanged':
            setState(() {
              _iosAmount = (args['amount'] ?? '').toString();
              _iosError = '';
            });
            break;
          case 'phoneChanged':
            setState(() {
              _iosPhone = (args['phone'] ?? '').toString();
              _iosError = '';
            });
            break;
          case 'buy':
            _iosPurchaseElectricity();
            break;
          case 'saveBeneficiary':
            _saveCurrentBeneficiary();
            break;
          case 'selectBeneficiary':
            final idVal = (args['identifier'] ?? '').toString().trim();
            final provRaw = (args['provider'] ?? '').toString().trim();
            final parts = provRaw.split('|');
            final discoId = parts.isNotEmpty ? parts[0].trim() : '';
            final mType = parts.length > 1 && parts[1].isNotEmpty ? parts[1].trim() : null;
            if (idVal.isNotEmpty) {
              setState(() {
                _iosMeterNumber = idVal;
                _iosError = '';
                _iosCustomerName = '';
                _iosCustomerAddress = '';
                if (mType != null) _iosMeterType = mType;
                if (discoId.isNotEmpty) {
                  final match = _allProviders.where((p) => p.discoId == discoId).toList();
                  if (match.isNotEmpty) {
                    _iosSelectedDisco = match.first;
                    if (_iosStep == 0) _iosStep = 1;
                  }
                }
              });
            }
            break;
          case 'deleteBeneficiary':
            final bid = (args['id'] ?? '').toString().trim();
            if (bid.isNotEmpty) {
              BeneficiaryService.remove(id: bid, service: 'electricity').then((list) {
                if (mounted) setState(() => _beneficiaries = list);
              });
            }
            break;
        }
      }

      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: isDark ? const Color(0xFF0B1120) : const Color(0xFFF2F2F7),
          body: SafeArea(
            bottom: false,
            child: IosNativeBridge.isIos
                ? IosNativeElectricityView(
                    payload: payload,
                    onAction: handleElectricityAction,
                  )
                : AndroidNativeSubpage(
                    viewType: 'com.vtu.native_android/electricity_view',
                    payload: payload,
                    onAction: handleElectricityAction,
                  ),
          ),
        ),
      );
    }
    
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F141E) : const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: isDark ? Colors.white : Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Electricity',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.receipt_long, color: Theme.of(context).primaryColor),
            onPressed: () {}, // Optional: history
          )
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E2638) : const Color(0xFFEBEFF4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: _searchCtrl,
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black,
                    fontSize: 15,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search all billers',
                    hintStyle: TextStyle(
                      color: isDark ? Colors.white54 : Colors.black45,
                      fontSize: 15,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: isDark ? Colors.white54 : Colors.black45,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
              ),
            ),
            
            Expanded(
              child: _loading 
                ? const Center(child: DynamicBrandLoader(size: 80.0))
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    itemCount: _filteredProviders.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final p = _filteredProviders[index];
                      return Container(
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E2638) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.04),
                          ),
                          boxShadow: isDark
                              ? []
                              : [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.02),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => _selectProvider(p),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              child: Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      color: isDark ? const Color(0xFF141923) : const Color(0xFFF3F4F6),
                                      border: Border.all(
                                        color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.04),
                                      ),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: p.imagePath.isNotEmpty
                                          ? Image.asset(
                                              p.imagePath,
                                              fit: BoxFit.cover,
                                              errorBuilder: (c, e, s) => Center(
                                                child: Icon(Icons.bolt_rounded, color: Theme.of(context).primaryColor, size: 26),
                                              ),
                                            )
                                          : Center(
                                              child: Icon(Icons.bolt_rounded, color: Theme.of(context).primaryColor, size: 26),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          p.name,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: isDark ? Colors.white : Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Prepaid & Postpaid Available',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w400,
                                            color: isDark ? Colors.white38 : Colors.black38,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF3F4F6),
                                    ),
                                    child: Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      color: isDark ? Colors.white54 : Colors.black45,
                                      size: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    ),);
  }
}
