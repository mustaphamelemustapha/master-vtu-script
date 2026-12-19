import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Native SwiftUI floating glass tab bar (`NativeTabBarView`) embedded inside
/// `ShellScreen` on iOS using `UiKitView`.
class IosNativeTabBar extends StatefulWidget {
  const IosNativeTabBar({
    super.key,
    required this.selectedIndex,
    required this.isDark,
    required this.primaryHex,
    required this.onSelect,
  });

  final int selectedIndex;
  final bool isDark;
  final String primaryHex;
  final ValueChanged<int> onSelect;

  @override
  State<IosNativeTabBar> createState() => _IosNativeTabBarState();
}

class _IosNativeTabBarState extends State<IosNativeTabBar> {
  MethodChannel? _channel;

  Map<String, dynamic> get _params => {
        'selectedIndex': widget.selectedIndex,
        'isDark': widget.isDark,
        'primaryHex': widget.primaryHex,
      };

  void _onPlatformViewCreated(int viewId) {
    final channel = MethodChannel('com.vtu.native_ios/tab_bar_$viewId');
    _channel = channel;
    channel.setMethodCallHandler((call) async {
      if (call.method == 'selectTab') {
        final args = call.arguments as Map?;
        final idx = (args?['index'] as num?)?.toInt();
        if (idx != null) {
          widget.onSelect(idx);
        }
      }
      return null;
    });
    unawaited(_sync());
  }

  Future<void> _sync() async {
    final channel = _channel;
    if (channel == null) return;
    try {
      await channel.invokeMethod('updateTab', _params);
    } catch (_) {}
  }

  @override
  void didUpdateWidget(covariant IosNativeTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex ||
        oldWidget.isDark != widget.isDark ||
        oldWidget.primaryHex != widget.primaryHex) {
      unawaited(_sync());
    }
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 66,
      child: UiKitView(
        viewType: 'com.vtu.native_ios/tab_bar',
        creationParams: _params,
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: _onPlatformViewCreated,
        gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
      ),
    );
  }
}
