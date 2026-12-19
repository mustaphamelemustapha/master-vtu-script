import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Embeds the native SwiftUI Wallet Transfer page (`NativeTransferView`) inside
/// Flutter's `TransferScreen` via `UiKitView`.
class IosNativeTransferView extends StatefulWidget {
  const IosNativeTransferView({
    super.key,
    required this.payload,
    required this.onAction,
  });

  final Map<String, dynamic> payload;
  final void Function(String action, Map<String, dynamic> args) onAction;

  @override
  State<IosNativeTransferView> createState() => _IosNativeTransferViewState();
}

class _IosNativeTransferViewState extends State<IosNativeTransferView> {
  MethodChannel? _channel;

  void _onPlatformViewCreated(int viewId) {
    final channel = MethodChannel('com.vtu.native_ios/transfer_view_$viewId');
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
  void didUpdateWidget(covariant IosNativeTransferView oldWidget) {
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
      viewType: 'com.vtu.native_ios/transfer_view',
      creationParams: widget.payload,
      creationParamsCodec: const StandardMessageCodec(),
      onPlatformViewCreated: _onPlatformViewCreated,
      gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
    );
  }
}
