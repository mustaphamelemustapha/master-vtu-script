import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Embeds the native SwiftUI Buy Airtime page (`NativeAirtimeView`) inside
/// Flutter's `AirtimeScreen` via `UiKitView`. Flutter stays in charge of
/// contact picking, validation, biometric/PIN auth, API submission, and
/// presenting the native SwiftUI receipt sheet.
class IosNativeAirtimeView extends StatefulWidget {
  const IosNativeAirtimeView({
    super.key,
    required this.payload,
    required this.onAction,
  });

  final Map<String, dynamic> payload;
  final void Function(String action, Map<String, dynamic> args) onAction;

  @override
  State<IosNativeAirtimeView> createState() => _IosNativeAirtimeViewState();
}

class _IosNativeAirtimeViewState extends State<IosNativeAirtimeView> {
  MethodChannel? _channel;

  void _onPlatformViewCreated(int viewId) {
    final channel = MethodChannel('com.vtu.native_ios/airtime_view_$viewId');
    _channel = channel;
    channel.setMethodCallHandler((call) async {
      if (call.method == 'action') {
        final args = (call.arguments is Map)
            ? Map<String, dynamic>.from(
                (call.arguments as Map).map((k, v) => MapEntry(k.toString(), v)),
              )
            : <String, dynamic>{};
        final name = (args['name'] ?? '').toString();
        widget.onAction(name, args);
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
  void didUpdateWidget(covariant IosNativeAirtimeView oldWidget) {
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
      viewType: 'com.vtu.native_ios/airtime_view',
      creationParams: widget.payload,
      creationParamsCodec: const StandardMessageCodec(),
      onPlatformViewCreated: _onPlatformViewCreated,
      gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
    );
  }
}
