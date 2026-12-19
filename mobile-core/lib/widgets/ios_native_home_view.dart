import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Embeds the native SwiftUI homepage (`NativeHomeView`) inside Flutter's tab
/// shell via `UiKitView`, keeping Flutter in charge of API data, feature flags,
/// navigation, receipts, and funding sheets.
class IosNativeHomeView extends StatefulWidget {
  const IosNativeHomeView({
    super.key,
    required this.payload,
    required this.onAction,
    this.onRefresh,
  });

  final Map<String, dynamic> payload;
  final void Function(String action, Map<String, dynamic> args) onAction;
  final Future<void> Function()? onRefresh;

  @override
  State<IosNativeHomeView> createState() => _IosNativeHomeViewState();
}

class _IosNativeHomeViewState extends State<IosNativeHomeView> {
  MethodChannel? _channel;

  void _onPlatformViewCreated(int viewId) {
    final channel = MethodChannel('com.vtu.native_ios/home_view_$viewId');
    _channel = channel;
    channel.setMethodCallHandler(_handleNativeCall);
    // Push the latest state immediately after native view mounts.
    unawaited(_pushPayload(widget.payload));
  }

  Future<dynamic> _handleNativeCall(MethodCall call) async {
    final args = (call.arguments is Map)
        ? Map<String, dynamic>.from(
            (call.arguments as Map).map((k, v) => MapEntry(k.toString(), v)),
          )
        : <String, dynamic>{};

    switch (call.method) {
      case 'refresh':
        if (widget.onRefresh != null) {
          await widget.onRefresh!();
        }
        return true;
      case 'action':
        final name = (args['name'] ?? '').toString();
        widget.onAction(name, args);
        return true;
      default:
        return null;
    }
  }

  Future<void> _pushPayload(Map<String, dynamic> data) async {
    final channel = _channel;
    if (channel == null) return;
    try {
      await channel.invokeMethod('updateData', data);
    } catch (_) {}
  }

  @override
  void didUpdateWidget(covariant IosNativeHomeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_channel != null) {
      unawaited(_pushPayload(widget.payload));
    }
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return UiKitView(
      viewType: 'com.vtu.native_ios/home_view',
      creationParams: widget.payload,
      creationParamsCodec: const StandardMessageCodec(),
      onPlatformViewCreated: _onPlatformViewCreated,
      gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
    );
  }
}
