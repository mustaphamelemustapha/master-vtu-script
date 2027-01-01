import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

/// Native Jetpack Compose floating capsule tab bar (`ComposeTabBarView`)
/// embedded inside `ShellScreen` on Android.
class AndroidNativeTabBar extends StatefulWidget {
  const AndroidNativeTabBar({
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
  State<AndroidNativeTabBar> createState() => _AndroidNativeTabBarState();
}

class _AndroidNativeTabBarState extends State<AndroidNativeTabBar> {
  MethodChannel? _channel;

  Map<String, dynamic> get _params => {
        'selectedIndex': widget.selectedIndex,
        'isDark': widget.isDark,
        'primaryHex': widget.primaryHex,
      };

  void _onPlatformViewCreated(int viewId) {
    final channel = MethodChannel('com.vtu.native_android/tab_bar_$viewId');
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
  void didUpdateWidget(covariant AndroidNativeTabBar oldWidget) {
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
      child: PlatformViewLink(
        viewType: 'com.vtu.native_android/tab_bar',
        surfaceFactory: (context, controller) {
          return AndroidViewSurface(
            controller: controller as AndroidViewController,
            gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
              Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
            },
            hitTestBehavior: PlatformViewHitTestBehavior.opaque,
          );
        },
        onCreatePlatformView: (params) {
          return PlatformViewsService.initSurfaceAndroidView(
            id: params.id,
            viewType: 'com.vtu.native_android/tab_bar',
            layoutDirection: TextDirection.ltr,
            creationParams: _params,
            creationParamsCodec: const StandardMessageCodec(),
            onFocus: () => params.onFocusChanged(true),
          )
            ..addOnPlatformViewCreatedListener(params.onPlatformViewCreated)
            ..addOnPlatformViewCreatedListener(_onPlatformViewCreated)
            ..create();
        },
      ),
    );
  }
}
