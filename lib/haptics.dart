import 'package:flutter/services.dart';

/// Haptic feedback wrapper with a global on/off gate (persisted via
/// SettingsStore). Failures are tolerated — haptics must never break or stall
/// a round. When [enabled] is false every call is a no-op.
class Haptics {
  static bool enabled = true;

  static void selectionClick() {
    if (!enabled) return;
    HapticFeedback.selectionClick();
  }

  static void lightImpact() {
    if (!enabled) return;
    HapticFeedback.lightImpact();
  }

  static void heavyImpact() {
    if (!enabled) return;
    HapticFeedback.heavyImpact();
  }

  static void mediumImpact() {
    if (!enabled) return;
    HapticFeedback.mediumImpact();
  }
}