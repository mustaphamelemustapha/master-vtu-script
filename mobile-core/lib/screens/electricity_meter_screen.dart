import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/services_service.dart';
import '../state/session.dart';
import 'electricity_screen.dart';
import 'electricity_amount_screen.dart';
import '../services/api_client.dart';

class ElectricityMeterScreen extends StatefulWidget {
  final ElectricityProvider provider;

  const ElectricityMeterScreen({
    super.key,
    required this.provider,
  });

  @override
  State<ElectricityMeterScreen> createState() => _ElectricityMeterScreenState();
}

class _ElectricityMeterScreenState extends State<ElectricityMeterScreen> {
  final TextEditingController _meterCtrl = TextEditingController();
  String _meterType = 'prepaid';
  bool _verifying = false;
  String? _error;

  @override
  void dispose() {
    _meterCtrl.dispose();
    super.dispose();
  }

  Future<void> _verifyMeter() async {
    final token = (context.read<SessionController>().token ?? '').trim();
    if (token.isEmpty) return;

    final meterNumber = _meterCtrl.text.replaceAll(RegExp(r'\D'), '');
    if (meterNumber.length < 5) {
      setState(() => _error = 'Enter a valid meter number.');
      return;
    }

    setState(() {
      _verifying = true;
      _error = null;
    });

    try {
      final res = await ServicesService(token: token).verifyElectricity(
        disco: widget.provider.discoId,
        meterType: _meterType,
        meterNumber: meterNumber,
      );
      final ok = res['ok'] == true;
      
      if (!mounted) return;
      
      if (ok) {
        final customerName = (res['customer_name'] ?? '').toString().trim();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ElectricityAmountScreen(
              provider: widget.provider.copyWith(type: _meterType),
              meterNumber: meterNumber,
              customerName: customerName,
            ),
          ),
        );
      } else {
        setState(() {
          _error = (res['message'] ?? 'Unable to verify meter number.').toString();
        });
      }
    } catch (e) {
      final msg = e is ApiException ? e.message : e.toString();
      if (!mounted) return;
      setState(() {
        _error = msg.isNotEmpty ? msg : 'Unable to verify meter number right now.';
      });
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
          'Electricity',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 24),
              // Provider Logo
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: isDark ? const Color(0xFF1E2638) : Colors.white,
                  border: Border.all(
                    color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: widget.provider.imagePath.isNotEmpty
                      ? Image.asset(
                          widget.provider.imagePath,
                          fit: BoxFit.cover,
                          errorBuilder: (c, e, s) => Center(
                            child: Icon(Icons.bolt_rounded, color: Theme.of(context).primaryColor, size: 32),
                          ),
                        )
                      : Center(
                          child: Icon(Icons.bolt_rounded, color: Theme.of(context).primaryColor, size: 32),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              // Provider Name
              Text(
                widget.provider.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Meter Type Selector (Prepaid / Postpaid)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Meter Type',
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
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E2638) : const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _meterType = 'prepaid'),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _meterType == 'prepaid'
                                ? (isDark ? const Color(0xFF0F141E) : Colors.white)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: _meterType == 'prepaid'
                                ? [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 4, offset: const Offset(0, 2))]
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              'Prepaid (Token)',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: _meterType == 'prepaid' ? FontWeight.w700 : FontWeight.w500,
                                color: _meterType == 'prepaid'
                                    ? (isDark ? Colors.white : Colors.black)
                                    : (isDark ? Colors.white54 : Colors.grey),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _meterType = 'postpaid'),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _meterType == 'postpaid'
                                ? (isDark ? const Color(0xFF0F141E) : Colors.white)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: _meterType == 'postpaid'
                                ? [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 4, offset: const Offset(0, 2))]
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              'Postpaid (Bill)',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: _meterType == 'postpaid' ? FontWeight.w700 : FontWeight.w500,
                                color: _meterType == 'postpaid'
                                    ? (isDark ? Colors.white : Colors.black)
                                    : (isDark ? Colors.white54 : Colors.grey),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Meter Number Field
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Enter Meter Number',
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
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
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
                    Icon(
                      Icons.electric_meter_outlined,
                      color: isDark ? Colors.white38 : Colors.grey.shade500,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _meterCtrl,
                        keyboardType: TextInputType.number,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        decoration: InputDecoration(
                          hintText: 'e.g. 0142 8912 345',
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
                        onChanged: (_) {
                          if (_error != null) setState(() => _error = null);
                        },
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
              
              const Spacer(),
              
              // Continue Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _verifying ? null : _verifyMeter,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    disabledBackgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: _verifying
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text(
                        'Continue',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
