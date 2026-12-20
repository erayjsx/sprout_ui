import 'package:flutter/services.dart' show HapticFeedback;

abstract final class SeedHaptics {
  static bool enabled = true;

  static Future<void> tap() => _play(HapticFeedback.lightImpact);

  static Future<void> selection() => _play(HapticFeedback.selectionClick);

  static Future<void> success() => _play(HapticFeedback.successNotification);

  static Future<void> error() => _play(HapticFeedback.errorNotification);

  static Future<void> _play(Future<void> Function() feedback) {
    if (!enabled) {
      return Future<void>.value();
    }
    return feedback();
  }
}
