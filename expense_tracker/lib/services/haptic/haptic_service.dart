import 'package:flutter/services.dart';

/// Provides haptic feedback for different types of interactions
class HapticService {
  HapticService._();

  /// Light haptic feedback for subtle interactions like button taps
  static Future<void> light() async {
    await HapticFeedback.lightImpact();
  }

  /// Medium haptic feedback for standard interactions
  static Future<void> medium() async {
    await HapticFeedback.mediumImpact();
  }

  /// Heavy haptic feedback for important interactions
  static Future<void> heavy() async {
    await HapticFeedback.heavyImpact();
  }

  /// Selection haptic feedback for selection changes
  static Future<void> selection() async {
    await HapticFeedback.selectionClick();
  }

  /// Vibrate for error states
  static Future<void> error() async {
    await HapticFeedback.vibrate();
  }

  /// Success feedback (using medium impact)
  static Future<void> success() async {
    await HapticFeedback.mediumImpact();
  }

  /// Navigation feedback (using light impact)
  static Future<void> navigation() async {
    await HapticFeedback.lightImpact();
  }

  /// Long press feedback
  static Future<void> longPress() async {
    await HapticFeedback.heavyImpact();
  }

  /// Delete action feedback
  static Future<void> delete() async {
    await HapticFeedback.heavyImpact();
  }

  /// Transaction creation feedback
  static Future<void> transactionCreated() async {
    await HapticFeedback.mediumImpact();
  }

  /// Account selection feedback
  static Future<void> accountSelected() async {
    await HapticFeedback.selectionClick();
  }
}
