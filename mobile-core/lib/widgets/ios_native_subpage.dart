import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Reusable `UiKitView` host for native SwiftUI Profile sub-pages on iOS.
/// Each native view registers its own `viewType` and listens on `<viewType>_<id>`.
class IosNativeSubpage extends StatefulWidget {
  const IosNativeSubpage({
    super.key,
    required this.viewType,
    required this.payload,
    required this.onAction,
    this.onRefresh,
  });

  final String viewType;
  final Map<String, dynamic> payload;
  final void Function(String action, Map<String, dynamic> args) onAction;
  final Future<void> Function()? onRefresh;

  @override
  State<IosNativeSubpage> createState() => _IosNativeSubpageState();
}

class _IosNativeSubpageState extends State<IosNativeSubpage> {
  MethodChannel? _channel;

  void _onPlatformViewCreated(int viewId) {
    final channel = MethodChannel('${widget.viewType}_$viewId');
    _channel = channel;
    channel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'refresh':
          if (widget.onRefresh != null) {
            await widget.onRefresh!();
          }
          return true;
        case 'action':
          final args = (call.arguments is Map)
              ? Map<String, dynamic>.from(
                  (call.arguments as Map).map((k, v) => MapEntry(k.toString(), v)),
                )
              : <String, dynamic>{};
          widget.onAction((args['name'] ?? '').toString(), args);
          return true;
        default:
          return null;
      }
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
  void didUpdateWidget(covariant IosNativeSubpage oldWidget) {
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
    return SafeArea(
      top: true,
      bottom: false,
      child: UiKitView(
        viewType: widget.viewType,
        creationParams: widget.payload,
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: _onPlatformViewCreated,
        gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
      ),
    );
  }
}
