import 'package:flutter/material.dart';
import 'app_animations.dart';

/// Custom page route that provides slide transition
class SlidePageRoute<T> extends PageRouteBuilder<T> {
  final Widget child;
  final Offset begin;
  final Offset end;
  final Curve curve;

  SlidePageRoute({
    required this.child,
    this.begin = const Offset(1.0, 0.0),
    this.end = Offset.zero,
    this.curve = AppCurves.standard,
    super.settings,
  }) : super(
         pageBuilder: (context, animation, secondaryAnimation) => child,
         transitionDuration: AppAnimations.pageTransition,
         reverseTransitionDuration: AppAnimations.pageTransition,
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           final slideAnimation = Tween<Offset>(
             begin: begin,
             end: end,
           ).animate(CurvedAnimation(parent: animation, curve: curve));

           final slideOutAnimation = Tween<Offset>(
             begin: Offset.zero,
             end: const Offset(-0.3, 0.0),
           ).animate(CurvedAnimation(parent: secondaryAnimation, curve: curve));

           return SlideTransition(
             position: slideAnimation,
             child: SlideTransition(position: slideOutAnimation, child: child),
           );
         },
       );
}

/// Custom page route that provides fade transition
class FadePageRoute<T> extends PageRouteBuilder<T> {
  final Widget child;
  final Curve curve;

  FadePageRoute({
    required this.child,
    this.curve = AppCurves.standard,
    super.settings,
  }) : super(
         pageBuilder: (context, animation, secondaryAnimation) => child,
         transitionDuration: AppAnimations.pageTransition,
         reverseTransitionDuration: AppAnimations.pageTransition,
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           return FadeTransition(
             opacity: CurvedAnimation(parent: animation, curve: curve),
             child: child,
           );
         },
       );
}

/// Custom page route that provides scale transition
class ScalePageRoute<T> extends PageRouteBuilder<T> {
  final Widget child;
  final Curve curve;
  final double begin;
  final double end;

  ScalePageRoute({
    required this.child,
    this.curve = AppCurves.standard,
    this.begin = 0.0,
    this.end = 1.0,
    super.settings,
  }) : super(
         pageBuilder: (context, animation, secondaryAnimation) => child,
         transitionDuration: AppAnimations.pageTransition,
         reverseTransitionDuration: AppAnimations.pageTransition,
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           final scaleAnimation = Tween<double>(
             begin: begin,
             end: end,
           ).animate(CurvedAnimation(parent: animation, curve: curve));

           final fadeAnimation = Tween<double>(
             begin: 0.0,
             end: 1.0,
           ).animate(CurvedAnimation(parent: animation, curve: curve));

           return FadeTransition(
             opacity: fadeAnimation,
             child: ScaleTransition(scale: scaleAnimation, child: child),
           );
         },
       );
}

/// Utility class for creating custom page routes
class AppPageRoutes {
  AppPageRoutes._();

  /// Creates a slide transition from right to left
  static Route<T> slideFromRight<T>(Widget child, [RouteSettings? settings]) {
    return SlidePageRoute<T>(
      child: child,
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
      settings: settings,
    );
  }

  /// Creates a slide transition from left to right
  static Route<T> slideFromLeft<T>(Widget child, [RouteSettings? settings]) {
    return SlidePageRoute<T>(
      child: child,
      begin: const Offset(-1.0, 0.0),
      end: Offset.zero,
      settings: settings,
    );
  }

  /// Creates a slide transition from bottom to top
  static Route<T> slideFromBottom<T>(Widget child, [RouteSettings? settings]) {
    return SlidePageRoute<T>(
      child: child,
      begin: const Offset(0.0, 1.0),
      end: Offset.zero,
      settings: settings,
    );
  }

  /// Creates a fade transition
  static Route<T> fade<T>(Widget child, [RouteSettings? settings]) {
    return FadePageRoute<T>(child: child, settings: settings);
  }

  /// Creates a scale transition
  static Route<T> scale<T>(Widget child, [RouteSettings? settings]) {
    return ScalePageRoute<T>(
      child: child,
      begin: 0.8,
      end: 1.0,
      settings: settings,
    );
  }
}
