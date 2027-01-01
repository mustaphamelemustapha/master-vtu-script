import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

/// Reusable `AndroidView` host for native Jetpack Compose screens on Android.
/// Mirrors `IosNativeSubpage` (`viewType` + `<viewType>_<id>` MethodChannel).
class AndroidNativeSubpage extends StatefulWidget {
  const AndroidNativeSubpage({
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
  State<AndroidNativeSubpage> createState() => _AndroidNativeSubpageState();
}

class _AndroidNativeSubpageState extends State<AndroidNativeSubpage> {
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
          widget.onAction((args['action'] ?? args['name'] ?? '').toString(), args);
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
  void didUpdateWidget(covariant AndroidNativeSubpage oldWidget) {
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
    return PlatformViewLink(
      viewType: widget.viewType,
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
          viewType: widget.viewType,
          layoutDirection: TextDirection.ltr,
          creationParams: widget.payload,
          creationParamsCodec: const StandardMessageCodec(),
          onFocus: () => params.onFocusChanged(true),
        )
          ..addOnPlatformViewCreatedListener(params.onPlatformViewCreated)
          ..addOnPlatformViewCreatedListener(_onPlatformViewCreated)
          ..create();
      },
    );
  }
}
