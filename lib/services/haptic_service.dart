import 'package:flutter/services.dart';

class HapticService {
  static Future<void> light() async {
    await HapticFeedback.lightImpact();
  }

  static Future<void> medium() async {
    await HapticFeedback.mediumImpact();
  }

  static Future<void> heavy() async {
    await HapticFeedback.heavyImpact();
  }

  static Future<void> selection() async {
    await HapticFeedback.selectionClick();
  }

  static Future<void> success() async {
    // Vibrate twice for success
    await light();
    await Future.delayed(const Duration(milliseconds: 100));
    await medium();
  }

  static Future<void> error() async {
    await heavy();
    await Future.delayed(const Duration(milliseconds: 100));
    await heavy();
  }
}
