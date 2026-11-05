import '../config.dart';

import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/receipt_export_service.dart';
import 'purchase_result_sheet.dart' show ReceiptField, DetailedReceiptImage;

class EpicReceiptModal extends StatefulWidget {
  final bool isSuccess;
  final String title;
  final String amount;
  final Color primaryColor;
  final Map<String, String> details;
  final VoidCallback onSave;

  const EpicReceiptModal({
    super.key,
    required this.isSuccess,
    required this.title,
    required this.amount,
    required this.primaryColor,
    required this.details,
    required this.onSave,
  });

  @override
  State<EpicReceiptModal> createState() => _EpicReceiptModalState();
}

class _EpicReceiptModalState extends State<EpicReceiptModal> {
  bool? _showDetailsOverride;
  final GlobalKey _receiptKey = GlobalKey();
  bool _isSharing = false;

  bool get _showDetails {
    if (_showDetailsOverride != null) return _showDetailsOverride!;
    // Default to collapsed when Token is present to keep modal compact & avoid filling full screen
    final hasToken = widget.isSuccess && (widget.details.containsKey('Token') || widget.details.containsKey('token'));
    return !hasToken;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = widget.isSuccess ? const Color(0xFF10B981) : const Color(0xFFEF4444);

    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 480,
            maxHeight: MediaQuery.of(context).size.height * 0.88,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0B1120) : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            ),
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                left: -9999,
                child: RepaintBoundary(
                  key: _receiptKey,
                  child: SizedBox(
                    width: 380,
                    child: DetailedReceiptImage(
                      isSuccess: widget.isSuccess,
                      isPending: false,
                      fields: [
                        ReceiptField(label: 'Amount', value: widget.amount),
                        ...widget.details.entries.map((e) => ReceiptField(label: e.key, value: e.value)),
                      ],
                      hideAmountForCapture: false,
                    ),
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Sleek Top Drag Handle Indicator
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(top: 12, bottom: 6),
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 30),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Status Circular Badge
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                              border: Border.all(color: color.withValues(alpha: 0.25), width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: color.withValues(alpha: 0.15),
                                  blurRadius: 20,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Icon(
                              widget.isSuccess ? Icons.check_circle_rounded : Icons.cancel_rounded,
                              size: 44,
                              color: color,
                            ),
                          ).animate().scale(duration: const Duration(milliseconds: 400), curve: Curves.elasticOut),
                          const SizedBox(height: 12),
                          Text(
                            widget.isSuccess ? 'Transaction Successful' : 'Transaction Failed',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.white : const Color(0xFF0F172A),
                              letterSpacing: -0.4,
                            ),
                          ).animate().fade().slideY(begin: 0.2, duration: const Duration(milliseconds: 300)),
                          const SizedBox(height: 4),
                          Text(
                            widget.isSuccess 
                                ? 'Your request has been processed successfully.'
                                : 'We encountered an issue processing your request.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                          ).animate().fade(delay: const Duration(milliseconds: 100)).slideY(begin: 0.2),
                          
                          const SizedBox(height: 18),
                          
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: color.withValues(alpha: 0.2),
                                width: 1.5,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  widget.title.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.8,
                                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  widget.amount,
                                  style: TextStyle(
                                    fontSize: 34,
                                    fontWeight: FontWeight.w900,
                                    color: widget.isSuccess ? widget.primaryColor : const Color(0xFFEF4444),
                                    letterSpacing: -1.0,
                                  ),
                                ),
                              ],
                            ),
                          ).animate().fade(delay: const Duration(milliseconds: 200)).scale(begin: const Offset(0.95, 0.95)),
                          
                          // Dedicated Token Hero Box for Electricity Purchases
                          if (widget.isSuccess && (widget.details.containsKey('Token') || widget.details.containsKey('token'))) ...[
                            Builder(builder: (context) {
                              final tokenValue = widget.details['Token'] ?? widget.details['token'] ?? '';
                              if (tokenValue.isEmpty) return const SizedBox.shrink();
                              return Container(
                                margin: const EdgeInsets.only(top: 14),
                                width: double.infinity,
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: isDark 
                                        ? [const Color(0xFF1E3A8A), const Color(0xFF0F172A)]
                                        : [const Color(0xFFEFF6FF), const Color(0xFFDBEAFE)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFF3B82F6).withValues(alpha: 0.5),
                                    width: 1.8,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF3B82F6).withValues(alpha: isDark ? 0.2 : 0.1),
                                      blurRadius: 14,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(5),
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF2563EB),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 14),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'PREPAID METER TOKEN',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 1.2,
                                            color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E40AF),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    SelectableText(
                                      tokenValue,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 20,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.5,
                                        color: isDark ? Colors.white : const Color(0xFF1E3A8A),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Enter this 20-digit token on your meter keypad',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark ? Colors.white60 : const Color(0xFF475569),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        HapticFeedback.heavyImpact();
                                        Clipboard.setData(ClipboardData(text: tokenValue.replaceAll(RegExp(r'[^0-9]'), '')));
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Meter Token copied to clipboard!'),
                                            duration: Duration(seconds: 2),
                                            behavior: SnackBarBehavior.floating,
                                            backgroundColor: Color(0xFF2563EB),
                                          ),
                                        );
                                      },
                                      icon: const Icon(Icons.copy_rounded, size: 16),
                                      label: const Text(
                                        'Copy Token',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF2563EB),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        elevation: 0,
                                      ),
                                    ),
                                  ],
                                ),
                              ).animate().fade().scale();
                            }),
                          ],
                          
                          const SizedBox(height: 16),
                          
                          _SuccessToggle(
                            isExpanded: _showDetails,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _showDetailsOverride = !_showDetails);
                            },
                          ).animate().fade(delay: const Duration(milliseconds: 300)),
                          
                          AnimatedCrossFade(
                            firstChild: const SizedBox(width: double.infinity),
                            secondChild: Container(
                              margin: const EdgeInsets.only(top: 14),
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: Column(
                                children: widget.details.entries
                                    .where((entry) => !(widget.isSuccess && (entry.key.toLowerCase() == 'token')))
                                    .map((entry) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 14),
                                    child: _ReceiptRow(label: entry.key, value: entry.value, isDark: isDark),
                                  );
                                }).toList(),
                              ),
                            ),
                            crossFadeState: _showDetails ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                            duration: const Duration(milliseconds: 300),
                            sizeCurve: Curves.easeOutCubic,
                          ),
                          
                          const SizedBox(height: 24),
                          
                          Row(
                            children: [
                              Expanded(
                                child: TextButton(
                                  onPressed: () {
                                    HapticFeedback.selectionClick();
                                    Navigator.pop(context);
                                  },
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    backgroundColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                                  ),
                                  child: Text(
                                    'Close',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: isDark ? Colors.white : Colors.black,
                                    ),
                                  ),
                                ),
                              ),
                              if (widget.isSuccess) ...[
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: _isSharing ? null : () async {
                                      setState(() => _isSharing = true);
                                      try {
                                        await Future.delayed(const Duration(milliseconds: 100));
                                        final renderObject = _receiptKey.currentContext?.findRenderObject();
                                        if (renderObject is RenderRepaintBoundary) {
                                          final image = await renderObject.toImage(pixelRatio: 3.0);
                                          final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
                                          final imageBytes = byteData?.buffer.asUint8List();
                                          if (imageBytes != null && context.mounted) {
                                            final fields = widget.details.entries
                                                .map((e) => ReceiptField(label: e.key, value: e.value))
                                                .toList();
                                            await ReceiptExportService.shareReceiptImage(
                                              context: context,
                                              imageBytes: imageBytes,
                                              fields: fields,
                                            );
                                          }
                                        }
                                      } catch (e) {
                                        debugPrint('Error sharing receipt: $e');
                                      } finally {
                                        if (mounted) {
                                          setState(() => _isSharing = false);
                                          widget.onSave();
                                        }
                                      }
                                    },
                                    icon: _isSharing 
                                        ? const SizedBox(
                                            width: 18, height: 18, 
                                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                                          )
                                        : const Icon(Icons.share_rounded, color: Colors.white, size: 18),
                                    label: Text(
                                      _isSharing ? 'Preparing...' : 'Share Receipt',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: widget.primaryColor,
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      elevation: 2,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ).animate().fade(delay: const Duration(milliseconds: 400)).slideY(begin: 0.2),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  }
}

