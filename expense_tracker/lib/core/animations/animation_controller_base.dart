import 'package:flutter/material.dart';

/// A base class for widgets that need animation controllers.
/// Simplifies animation controller management and provides common patterns.
abstract class AnimationControllerState<T extends StatefulWidget>
    extends State<T>
    with SingleTickerProviderStateMixin {
  late final AnimationController animationController;
  final Duration duration;

  AnimationControllerState(this.duration);

  @override
  void initState() {
    super.initState();
    animationController = AnimationController(duration: duration, vsync: this);
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }
}

/// A base class for widgets that need multiple animation controllers.
abstract class MultiAnimationControllerState<T extends StatefulWidget>
    extends State<T>
    with TickerProviderStateMixin {
  final Map<String, AnimationController> _controllers = {};

  /// Creates an animation controller with the given key and duration
  AnimationController createController(String key, Duration duration) {
    final controller = AnimationController(duration: duration, vsync: this);
    _controllers[key] = controller;
    return controller;
  }

  /// Gets an animation controller by key
  AnimationController? getController(String key) {
    return _controllers[key];
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }
}
