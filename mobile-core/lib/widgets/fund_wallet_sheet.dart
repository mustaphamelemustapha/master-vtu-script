import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../config.dart';
import '../services/wallet_service.dart';
import '../state/session.dart';

class FundWalletSheet extends StatefulWidget {
  const FundWalletSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const FundWalletSheet(),
    );
  }

  @override
  State<FundWalletSheet> createState() => _FundWalletSheetState();
}

class _FundWalletSheetState extends State<FundWalletSheet> {
  // Navigation step: 0 = Add Balance (Main), 1 = Account Picker, 2 = BVN Input
  int _currentStep = 0;

  bool _loading = true;
  bool _creating = false;
  String? _error;
  List<Map<String, dynamic>> _accounts = [];
  bool _showAccounts = true;
  bool _bannerDismissed = false;
  bool _useNin = true; // Default to NIN for user safety & comfort

  // Selected account in Step 1
  String _selectedProviderKey = 'moniepoint'; // 'moniepoint' or 'palmpay'

  // BVN Controller for Step 2
  final TextEditingController _bvnController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadAccounts();
    _bvnController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _bvnController.dispose();
    super.dispose();
  }

  Future<void> _loadAccounts({bool silent = false}) async {
    final token = (context.read<SessionController>().token ?? '').trim();
    if (token.isEmpty) {
      if (mounted) setState(() { _loading = false; _error = 'Not authenticated'; });
      return;
    }

    if (!silent) {
      setState(() => _loading = true);
    }

    try {
      final res = await WalletService(token: token).getBankAccounts(forceRefresh: true);
      final List raw = res['accounts'] ?? [];
      
      if (raw.isNotEmpty) {
        final accounts = raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        
        accounts.sort((a, b) {
          final aName = (a['bank_name'] ?? '').toString().toLowerCase();
          final bName = (b['bank_name'] ?? '').toString().toLowerCase();
          if (aName.contains('moniepoint') && !bName.contains('moniepoint')) return -1;
          if (!aName.contains('moniepoint') && bName.contains('moniepoint')) return 1;
          if (aName.contains('palmpay') && !bName.contains('palmpay')) return -1;
          if (!aName.contains('palmpay') && bName.contains('palmpay')) return 1;
          return 0;
        });

        if (mounted) {
          setState(() {
            _accounts = accounts;
            _loading = false;
            _error = null;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _accounts = [];
            _loading = false;
            _error = null;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Failed to load account details.';
        });
      }
    }
  }

  bool _hasBank(String keyword) {
    final key = keyword.toLowerCase().trim();
    return _accounts.any((acc) {
      final bName = (acc['bank_name'] ?? '').toString().toLowerCase();
      final accNum = (acc['account_number'] ?? '').toString().trim();
      return bName.contains(key) && accNum.isNotEmpty;
    });
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Account number copied to clipboard!'),
        backgroundColor: Color(0xFF10B981),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _shareDetails(String bank, String accNum, String accName) {
    final text = 'Please fund my ${AppConfig.appName} wallet with these details:\n\n'
        'Bank: $bank\n'
        'Account Number: $accNum\n'
        'Account Name: $accName';
    Share.share(text);
  }

  String _formatAccountNumber(String value) {
    final digits = value.replaceAll(RegExp(r'\s+'), '');
    if (digits.isEmpty) return '';
    if (digits.length == 10) {
      return '${digits.substring(0, 4)} ${digits.substring(4, 8)} ${digits.substring(8)}';
    }
    return digits;
  }

  Future<void> _handleCreateWithBvn() async {
    final idVal = _bvnController.text.trim();
    final idTypeLabel = _useNin ? 'NIN' : 'BVN';
    if (idVal.length != 11) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter a valid 11-digit $idTypeLabel'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final token = (context.read<SessionController>().token ?? '').trim();
    if (token.isEmpty) return;

    setState(() => _creating = true);

    try {
      final res = await WalletService(token: token).createBankAccounts(
        nin: _useNin ? idVal : null,
        bvn: !_useNin ? idVal : null,
      );
      final rawAccounts = res['accounts'] as List? ?? [];

      if (mounted) {
        HapticFeedback.mediumImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Virtual bank account created successfully!'),
            backgroundColor: Color(0xFF10B981),
            duration: Duration(seconds: 3),
          ),
        );
        _bvnController.clear();
        await _loadAccounts(silent: true);
        setState(() {
          _creating = false;
          _currentStep = 0; // Return to main accounts screen
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _creating = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString().replaceAll("Exception:", "").trim()}'),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final sheetSurfaceColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);

    return AnimatedPadding(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        child: Container(
          color: bgColor,
          child: SafeArea(
            top: false,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.05, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: _buildCurrentStep(isDark, sheetSurfaceColor, textColor),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentStep(bool isDark, Color cardColor, Color textColor) {
    switch (_currentStep) {
      case 1:
        return _buildAccountPickerStep(isDark, cardColor, textColor);
      case 2:
        return _buildBvnInputStep(isDark, cardColor, textColor);
      case 0:
      default:
        return _buildMainAddBalanceStep(isDark, cardColor, textColor);
    }
  }

  // ==========================================
  // STEP 0: MAIN ADD BALANCE SHEET (Screenshot 1)
  // ==========================================
  Widget _buildMainAddBalanceStep(bool isDark, Color cardColor, Color textColor) {
    return Column(
      key: const ValueKey('step_0_main'),
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12),
        // Handle bar
        Container(
          width: 44,
          height: 4,
          decoration: BoxDecoration(
            color: textColor.withOpacity(0.18),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 14),

        // Header: Close | Add Balance | Plus (+)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: textColor.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Close',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2563EB),
                    ),
                  ),
                ),
              ),
              Text(
                'Add Balance',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                  letterSpacing: -0.3,
                ),
              ),
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() => _currentStep = 1);
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: textColor.withOpacity(0.06),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.add, color: const Color(0xFF2563EB), size: 22),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Segmented Control: Accounts | Cards
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0).withOpacity(0.6),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _showAccounts = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _showAccounts ? const Color(0xFF2563EB) : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: _showAccounts ? [
                          BoxShadow(
                            color: const Color(0xFF2563EB).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ] : [],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.account_balance,
                            size: 16,
                            color: _showAccounts ? Colors.white : textColor.withOpacity(0.6),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Accounts',
                            style: TextStyle(
                              color: _showAccounts ? Colors.white : textColor.withOpacity(0.6),
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _showAccounts = false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: !_showAccounts ? (isDark ? const Color(0xFF334155) : Colors.white) : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: !_showAccounts ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ] : [],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.credit_card,
                            size: 16,
                            color: !_showAccounts ? textColor : textColor.withOpacity(0.6),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Cards',
                            style: TextStyle(
                              color: !_showAccounts ? textColor : textColor.withOpacity(0.6),
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Accounts or Cards body
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.62,
          ),
          child: _showAccounts
              ? _buildAccountsList(isDark, cardColor, textColor)
              : _buildCardsList(textColor),
        ),
      ],
    );
  }

  Widget _buildAccountsList(bool isDark, Color cardColor, Color textColor) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 60),
        child: Center(
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      );
    }

    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 40),
            const SizedBox(height: 12),
            Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.redAccent)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _loadAccounts(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Try Again', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      children: [
        // Announcement Banner
        if (!_bannerDismissed) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF292524) : const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? const Color(0xFF44403C) : const Color(0xFFFDE68A),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.campaign, color: Color(0xFFD97706), size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Send money to any of the listed accounts via bank transfer, and it will reflect in your ${AppConfig.appName} wallet.',
                    style: TextStyle(
                      color: isDark ? const Color(0xFFFDE047) : const Color(0xFF92400E),
                      fontSize: 12.5,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => _bannerDismissed = true),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.05),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, size: 14, color: isDark ? Colors.white60 : Colors.black54),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Accounts List
        if (_accounts.isEmpty) ...[
          Container(
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Icon(Icons.account_balance_wallet_outlined, size: 48, color: textColor.withOpacity(0.3)),
                const SizedBox(height: 12),
                Text(
                  'No virtual accounts yet',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tap the + icon above to generate dedicated virtual bank accounts.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: textColor.withOpacity(0.6)),
                ),
              ],
            ),
          ),
        ] else ...[
          ...List.generate(_accounts.length, (index) {
            return _buildBankCard(_accounts[index], isDark, cardColor, textColor);
          }),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildCardsList(Color textColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.credit_card_outlined, size: 48, color: textColor.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(
            'Instant Debit Card Funding',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor),
          ),
          const SizedBox(height: 6),
          Text(
            'Fund your account instantly using any Nigerian Debit or Credit Card via Paystack.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: textColor.withOpacity(0.6)),
          ),
        ],
      ),
    );
  }

  Widget _buildBankCard(Map<String, dynamic> account, bool isDark, Color cardColor, Color textColor) {
    final rawBank = (account['bank_name'] ?? 'Bank').toString().trim();
    final bankName = rawBank.toLowerCase().contains('titan') || rawBank.toLowerCase().contains('paystack')
        ? 'Paystack-Titan'
        : rawBank.toLowerCase().contains('moniepoint')
            ? 'Moniepoint MFB'
            : rawBank.toLowerCase().contains('palmpay')
                ? 'PalmPay'
                : rawBank.toLowerCase().contains('safehaven')
                    ? 'Safehaven MFB'
                    : rawBank;
    final accountNumber = (account['account_number'] ?? '').toString();
    final accountName = (account['account_name'] ?? '').toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: textColor.withOpacity(0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bank Header
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: textColor.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.account_balance, color: textColor.withOpacity(0.8), size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  bankName,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Subtitle
          Text(
            'Add money via mobile or internet banking',
            style: TextStyle(color: textColor.withOpacity(0.55), fontSize: 13, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),

          // Big Account Number
          Text(
            _formatAccountNumber(accountNumber),
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.0,
              color: textColor,
            ),
          ),
          const SizedBox(height: 20),

          // Action Buttons: Copy Number (Blue) | Share Details (Green)
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _copyToClipboard(accountNumber),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.copy_rounded, color: Color(0xFF2563EB), size: 16),
                        SizedBox(width: 8),
                        Text(
                          'Copy Number',
                          style: TextStyle(
                            color: Color(0xFF2563EB),
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () => _shareDetails(bankName, accountNumber, accountName),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.ios_share, color: Colors.white, size: 16),
                        SizedBox(width: 8),
                        Text(
                          'Share Details',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // STEP 1: ACCOUNT NUMBER PICKER (Screenshot 2)
  // ==========================================
  Widget _buildAccountPickerStep(bool isDark, Color cardColor, Color textColor) {
    final has9psb = _hasBank('9psb');
    final hasSafehaven = _hasBank('safehaven');
    final hasPaga = _hasBank('paga') || _hasBank('aspfiy');
    final hasMoniepoint = _hasBank('moniepoint');
    final hasPalmpay = _hasBank('palmpay');

    return Column(
      key: const ValueKey('step_1_picker'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Center(
          child: Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: textColor.withOpacity(0.18),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Header: Cancel (left) | Account number (center)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () => setState(() => _currentStep = 0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: textColor.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                ),
              ),
              Text(
                'Account number',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              const SizedBox(width: 60), // balance header
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Hero title
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: 24,
                color: textColor,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.5,
              ),
              children: const [
                TextSpan(
                  text: 'Account. ',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
                TextSpan(text: 'Which one works for you?'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Scrollable Options Container
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.52,
          ),
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              // SECTION 1: No BVN needed
              _buildPickerSectionCard(
                isDark: isDark,
                cardColor: cardColor,
                textColor: textColor,
                title: 'No BVN needed',
                subtitle: 'Ready in seconds',
                badgeText: 'Free',
                hasActiveBadge: has9psb || hasSafehaven || hasPaga,
                children: [
                  _buildPickerOptionRow(
                    isDark: isDark,
                    textColor: textColor,
                    bankName: '9PSB Bank',
                    subName: '9PSB Bank',
                    isOwned: has9psb,
                    isSelected: false,
                    onTap: () {
                      if (has9psb) setState(() => _currentStep = 0);
                    },
                  ),
                  _buildDivider(textColor),
                  _buildPickerOptionRow(
                    isDark: isDark,
                    textColor: textColor,
                    bankName: 'Safehaven MFB',
                    subName: 'Safehaven MFB',
                    isOwned: hasSafehaven,
                    isSelected: false,
                    onTap: () {
                      if (hasSafehaven) setState(() => _currentStep = 0);
                    },
                  ),
                  _buildDivider(textColor),
                  _buildPickerOptionRow(
                    isDark: isDark,
                    textColor: textColor,
                    bankName: 'Paga',
                    subName: 'Paga (Instant)',
                    isOwned: hasPaga,
                    isSelected: false,
                    onTap: () {
                      if (hasPaga) setState(() => _currentStep = 0);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // SECTION 2: NIN / BVN required
              _buildPickerSectionCard(
                isDark: isDark,
                cardColor: cardColor,
                textColor: textColor,
                title: 'NIN required',
                subtitle: 'Verified safely with your 11-digit NIN',
                badgeText: 'Free',
                hasActiveBadge: hasMoniepoint && hasPalmpay,
                children: [
                  _buildPickerOptionRow(
                    isDark: isDark,
                    textColor: textColor,
                    bankName: 'Moniepoint',
                    subName: 'Opens with your NIN or BVN',
                    isOwned: hasMoniepoint,
                    isSelected: !hasMoniepoint && _selectedProviderKey == 'moniepoint',
                    onTap: () {
                      if (hasMoniepoint) {
                        setState(() => _currentStep = 0);
                      } else {
                        setState(() => _selectedProviderKey = 'moniepoint');
                      }
                    },
                  ),
                  _buildDivider(textColor),
                  _buildPickerOptionRow(
                    isDark: isDark,
                    textColor: textColor,
                    bankName: 'PalmPay',
                    subName: 'Opens with your NIN or BVN',
                    isOwned: hasPalmpay,
                    isSelected: !hasPalmpay && _selectedProviderKey == 'palmpay',
                    onTap: () {
                      if (hasPalmpay) {
                        setState(() => _currentStep = 0);
                      } else {
                        setState(() => _selectedProviderKey = 'palmpay');
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),

        // Bottom Button: "Show my number"
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    // If selected bank is not owned, transition to BVN input step
                    if (_selectedProviderKey == 'moniepoint' && !hasMoniepoint) {
                      setState(() => _currentStep = 2);
                    } else if (_selectedProviderKey == 'palmpay' && !hasPalmpay) {
                      setState(() => _currentStep = 2);
                    } else {
                      // Already has accounts, go back to main screen
                      setState(() => _currentStep = 0);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  child: const Text(
                    'Show my number',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Money you transfer to your ${AppConfig.appName} account number lands in your wallet.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textColor.withOpacity(0.5),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPickerSectionCard({
    required bool isDark,
    required Color cardColor,
    required Color textColor,
    required String title,
    required String subtitle,
    required String badgeText,
    required bool hasActiveBadge,
    required List<Widget> children,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: hasActiveBadge ? const Color(0xFF2563EB) : textColor.withOpacity(0.08),
              width: hasActiveBadge ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section Header
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: textColor.withOpacity(0.55),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      badgeText,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF10B981),
                      ),
                    ),
                  ],
                ),
              ),
              _buildDivider(textColor),
              // Bank Rows
              ...children,
            ],
          ),
        ),
        if (hasActiveBadge)
          Positioned(
            top: -10,
            right: 18,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFD1FAE5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3)),
              ),
              child: const Text(
                'You have this',
                style: TextStyle(
                  color: Color(0xFF059669),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPickerOptionRow({
    required bool isDark,
    required Color textColor,
    required String bankName,
    required String subName,
    required bool isOwned,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.account_balance, color: Color(0xFF2563EB), size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bankName,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subName,
                    style: TextStyle(
                      fontSize: 12,
                      color: textColor.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),
            if (isOwned)
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: Color(0xFF10B981),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 16),
              )
            else
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? const Color(0xFF2563EB) : textColor.withOpacity(0.3),
                    width: isSelected ? 6 : 1.5,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider(Color textColor) {
    return Divider(
      height: 1,
      thickness: 1,
      color: textColor.withOpacity(0.06),
    );
  }

  // ==========================================
  // STEP 2: YOUR BVN INPUT (Screenshot 3)
  // ==========================================
  Widget _buildBvnInputStep(bool isDark, Color cardColor, Color textColor) {
    final bvnLength = _bvnController.text.trim().length;
    final isReady = bvnLength == 11;

    return Column(
      key: const ValueKey('step_2_bvn'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Center(
          child: Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: textColor.withOpacity(0.18),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Header: Back (left) | Account number (center)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () => setState(() => _currentStep = 1),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: textColor.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Back',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                ),
              ),
              Text(
                'Account number',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              const SizedBox(width: 50), // balance
            ],
          ),
        ),
        // Mode Toggle: NIN (Recommended) | BVN
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0).withOpacity(0.6),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (!_useNin) {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _useNin = true;
                          _bvnController.clear();
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: _useNin ? const Color(0xFF2563EB) : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: _useNin
                            ? [
                                BoxShadow(
                                  color: const Color(0xFF2563EB).withOpacity(0.3),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : [],
                      ),
                      child: const Center(
                        child: Text(
                          'NIN (Recommended)',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (_useNin) {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _useNin = false;
                          _bvnController.clear();
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: !_useNin ? (isDark ? const Color(0xFF334155) : Colors.white) : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: !_useNin
                            ? [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : [],
                      ),
                      child: Center(
                        child: Text(
                          'BVN',
                          style: TextStyle(
                            color: !_useNin ? textColor : textColor.withOpacity(0.55),
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Title: "Your NIN" or "Your BVN"
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            _useNin ? 'Your NIN' : 'Your BVN',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: textColor,
              letterSpacing: -0.5,
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Subtitle explanation
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            _useNin
                ? 'Your bank needs your National Identity Number to open the account in your name. NIN is 100% safe, verified once, and never stored.'
                : 'Your bank needs this to open the account in your name. We send it once and never store it.',
            style: TextStyle(
              fontSize: 14,
              height: 1.45,
              color: textColor.withOpacity(0.6),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: 24),

        // 11-digit Input Field
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isReady
                    ? const Color(0xFF2563EB)
                    : textColor.withOpacity(0.12),
                width: isReady ? 1.5 : 1.0,
              ),
            ),
            child: TextField(
              controller: _bvnController,
              keyboardType: TextInputType.number,
              maxLength: 11,
              style: TextStyle(
                fontSize: 20,
                letterSpacing: 2.0,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: InputDecoration(
                border: InputBorder.none,
                counterText: '',
                hintText: _useNin ? '11-digit  NIN' : '11-digit  BVN',
                hintStyle: TextStyle(
                  fontSize: 18,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w500,
                  color: textColor.withOpacity(0.3),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 40),

        // Bottom Button: "Create it"
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: (isReady && !_creating) ? _handleCreateWithBvn : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: isReady ? const Color(0xFF2563EB) : const Color(0xFF94A3B8),
                disabledBackgroundColor: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              child: _creating
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'Create it',
                      style: TextStyle(
                        color: isReady ? Colors.white : Colors.white70,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