class _SuccessToggle extends StatelessWidget {
  final bool isExpanded;
  final VoidCallback onTap;

  const _SuccessToggle({required this.isExpanded, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Transaction Details',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              ),
            ),
            const SizedBox(width: 8),
            AnimatedRotation(
              turns: isExpanded ? 0.5 : 0.0,
              duration: const Duration(milliseconds: 300),
              child: Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20,
                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _ReceiptRow({required this.label, required this.value, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SelectableText(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
        ),
      ],
    );
  }
}

class EpicShareableReceipt extends StatelessWidget {
  final bool ok;
  final String title;
  final String amount;
  final Map<String, String> details;
  final Color primaryColor;

  const EpicShareableReceipt({
    super.key,
    required this.ok,
    required this.title,
    required this.amount,
    required this.details,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = ok ? const Color(0xFF10B981) : const Color(0xFFEF4444);
    
    return RepaintBoundary(
      child: Container(
        width: 380,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F172A) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 40,
              spreadRadius: 10,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Section
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
                      color: color,
                      size: 48,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    ok ? 'Payment Successful' : 'Payment Failed',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    amount,
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      color: primaryColor,
                      letterSpacing: -1.5,
                    ),
                  ),
                ],
              ),
            ),
            
            // ZigZag Divider
            SizedBox(
              height: 20,
              width: double.infinity,
              child: CustomPaint(
                painter: _ZigZagPainter(
                  color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                  isDark: isDark,
                ),
              ),
            ),
            
            // Details Section
            Container(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  if (ok && (details.containsKey('Token') || details.containsKey('token'))) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 24),
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E3A8A).withValues(alpha: 0.3) : const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF3B82F6), width: 1.5),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'PREPAID METER TOKEN',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                              color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E40AF),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            (details['Token'] ?? details['token'] ?? ''),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                              color: isDark ? Colors.white : const Color(0xFF1E3A8A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  ...details.entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: _ReceiptTableItem(label: entry.key, value: entry.value, isDark: isDark),
                    );
                  }),
                  
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 24),
                  
                  // Footer branding
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.bolt_rounded, color: primaryColor, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        'Powered by ${AppConfig.appName}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptTableItem extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _ReceiptTableItem({required this.label, required this.value, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 4,
          child: Text(
            value,
            textAlign: TextAlign.right,
            softWrap: true,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
        ),
      ],
    );
  }
}

class _ZigZagPainter extends CustomPainter {
  final Color color;
  final bool isDark;

  _ZigZagPainter({required this.color, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: isDark ? 0.2 : 0.05)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final path = Path();
    path.moveTo(0, 0);
    
    const double zigZagWidth = 10.0;
    const double zigZagHeight = 10.0;
    
    for (double i = 0; i < size.width; i += zigZagWidth) {
      path.lineTo(i + zigZagWidth / 2, zigZagHeight);
      path.lineTo(i + zigZagWidth, 0);
    }
    
    path.lineTo(size.width, -size.height);
    path.lineTo(0, -size.height);
    path.close();

    canvas.drawPath(path.shift(const Offset(0, 2)), shadowPaint);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
