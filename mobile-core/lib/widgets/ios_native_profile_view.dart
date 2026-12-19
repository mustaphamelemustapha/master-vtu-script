import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Embeds the native Apple Settings–style SwiftUI Profile page
/// (`NativeProfileView`) inside Flutter's `ProfileScreen` tab via `UiKitView`.
class IosNativeProfileView extends StatefulWidget {
  const IosNativeProfileView({
    super.key,
    required this.payload,
    required this.onAction,
  });

  final Map<String, dynamic> payload;
  final void Function(String action, Map<String, dynamic> args) onAction;

  @override
  State<IosNativeProfileView> createState() => _IosNativeProfileViewState();
}

class _IosNativeProfileViewState extends State<IosNativeProfileView> {
  MethodChannel? _channel;

  void _onPlatformViewCreated(int viewId) {
    final channel = MethodChannel('com.vtu.native_ios/profile_view_$viewId');
    _channel = channel;
    channel.setMethodCallHandler((call) async {
      if (call.method == 'action') {
        final args = (call.arguments is Map)
            ? Map<String, dynamic>.from(
                (call.arguments as Map).map((k, v) => MapEntry(k.toString(), v)),
              )
            : <String, dynamic>{};
        widget.onAction((args['name'] ?? '').toString(), args);
        return true;
      }
      return null;
    });
    unawaited(_pushPayload(widget.payload));
  }

  Future<void> _pushPayload(Map<String, dynamic> data) async {
    final channel = _channel;
    if (channel == null) return;
    try {
      await channel.invokeMethod('updateData', data);
    } catch (_) {}
  }

  @override
  void didUpdateWidget(covariant IosNativeProfileView oldWidget) {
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
      viewType: 'com.vtu.native_ios/profile_view',
      creationParams: widget.payload,
      creationParamsCodec: const StandardMessageCodec(),
      onPlatformViewCreated: _onPlatformViewCreated,
      gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
    );
  }
}
