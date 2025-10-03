import 'package:flutter/material.dart';
import '../core/animations/app_animations.dart';
import '../services/haptic/haptic_service.dart';

/// A smart FAB that automatically adapts based on scroll position
class SmartAnimatedFAB extends StatefulWidget {
  final ScrollController? scrollController;
  final VoidCallback? onPressed;
  final Widget icon;
  final String label;
  final String? heroTag;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? elevation;
  final bool enableHapticFeedback;
  final Duration animationDuration;
  final double expandThreshold;
  final double collapseThreshold;
  final bool isExpanded;

  const SmartAnimatedFAB({
    super.key,
    this.scrollController,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.heroTag,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation,
    this.enableHapticFeedback = true,
    this.animationDuration = AppAnimations.normal,
    this.expandThreshold = 100.0,
    this.collapseThreshold = 200.0,
    this.isExpanded = true,
  });

  @override
  State<SmartAnimatedFAB> createState() => _SmartAnimatedFABState();
}

class _SmartAnimatedFABState extends State<SmartAnimatedFAB>
    with TickerProviderStateMixin {
  late AnimationController _expandController;
  late Animation<double> _expandAnimation;

  bool _isExpanded = true;
  double _lastScrollOffset = 0.0;

  @override
  void initState() {
    super.initState();

    _expandController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    _expandAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _expandController, curve: AppCurves.emphasized),
    );

    // Initialize to the widget's expanded state
    _isExpanded = widget.isExpanded;
    _expandController.value = widget.isExpanded ? 1.0 : 0.0;

    // Listen to scroll changes
    widget.scrollController?.addListener(_handleScroll);
  }

  @override
  void didUpdateWidget(SmartAnimatedFAB oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController?.removeListener(_handleScroll);
      widget.scrollController?.addListener(_handleScroll);
    }

    // Update expansion state if changed externally
    if (oldWidget.isExpanded != widget.isExpanded) {
      _updateExpansion(widget.isExpanded);
    }
  }

  @override
  void dispose() {
    widget.scrollController?.removeListener(_handleScroll);
    _expandController.dispose();
    super.dispose();
  }

  void _handleScroll() {
    if (widget.scrollController == null) return;

    final scrollOffset = widget.scrollController!.offset;
    final scrollDelta = scrollOffset - _lastScrollOffset;

    // Use velocity-based detection for smoother transitions
    // Only update if scroll delta is significant to avoid jitter
    if (scrollDelta.abs() < 5) {
      _lastScrollOffset = scrollOffset;
      return;
    }

    // Determine if we should expand or collapse based on scroll position and direction
    bool shouldExpand;

    if (scrollOffset <= widget.expandThreshold) {
      // Near top, always expand
      shouldExpand = true;
    } else if (scrollOffset < widget.collapseThreshold) {
      // In the middle zone, use direction
      shouldExpand = scrollDelta < 0; // Expand when scrolling up
    } else {
      // Far down, check direction with hysteresis
      if (scrollDelta < -10) {
        shouldExpand = true; // Scrolling up significantly
      } else if (scrollDelta > 10) {
        shouldExpand = false; // Scrolling down significantly
      } else {
        shouldExpand = _isExpanded; // Maintain state for small movements
      }
    }

    if (shouldExpand != _isExpanded) {
      _updateExpansion(shouldExpand);
    }

    _lastScrollOffset = scrollOffset;
  }

  void _updateExpansion(bool shouldExpand) {
    setState(() {
      _isExpanded = shouldExpand;
    });

    if (_isExpanded) {
      _expandController.forward();
    } else {
      _expandController.reverse();
    }
  }

  void _handleTap() {
    if (widget.enableHapticFeedback) {
      HapticService.medium();
    }
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _expandAnimation,
      builder: (context, child) {
        // Smoothly transition between extended and compact states
        // This approach prevents the "jump" by animating the width
        final showLabel = _expandAnimation.value > 0.3;

        return FloatingActionButton.extended(
          heroTag: widget.heroTag ?? AppAnimations.fabHeroTag,
          onPressed: _handleTap,
          backgroundColor: widget.backgroundColor,
          foregroundColor: widget.foregroundColor,
          elevation: widget.elevation,
          icon: widget.icon,
          label: AnimatedSize(
            duration: widget.animationDuration,
            curve: AppCurves.emphasized,
            alignment: Alignment.centerLeft,
            child: showLabel
                ? Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: FadeTransition(
                      opacity: _expandAnimation,
                      child: Text(widget.label),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}

/// A custom scroll-aware FAB wrapper that provides scroll controller automatically
class ScrollAwareFAB extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final Widget icon;
  final String label;
  final String? heroTag;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? elevation;
  final bool enableHapticFeedback;

  const ScrollAwareFAB({
    super.key,
    required this.child,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.heroTag,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation,
    this.enableHapticFeedback = true,
  });

  @override
  State<ScrollAwareFAB> createState() => _ScrollAwareFABState();
}

class _ScrollAwareFABState extends State<ScrollAwareFAB> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NotificationListener<ScrollNotification>(
        child: SingleChildScrollView(
          controller: _scrollController,
          child: widget.child,
        ),
      ),
      floatingActionButton: SmartAnimatedFAB(
        scrollController: _scrollController,
        onPressed: widget.onPressed,
        icon: widget.icon,
        label: widget.label,
        heroTag: widget.heroTag,
        backgroundColor: widget.backgroundColor,
        foregroundColor: widget.foregroundColor,
        elevation: widget.elevation,
        enableHapticFeedback: widget.enableHapticFeedback,
      ),
    );
  }
}

