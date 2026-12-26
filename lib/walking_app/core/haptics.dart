import 'package:flutter/services.dart';

/// Light haptics only, as in the reference clip.
class Haptics {
  Haptics._();

  /// Turned off in widget tests / golden runs.
  static bool enabled = true;

  static void tap() {
    if (enabled) HapticFeedback.selectionClick();
  }

  static void light() {
    if (enabled) HapticFeedback.lightImpact();
  }

  static void snap() {
    if (enabled) HapticFeedback.mediumImpact();
  }
}
