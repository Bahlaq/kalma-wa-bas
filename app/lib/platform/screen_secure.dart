import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Blocks screenshots/recordings so secret reveals don't land in the Gallery.
class ScreenSecure {
  static const _channel = MethodChannel('kalma/secure_screen');
  static bool _enabled = false;

  static Future<void> setEnabled(bool enabled) async {
    if (!kIsWeb && defaultTargetPlatform != TargetPlatform.android) {
      // iOS also supports FLAG_SECURE-like behavior via the channel.
    }
    if (_enabled == enabled) return;
    _enabled = enabled;
    try {
      await _channel.invokeMethod('setSecure', enabled);
    } catch (_) {
      // Channel missing on desktop/web — ignore.
    }
  }
}