/// A simplified smart FAB that can be used directly with existing scroll controllers
class AdaptiveFAB extends StatefulWidget {
  final ScrollController? scrollController;
  final VoidCallback? onPressed;
  final Widget icon;
  final String label;
  final String? heroTag;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool forceExpanded;
  final bool forceCollapsed;

  const AdaptiveFAB({
    super.key,
    this.scrollController,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.heroTag,
    this.backgroundColor,
    this.foregroundColor,
    this.forceExpanded = false,
    this.forceCollapsed = false,
  });

  @override
  State<AdaptiveFAB> createState() => _AdaptiveFABState();
}

class _AdaptiveFABState extends State<AdaptiveFAB>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isExpanded = true;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: AppAnimations.normal,
      vsync: this,
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: AppCurves.emphasized,
    );

    _controller.value = 1.0; // Start expanded
    widget.scrollController?.addListener(_handleScroll);
  }

  @override
  void dispose() {
    widget.scrollController?.removeListener(_handleScroll);
    _controller.dispose();
    super.dispose();
  }

  void _handleScroll() {
    if (widget.forceExpanded || widget.forceCollapsed) return;
    if (widget.scrollController == null) return;

    final offset = widget.scrollController!.offset;
    final shouldExpand = offset < 100;

    if (shouldExpand != _isExpanded) {
      setState(() {
        _isExpanded = shouldExpand;
      });

      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isExpanded =
        widget.forceExpanded || (!widget.forceCollapsed && _isExpanded);

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        // Smoothly transition between extended and compact states
        // This approach prevents the "jump" by animating the width
        final showLabel = isExpanded && _animation.value > 0.3;

        return FloatingActionButton.extended(
          heroTag: widget.heroTag ?? AppAnimations.fabHeroTag,
          onPressed: widget.onPressed,
          backgroundColor: widget.backgroundColor,
          foregroundColor: widget.foregroundColor,
          icon: widget.icon,
          label: AnimatedSize(
            duration: AppAnimations.normal,
            curve: AppCurves.emphasized,
            alignment: Alignment.centerLeft,
            child: showLabel
                ? Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: FadeTransition(
                      opacity: _animation,
                      child: Text(widget.label),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
