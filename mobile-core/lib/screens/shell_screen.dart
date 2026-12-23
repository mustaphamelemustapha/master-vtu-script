import '../config.dart';

import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'home_screen.dart';
import 'services_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';
import '../state/session.dart';
import '../services/ios_native_bridge.dart';
import '../widgets/android_native_tab_bar.dart';
import '../widgets/ios_native_tab_bar.dart';
import '../widgets/support_sheet.dart';

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});
  static const String route = '/app';

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _index = 0;
  bool _hasShownUpdatePrompt = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final session = context.read<SessionController>();
      session.addListener(_onSessionChanged);
      _checkOptionalUpdate();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _onSessionChanged() {
    _checkOptionalUpdate();
  }

  void _checkOptionalUpdate() {
    if (!mounted || _hasShownUpdatePrompt) return;
    
    final session = context.read<SessionController>();
    if (session.optionalUpdateAvailable) {
      _hasShownUpdatePrompt = true;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Update Available'),
          content: Text(
            'A new version of ${AppConfig.appName} is available. Update now to enjoy the latest features and improvements.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Later'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(context);
                final url = (!kIsWeb && Platform.isIOS) ? session.appStoreUrl : session.playStoreUrl;
                final uri = Uri.parse(url);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              child: const Text('Update Now'),
            ),
          ],
        ),
      );
    }
  }

  void _goToTab(int index) {
    setState(() => _index = index);
  }

  Widget _buildNavItem(int index, IconData activeIcon, IconData inactiveIcon, String label) {
    final isSelected = _index == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final activeColor = colorScheme.primary;
    final inactiveColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        IosNativeBridge.haptic('selection');
        _goToTab(index);
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 18.0 : 12.0, 
          vertical: 6.0
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withValues(alpha: isDark ? 0.22 : 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return ScaleTransition(scale: animation, child: child);
              },
              child: Icon(
                isSelected ? activeIcon : inactiveIcon,
                key: ValueKey<bool>(isSelected),
                color: isSelected ? activeColor : inactiveColor,
                size: 24,
              ),
            ),
            const SizedBox(height: 3),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 250),
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? activeColor : inactiveColor,
                fontFamily: Theme.of(context).textTheme.bodySmall?.fontFamily,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openWhatsAppSupport() async {
    HapticFeedback.lightImpact();
    IosNativeBridge.haptic('light');
    final session = context.read<SessionController>();
    final rawWa = session.supportWhatsApp.isNotEmpty
        ? session.supportWhatsApp
        : AppConfig.supportWhatsApp;
    final rawPhone = rawWa.replaceAll(RegExp(r'[^0-9]'), '');
    if (rawPhone.isNotEmpty) {
      final normalized =
          rawPhone.startsWith('0') ? '234${rawPhone.substring(1)}' : rawPhone;
      final msg = Uri.encodeComponent(
        'Hello ${AppConfig.appName} Support, I need assistance.',
      );
      final uri = Uri.parse('https://wa.me/$normalized?text=$msg');
      try {
        final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (ok) return;
      } catch (_) {}
      try {
        final ok = await launchUrl(uri, mode: LaunchMode.platformDefault);
        if (ok) return;
      } catch (_) {}
    }
    if (!mounted) return;
    await SupportSheet.show(
      context,
      appName: AppConfig.appName,
      whatsapp: rawWa,
      email: AppConfig.supportEmail,
      phone: AppConfig.supportPhone,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final session = context.watch<SessionController>();
    final hasWhatsApp = session.supportWhatsApp.isNotEmpty || AppConfig.supportWhatsApp.isNotEmpty;
    final screens = [
      HomeScreen(onNavigateTab: _goToTab),
      const ServicesScreen(),
      HistoryScreen(isTab: true, onBackToHome: () => _goToTab(0)),
      const ProfileScreen(),
    ];

    // Note: We use extendBody: true to allow the body to flow underneath the transparent bottom nav bar
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_index != 0) {
          _goToTab(0);
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        extendBody: true, 
        body: AnimatedIndexedStack(index: _index, children: screens),
        floatingActionButton: (_index == 0 && hasWhatsApp)
            ? Padding(
                padding: const EdgeInsets.only(right: 6, bottom: 4),
                child: Tooltip(
                  message: 'Chat on WhatsApp',
                  child: _SpringPressScale(
                    onTap: _openWhatsAppSupport,
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF25D366),
                        border: Border.all(
                          color: isDark ? const Color(0xFF1E293B) : Colors.white,
                          width: 2.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF25D366).withValues(alpha: 0.38),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: CustomPaint(
                          size: Size(28, 28),
                          painter: _WhatsAppLogoPainter(),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : null,
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        bottomNavigationBar: SafeArea(
          child: (AppConfig.brand.brand != AppBrand.kullomaData &&
                  AppConfig.brand.brand != AppBrand.yaskuData &&
                  (IosNativeBridge.isIos || Platform.isAndroid))
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: IosNativeBridge.isIos
                      ? IosNativeTabBar(
                          selectedIndex: _index,
                          isDark: isDark,
                          primaryHex:
                              '#${Theme.of(context).colorScheme.primary.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}',
                          onSelect: _goToTab,
                        )
                      : AndroidNativeTabBar(
                          selectedIndex: _index,
                          isDark: isDark,
                          primaryHex:
                              '#${Theme.of(context).colorScheme.primary.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}',
                          onSelect: _goToTab,
                        ),
                )
              : Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  height: 60,
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF131D2E).withValues(alpha: 0.95)
                        : Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.12)
                          : const Color(0xFFE2E8F0),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isDark
                            ? Colors.black.withValues(alpha: 0.35)
                            : const Color(0x10000000),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildNavItem(0, Icons.home_rounded, Icons.home_outlined, 'Home'),
                      _buildNavItem(1, Icons.grid_view_rounded, Icons.grid_view_outlined, 'Services'),
                      _buildNavItem(2, Icons.receipt_long_rounded, Icons.receipt_long_outlined, 'History'),
                      _buildNavItem(3, Icons.person_rounded, Icons.person_outline_rounded, 'Profile'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SpringPressScale extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const _SpringPressScale({required this.child, required this.onTap});

  @override
  State<_SpringPressScale> createState() => _SpringPressScaleState();
}

class _SpringPressScaleState extends State<_SpringPressScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.91 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

class _WhatsAppLogoPainter extends CustomPainter {
  const _WhatsAppLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.51, h * 0.49);
    final radius = w * 0.42;

    // Outer white speech-bubble ring with bottom-left tail
    final ringPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.095
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final bubblePath = Path();
    // Draw arc from ~140 deg around clockwise to ~110 deg, leaving a gap at bottom-left for the tail
    const startAngle = 148 * math.pi / 180;
    const sweepAngle = 326 * math.pi / 180;
    bubblePath.addArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
    );
    // Tail pointing to bottom-left corner
    final tailStart = Offset(
      center.dx + radius * math.cos(startAngle + sweepAngle),
      center.dy + radius * math.sin(startAngle + sweepAngle),
    );
    final tailEnd = Offset(
      center.dx + radius * math.cos(startAngle),
      center.dy + radius * math.sin(startAngle),
    );
    final tailTip = Offset(w * 0.09, h * 0.91);
    bubblePath.moveTo(tailStart.dx, tailStart.dy);
    bubblePath.lineTo(tailTip.dx, tailTip.dy);
    bubblePath.lineTo(tailEnd.dx, tailEnd.dy);
    canvas.drawPath(bubblePath, ringPaint);

    // Classic phone handset inside the bubble
    final phonePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final phone = Path()
      ..moveTo(w * 0.37, h * 0.31)
      ..quadraticBezierTo(w * 0.34, h * 0.31, w * 0.32, h * 0.34)
      ..quadraticBezierTo(w * 0.29, h * 0.39, w * 0.32, h * 0.46)
      ..quadraticBezierTo(w * 0.37, h * 0.58, w * 0.49, h * 0.65)
      ..quadraticBezierTo(w * 0.59, h * 0.70, h * 0.66, h * 0.67)
      ..quadraticBezierTo(w * 0.70, h * 0.65, h * 0.71, h * 0.60)
      ..quadraticBezierTo(w * 0.71, h * 0.58, h * 0.69, h * 0.57)
      ..lineTo(w * 0.62, h * 0.54)
      ..quadraticBezierTo(w * 0.60, h * 0.53, h * 0.59, h * 0.55)
      ..lineTo(w * 0.56, h * 0.58)
      ..quadraticBezierTo(w * 0.51, h * 0.56, w * 0.46, h * 0.51)
      ..quadraticBezierTo(w * 0.42, h * 0.46, h * 0.41, h * 0.42)
      ..lineTo(w * 0.44, h * 0.39)
      ..quadraticBezierTo(w * 0.45, h * 0.38, h * 0.44, h * 0.36)
      ..lineTo(w * 0.41, h * 0.31)
      ..quadraticBezierTo(w * 0.40, h * 0.31, w * 0.37, h * 0.31)
      ..close();

    canvas.drawPath(phone, phonePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AnimatedIndexedStack extends StatefulWidget {
  final int index;
  final List<Widget> children;
  final Duration duration;

  const AnimatedIndexedStack({
    super.key,
    required this.index,
    required this.children,
    this.duration = const Duration(milliseconds: 260),
  });

  @override
  State<AnimatedIndexedStack> createState() => _AnimatedIndexedStackState();
}

class _AnimatedIndexedStackState extends State<AnimatedIndexedStack>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late int _currentIndex;
  int _previousIndex = 0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.index;
    _previousIndex = widget.index;
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(AnimatedIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index != _currentIndex) {
      _previousIndex = _currentIndex;
      _currentIndex = widget.index;
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isForward = _currentIndex >= _previousIndex;
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final progress = _animation.value;
        final slideOffset = (isForward ? 20.0 : -20.0) * (1.0 - progress);
        return Opacity(
          opacity: progress.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(slideOffset, 0),
            child: child,
          ),
        );
      },
      child: IndexedStack(
        index: _currentIndex,
        children: widget.children,
      ),
    );
  }
}
