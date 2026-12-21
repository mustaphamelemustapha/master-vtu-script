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
import '../state/session.dart';
import '../utils/balance_util.dart';
import '../widgets/android_native_subpage.dart';
import '../widgets/ios_native_cable_view.dart';
import '../widgets/purchase_loading_overlay.dart';
import '../widgets/purchase_result_sheet.dart';
import 'cable_details_screen.dart';
import 'history_screen.dart';
import '../widgets/dynamic_brand_loader.dart';


class CableProvider {
  final String id;
  final String name;

  CableProvider({required this.id, required this.name});
}

class CableScreen extends StatefulWidget {
  final String? initialProviderId;
  final String? initialSmartcard;
  const CableScreen({
    super.key,
    this.initialProviderId,
    this.initialSmartcard,
  });

  @override
  State<CableScreen> createState() => _CableScreenState();
}

class _CableScreenState extends State<CableScreen> {
  bool _loading = false;
  List<CableProvider> _providers = [
    CableProvider(id: 'dstv', name: 'DSTV'),
    CableProvider(id: 'gotv', name: 'GOTV'),
    CableProvider(id: 'startimes', name: 'Startimes'),
    CableProvider(id: 'showmax', name: 'ShowMax TV'),
  ];
  String _searchQuery = '';

  // iOS unified SwiftUI flow state
  int _iosStep = 0;
  CableProvider? _iosSelectedProvider;
  String _iosSmartcard = '';
  bool _iosVerifying = false;
  String _iosCustomerName = '';
  bool _iosLoadingPackages = false;
  List<Map<String, dynamic>> _iosPackages = [];
  String _iosSelectedPackageCode = '';
  String _iosPhone = '';
  bool _iosSubmitting = false;
  String _iosError = '';
  String? _iosRequestId;
  List<Map<String, dynamic>> _beneficiaries = [];

  Future<void> _loadBeneficiaries() async {
    final list = await BeneficiaryService.list(service: 'cable');
    if (mounted) setState(() => _beneficiaries = list);
  }

  Future<void> _saveCurrentBeneficiary() async {
    final smartcard = _iosSmartcard.trim();
    if (smartcard.length < 6) return;
    final provId = _iosSelectedProvider?.id ?? '';
    final updated = await BeneficiaryService.promptAndSave(
      context,
      service: 'cable',
      identifier: smartcard,
      provider: provId,
      hintLabel: _iosCustomerName.isNotEmpty ? _iosCustomerName : 'e.g. Living Room DSTV',
    );
    if (updated != null && mounted) {
      setState(() => _beneficiaries = updated);
    }
  }

  String _cableImagePath(String id) {
    switch (id.toLowerCase()) {
      case 'dstv': return 'assets/images/dstv.png';
      case 'gotv': return 'assets/images/gotv.png';
      case 'startimes': return 'assets/images/startimes.png';
      case 'showmax': return 'assets/images/showmax.png';
      default: return '';
    }
  }

  String _formatNaira(dynamic value) {
    final parsed = double.tryParse(value?.toString() ?? '') ?? 0;
    final parts = parsed.toStringAsFixed(2).split('.');
    final intPart = parts[0].replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
    return '₦$intPart.${parts[1]}';
  }

  @override
  void initState() {
    super.initState();
    final user = context.read<SessionController>().user;
    final phone = (user?['phone_number'] ?? user?['phone'] ?? '').toString().trim();
    if (phone.isNotEmpty) _iosPhone = phone;
    if (widget.initialSmartcard != null && widget.initialSmartcard!.isNotEmpty) {
      _iosSmartcard = widget.initialSmartcard!;
    }
    if (widget.initialProviderId != null && widget.initialProviderId!.isNotEmpty) {
      final pid = widget.initialProviderId!.toLowerCase();
      final match = _providers.where((p) => p.id.toLowerCase() == pid).toList();
      if (match.isNotEmpty) {
        _iosSelectedProvider = match.first;
        _iosStep = 1;
      }
    }
    _loadCatalog();
    _loadBeneficiaries();
  }

