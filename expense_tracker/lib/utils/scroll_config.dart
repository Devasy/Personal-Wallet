import 'package:flutter/material.dart';

/// Scroll behavior constants and utilities for consistent scroll performance
/// across the app. Based on Material Design 3 and Flutter best practices.
class ScrollConfig {
  ScrollConfig._();

  // Scroll thresholds for FAB behavior
  static const double fabExpandThreshold = 100.0;
  static const double fabCollapseThreshold = 200.0;
  static const double fabScrollDeltaMin =
      5.0; // Minimum scroll delta to process
  static const double fabScrollDeltaSignificant =
      10.0; // Significant scroll delta

  // List performance settings
  static const double listCacheExtent = 100.0; // Pre-render distance
  static const int maxVisibleItems = 20; // Estimated max visible items

  // Scroll physics configurations
  static const ScrollPhysics defaultPhysics = BouncingScrollPhysics(
    parent: AlwaysScrollableScrollPhysics(),
  );

  static const ScrollPhysics neverScrollablePhysics =
      NeverScrollableScrollPhysics();

  static const ScrollPhysics clampingPhysics = ClampingScrollPhysics(
    parent: AlwaysScrollableScrollPhysics(),
  );

  // Animation durations
  static const Duration fabTransition = Duration(milliseconds: 300);
  static const Duration scrollToTopDuration = Duration(milliseconds: 500);

  // Scroll behavior utilities

  /// Check if scroll position is near top
  static bool isNearTop(ScrollController controller, {double threshold = 100}) {
    return controller.hasClients && controller.offset < threshold;
  }

  /// Check if scroll position is at bottom
  static bool isAtBottom(ScrollController controller) {
    if (!controller.hasClients) return false;
    final maxScroll = controller.position.maxScrollExtent;
    final currentScroll = controller.offset;
    return currentScroll >= maxScroll - 100;
  }

  /// Scroll to top with animation
  static Future<void> scrollToTop(
    ScrollController controller, {
    Duration? duration,
    Curve curve = Curves.easeOutCubic,
  }) async {
    if (!controller.hasClients) return;
    await controller.animateTo(
      0,
      duration: duration ?? scrollToTopDuration,
      curve: curve,
    );
  }

  /// Scroll to bottom with animation
  static Future<void> scrollToBottom(
    ScrollController controller, {
    Duration? duration,
    Curve curve = Curves.easeOutCubic,
  }) async {
    if (!controller.hasClients) return;
    final maxScroll = controller.position.maxScrollExtent;
    await controller.animateTo(
      maxScroll,
      duration: duration ?? scrollToTopDuration,
      curve: curve,
    );
  }

  /// Calculate scroll percentage (0.0 to 1.0)
  static double scrollPercentage(ScrollController controller) {
    if (!controller.hasClients) return 0.0;
    final maxScroll = controller.position.maxScrollExtent;
    if (maxScroll == 0) return 0.0;
    return (controller.offset / maxScroll).clamp(0.0, 1.0);
  }

  /// Check if user is scrolling up
  static bool isScrollingUp(double currentOffset, double previousOffset) {
    return currentOffset < previousOffset;
  }

  /// Check if user is scrolling down
  static bool isScrollingDown(double currentOffset, double previousOffset) {
    return currentOffset > previousOffset;
  }

  /// Debounce scroll events to reduce computation
  static bool shouldProcessScroll(
    double currentOffset,
    double previousOffset, {
    double threshold = fabScrollDeltaMin,
  }) {
    return (currentOffset - previousOffset).abs() >= threshold;
  }
}

/// A mixin for widgets that need scroll-aware behavior
mixin ScrollAware<T extends StatefulWidget> on State<T> {
  ScrollController? _internalController;
  double _lastScrollOffset = 0.0;

  ScrollController get scrollController =>
      _internalController ?? ScrollController();

  @override
  void initState() {
    super.initState();
    _internalController = ScrollController();
    _internalController?.addListener(_onScroll);
  }

  @override
  void dispose() {
    _internalController?.removeListener(_onScroll);
    _internalController?.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_internalController == null) return;
    final currentOffset = _internalController!.offset;

    if (ScrollConfig.shouldProcessScroll(currentOffset, _lastScrollOffset)) {
      onScrollChanged(currentOffset, _lastScrollOffset);
      _lastScrollOffset = currentOffset;
    }
  }

  /// Override this method to handle scroll changes
  void onScrollChanged(double currentOffset, double previousOffset);
}

/// Helper widget to provide scroll notifications
class ScrollNotifier extends StatefulWidget {
  final Widget child;
  final ScrollController? controller;
  final ValueChanged<ScrollMetrics>? onScrollChanged;
  final VoidCallback? onScrollStart;
  final VoidCallback? onScrollEnd;

  const ScrollNotifier({
    super.key,
    required this.child,
    this.controller,
    this.onScrollChanged,
    this.onScrollStart,
    this.onScrollEnd,
  });

  @override
  State<ScrollNotifier> createState() => _ScrollNotifierState();
}

class _ScrollNotifierState extends State<ScrollNotifier> {
  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollStartNotification) {
          widget.onScrollStart?.call();
        } else if (notification is ScrollUpdateNotification) {
          widget.onScrollChanged?.call(notification.metrics);
        } else if (notification is ScrollEndNotification) {
          widget.onScrollEnd?.call();
        }
        return false;
      },
      child: widget.child,
    );
  }
}

/// Performance-optimized ListView configuration
class OptimizedListView {
  /// Create an optimized ListView.builder
  static Widget builder({
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
    ScrollController? controller,
    ScrollPhysics? physics,
    EdgeInsetsGeometry? padding,
    bool shrinkWrap = false,
    Widget? separator,
  }) {
    return ListView.builder(
      controller: controller,
      physics: physics ?? ScrollConfig.defaultPhysics,
      padding: padding,
      shrinkWrap: shrinkWrap,
      itemCount: itemCount,
      cacheExtent: ScrollConfig.listCacheExtent,
      addAutomaticKeepAlives: true,
      addRepaintBoundaries: true,
      itemBuilder: itemBuilder,
    );
  }

  /// Create an optimized ListView.separated
  static Widget separated({
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
    required IndexedWidgetBuilder separatorBuilder,
    ScrollController? controller,
    ScrollPhysics? physics,
    EdgeInsetsGeometry? padding,
    bool shrinkWrap = false,
  }) {
    return ListView.separated(
      controller: controller,
      physics: physics ?? ScrollConfig.defaultPhysics,
      padding: padding,
      shrinkWrap: shrinkWrap,
      itemCount: itemCount,
      cacheExtent: ScrollConfig.listCacheExtent,
      addAutomaticKeepAlives: true,
      addRepaintBoundaries: true,
      itemBuilder: itemBuilder,
      separatorBuilder: separatorBuilder,
    );
  }
}
