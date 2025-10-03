import 'package:flutter/material.dart';

/// App-wide animation constants and configurations
class AppAnimations {
  AppAnimations._();

  // Duration constants
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 450);
  static const Duration pageTransition = Duration(milliseconds: 350);
  static const Duration listStagger = Duration(milliseconds: 50);
  static const Duration pulse = Duration(milliseconds: 2000);

  // Curve constants
  static const Curve emphasizedEasing = Curves.easeInOutCubicEmphasized;
  static const Curve standardEasing = Curves.easeInOut;
  static const Curve exitEasing = Curves.easeIn;
  static const Curve enterEasing = Curves.easeOut;
  static const Curve elasticOut = Curves.elasticOut;
  static const Curve bounceOut = Curves.bounceOut;

  // Stagger animation constants
  static const int maxStaggerItems = 10;
  static const Duration staggerDelay = Duration(milliseconds: 50);

  // Hero animation tags
  static String transactionHeroTag(String transactionId) =>
      'transaction-$transactionId';
  static String accountHeroTag(String accountId) => 'account-$accountId';
  static String fabHeroTag = 'main-fab';

  // Animation intervals
  static const Interval fadeInInterval = Interval(0.0, 0.6);
  static const Interval slideInInterval = Interval(0.3, 1.0);
  static const Interval scaleInInterval = Interval(0.0, 0.8);
}

/// Provides common animation curves and timings
class AppCurves {
  AppCurves._();

  static const Curve softEntry = Curves.easeOutQuart;
  static const Curve softExit = Curves.easeInQuart;
  static const Curve sharpEntry = Curves.easeOutCubic;
  static const Curve sharpExit = Curves.easeInCubic;

  // Material 3 inspired curves
  static const Curve emphasized = Curves.easeInOutCubicEmphasized;
  static const Curve standard = Curves.easeInOut;
  static const Curve decelerate = Curves.fastOutSlowIn;
  static const Curve accelerate = Curves.slowMiddle;
}