  Future<void> _loadCatalog() async {
    final token = (context.read<SessionController>().token ?? '').trim();
    if (token.isEmpty) return;

    if (mounted) setState(() => _loading = true);
    
    try {
      final data = await ServicesService(token: token).getCatalog();
      final raw = data['cable_providers'];
      if (raw is List && raw.isNotEmpty) {
        final providers = <CableProvider>[];
        for (final item in raw) {
          if (item is Map) {
            final id = (item['id'] ?? '').toString().trim().toLowerCase();
            final name = (item['name'] ?? id).toString().trim();
            if (id.isNotEmpty) {
              providers.add(CableProvider(
                id: id,
                name: name.isEmpty ? id.toUpperCase() : name,
              ));
            }
          }
        }
        if (mounted && providers.isNotEmpty) {
          setState(() => _providers = providers);
        }
      }
    } catch (_) {
      // Keep defaults if failed
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildProviderIcon(String id) {
    if (id == 'dstv') {
      return Image.asset('assets/images/dstv.png', width: 36, height: 36, errorBuilder: (c,e,s) => const Icon(Icons.tv, color: Color(0xFF0073C5)));
    } else if (id == 'gotv') {
      return Image.asset('assets/images/gotv.png', width: 36, height: 36, errorBuilder: (c,e,s) => const Icon(Icons.tv, color: Color(0xFF00A859)));
    } else if (id == 'startimes') {
      return Image.asset('assets/images/startimes.png', width: 36, height: 36, errorBuilder: (c,e,s) => const Icon(Icons.tv, color: Color(0xFFFFA500)));
    } else if (id == 'showmax') {
      return Image.asset('assets/images/showmax.png', width: 36, height: 36, errorBuilder: (c,e,s) => const Icon(Icons.tv, color: Color(0xFFE50914)));
    }
    return const Icon(Icons.live_tv_rounded, color: Colors.blueAccent);
  }

  Future<void> _iosLoadPackages(String providerId) async {
    final token = (context.read<SessionController>().token ?? '').trim();
    if (token.isEmpty) return;
    setState(() => _iosLoadingPackages = true);
    try {
      final data = await ServicesService(token: token).getCablePackages(provider: providerId);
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
      setState(() {
        _iosPackages = list;
        if (list.isNotEmpty) {
          _iosSelectedPackageCode = (list.first['code'] ?? '').toString();
        }
      });
    } catch (_) {
    } finally {
      if (mounted) setState(() => _iosLoadingPackages = false);
    }
  }

  Future<void> _iosVerifySmartcard() async {
    final provider = _iosSelectedProvider;
    if (provider == null || _iosVerifying) return;
    final token = (context.read<SessionController>().token ?? '').trim();
    if (token.isEmpty) return;

    final smartcard = _iosSmartcard.trim();
    if (smartcard.length < 5) {
      setState(() => _iosError = 'Enter a valid number to continue.');
      return;
    }

    if (provider.id.toLowerCase() == 'showmax') {
      setState(() {
        _iosCustomerName = '';
        _iosError = '';
        _iosStep = 2;
      });
      await _iosLoadPackages(provider.id);
      return;
    }

    setState(() {
      _iosVerifying = true;
      _iosError = '';
    });

    try {
      final res = await ServicesService(token: token).verifyCable(
        provider: provider.id,
        smartcardNumber: smartcard,
      );
      if (!mounted) return;
      if (res['ok'] == true) {
        setState(() {
          _iosCustomerName = (res['customer_name'] ?? '').toString().trim();
          _iosError = '';
          _iosStep = 2;
        });
        await _iosLoadPackages(provider.id);
      } else {
        setState(() => _iosError = (res['message'] ?? 'Unable to verify smartcard.').toString());
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _iosError = e is ApiException ? e.message : e.toString());
    } finally {
      if (mounted) setState(() => _iosVerifying = false);
    }
  }

  Future<void> _iosPurchaseCable() async {
    final provider = _iosSelectedProvider;
    if (provider == null || _iosSubmitting) return;
    final token = (context.read<SessionController>().token ?? '').trim();
    if (token.isEmpty) return;

    final pkg = _iosPackages.firstWhere(
      (p) => (p['code'] ?? '').toString() == _iosSelectedPackageCode,
      orElse: () => _iosPackages.isNotEmpty ? _iosPackages.first : <String, dynamic>{},
    );
    if (pkg.isEmpty) {
      setState(() => _iosError = 'Please select a package.');
      return;
    }
    final packageCode = (pkg['code'] ?? '').toString();
    final packageName = (pkg['name'] ?? packageCode).toString();
    final amount = double.tryParse((pkg['price'] ?? pkg['amount'] ?? 0).toString()) ?? 0;
    final phone = _iosPhone.replaceAll(RegExp(r'\D'), '').trim();
    if (phone.length < 10) {
      setState(() => _iosError = 'Enter a valid phone number.');
      return;
    }

    final authorized = await PurchaseAuthService.authorizePin(
      context: context,
      reason: 'cable TV subscription',
      preferredMethod: PurchaseAuthService.methodAuto,
    );
    if (!mounted || !authorized) return;

    setState(() {
      _iosSubmitting = true;
      _iosError = '';
    });
    PurchaseLoadingOverlay.show(context, title: 'Processing order');

    try {
      _iosRequestId ??= buildRequestId('cable');
      final res = await ServicesService(token: token).purchaseCable(
        provider: provider.id,
        smartcardNumber: _iosSmartcard,
        phoneNumber: phone,
        packageCode: packageCode,
        amount: amount,
        customerName: _iosCustomerName.isNotEmpty ? _iosCustomerName : null,
        clientRequestId: _iosRequestId,
      );
      if (!mounted) return;
      PurchaseLoadingOverlay.hide();

      final rawStatus = (res['status'] ?? 'failed').toString().toLowerCase();
      final status = (rawStatus == 'success' || rawStatus == 'completed' || rawStatus == 'delivered')
          ? 'success'
          : ((rawStatus == 'pending' || rawStatus == 'processing') ? 'pending' : 'failed');
      final ref = (res['reference'] ?? _iosRequestId ?? '—').toString();

      if (status != 'failed') {
        ApiClient.invalidate('/transactions/me');
        ApiClient.invalidate('/wallet/me');
        context.read<SessionController>().refreshBalance();
        _iosRequestId = null;
      }

      final primaryHex =
          '#${Theme.of(context).colorScheme.primary.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
      final userName = (context.read<SessionController>().user?['full_name'] ?? 'User').toString();

      if (IosNativeBridge.isIos) {
        await IosNativeBridge.showReceiptSheet(
          appName: AppConfig.appName,
          title: status == 'success'
              ? 'Subscription Renewed'
              : (status == 'pending' ? 'Order Pending' : 'Order Failed'),
          subtitle: status == 'success'
              ? '${provider.name} bouquet renewed successfully.'
              : (res['message'] ?? 'Transaction could not be completed.').toString(),
          amount: _formatNaira(amount),
          status: status,
          primaryHex: primaryHex,
          logoAsset: AppConfig.logoAssetPath,
          rows: [
            {'label': 'Provider', 'value': provider.name},
            {'label': 'Bouquet', 'value': packageName},
            {'label': 'Smartcard', 'value': _iosSmartcard},
            if (_iosCustomerName.isNotEmpty) {'label': 'Customer', 'value': _iosCustomerName},
            {'label': 'Sender', 'value': userName},
            {'label': 'Phone', 'value': phone},
            {'label': 'Reference', 'value': ref},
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
                ? 'Subscription Renewed'
                : (status == 'pending' ? 'Order Pending' : 'Order Failed'),
            subtitle: status == 'success'
                ? '${provider.name} bouquet renewed successfully.'
                : (res['message'] ?? 'Transaction could not be completed.').toString(),
            fields: [
              ReceiptField(label: 'Amount', value: _formatNaira(amount)),
              ReceiptField(label: 'Provider', value: provider.name),
              ReceiptField(label: 'Bouquet', value: packageName),
              ReceiptField(label: 'Smartcard', value: _iosSmartcard),
              if (_iosCustomerName.isNotEmpty)
                ReceiptField(label: 'Customer', value: _iosCustomerName),
              ReceiptField(label: 'Reference', value: ref),
            ],
          ),
        );
      }
      if (status != 'failed' && mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;
      PurchaseLoadingOverlay.hide();
      setState(() => _iosError = e is ApiException ? e.message : e.toString());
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
      final walletBal = _formatNaira(getUserBalance(context));

      final payload = <String, dynamic>{
        'primaryHex': primaryHex,
        'isDark': isDark,
        'walletBalance': walletBal,
        'step': _iosStep,
        'providers': _providers
            .map((p) => {
                  'id': p.id,
                  'name': p.name,
                  'imagePath': _cableImagePath(p.id),
                })
            .toList(),
        'selectedProviderId': _iosSelectedProvider?.id ?? '',
        'selectedProviderName': _iosSelectedProvider?.name ?? '',
        'selectedProviderImage': _iosSelectedProvider != null ? _cableImagePath(_iosSelectedProvider!.id) : '',
        'smartcardNumber': _iosSmartcard,
        'verifying': _iosVerifying,
        'customerName': _iosCustomerName,
        'loadingPackages': _iosLoadingPackages,
        'packages': _iosPackages
            .map((p) => {
                  'code': (p['code'] ?? '').toString(),
                  'name': (p['name'] ?? p['code'] ?? '').toString(),
                  'price': _formatNaira(p['price'] ?? p['amount'] ?? 0),
                })
            .toList(),
        'selectedPackageCode': _iosSelectedPackageCode,
        'phone': _iosPhone,
        'submitting': _iosSubmitting,
        'errorMessage': _iosError,
        'beneficiaries': _beneficiaries,
      };

      void handleCableAction(String action, Map<String, dynamic> args) {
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
          case 'selectProvider':
            final id = (args['id'] ?? '').toString();
            final match = _providers.where((p) => p.id == id).toList();
            if (match.isNotEmpty) {
              setState(() {
                _iosSelectedProvider = match.first;
                _iosError = '';
                _iosCustomerName = '';
                _iosPackages = [];
                _iosSelectedPackageCode = '';
                _iosStep = 1;
              });
            }
            break;
          case 'smartcardChanged':
            setState(() {
              _iosSmartcard = (args['smartcard'] ?? '').toString();
              _iosError = '';
            });
            break;
          case 'verifySmartcard':
            _iosVerifySmartcard();
            break;
          case 'selectPackage':
            setState(() {
              _iosSelectedPackageCode = (args['code'] ?? '').toString();
            });
            break;
          case 'phoneChanged':
            setState(() {
              _iosPhone = (args['phone'] ?? '').toString();
              _iosError = '';
            });
            break;
          case 'buy':
            _iosPurchaseCable();
            break;
          case 'saveBeneficiary':
            _saveCurrentBeneficiary();
            break;
          case 'selectBeneficiary':
            final idVal = (args['identifier'] ?? '').toString().trim();
            final provId = (args['provider'] ?? '').toString().trim().toLowerCase();
            if (idVal.isNotEmpty) {
              setState(() {
                _iosSmartcard = idVal;
                _iosError = '';
                _iosCustomerName = '';
                _iosPackages = [];
                _iosSelectedPackageCode = '';
                if (provId.isNotEmpty) {
                  final match = _providers.where((p) => p.id.toLowerCase() == provId).toList();
                  if (match.isNotEmpty) {
                    _iosSelectedProvider = match.first;
                    if (_iosStep == 0) _iosStep = 1;
                  }
                }
              });
            }
            break;
          case 'deleteBeneficiary':
            final bid = (args['id'] ?? '').toString().trim();
            if (bid.isNotEmpty) {
              BeneficiaryService.remove(id: bid, service: 'cable').then((list) {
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
                ? IosNativeCableView(
                    payload: payload,
                    onAction: handleCableAction,
                  )
                : AndroidNativeSubpage(
                    viewType: 'com.vtu.native_android/cable_view',
                    payload: payload,
                    onAction: handleCableAction,
                  ),
          ),
        ),
      );
    }

    final filtered = _providers
        .where((p) => p.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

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
          'Cable TV',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.receipt_long_rounded, color: isDark ? Colors.white : Colors.black, size: 22),
            onPressed: () {},
          )
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Text(
                'Select Biller',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white54 : Colors.grey.shade600,
                ),
              ),
            ),
            
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E2638) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: isDark ? [] : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: _loading && _providers.length == 4 // Default length
                      ? const Center(child: DynamicBrandLoader(size: 80.0))
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: filtered.length,
                          separatorBuilder: (context, index) => Divider(
                            height: 1,
                            thickness: 1,
                            color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05),
                            indent: 72,
                          ),
                          itemBuilder: (context, index) {
                            final provider = filtered[index];
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              leading: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: _buildProviderIcon(provider.id),
                                ),
                              ),
                              title: Text(
                                provider.name,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              trailing: Icon(
                                Icons.chevron_right,
                                color: Theme.of(context).primaryColor,
                                size: 20,
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CableDetailsScreen(provider: provider),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    ),);
  }
}
