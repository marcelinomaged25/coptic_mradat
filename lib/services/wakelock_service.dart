import 'package:flutter/services.dart';

/// Native Android FLAG_KEEP_SCREEN_ON bridge via MainActivity MethodChannel.
/// Silently no-ops on platforms without the channel (e.g. widget tests).
class WakelockService {
  static const _channel = MethodChannel('org.coptic.mardat/wakelock');

  static Future<void> enable() async {
    try {
      await _channel.invokeMethod<void>('setKeepScreenOn', {'enabled': true});
    } catch (_) {}
  }

  static Future<void> disable() async {
    try {
      await _channel.invokeMethod<void>('setKeepScreenOn', {'enabled': false});
    } catch (_) {}
  }
}
