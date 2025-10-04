import 'package:flutter/material.dart';
import 'app_animations.dart';

/// Creates staggered animations for list items
class StaggeredAnimationBuilder extends StatelessWidget {
  final int itemCount;
  final Widget Function(
    BuildContext context,
    int index,
    Animation<double> animation,
  )
  itemBuilder;
  final Duration delay;
  final Duration duration;
  final Curve curve;
  final AnimationController controller;

  const StaggeredAnimationBuilder({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.controller,
    this.delay = AppAnimations.staggerDelay,
    this.duration = AppAnimations.normal,
    this.curve = AppCurves.softEntry,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Column(
          children: List.generate(itemCount, (index) {
            final start = (index / itemCount).clamp(0.0, 1.0);
            final end = ((index + 1) / itemCount).clamp(0.0, 1.0);

            final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(
                parent: controller,
                curve: Interval(start, end, curve: curve),
              ),
            );

            return itemBuilder(context, index, animation);
          }),
        );
      },
    );
  }
}

/// Provides staggered list animations
class StaggeredListView extends StatefulWidget {
  final List<Widget> children;
  final Duration animationDuration;
  final Duration staggerDelay;
  final Curve curve;
  final Axis scrollDirection;
  final bool reverse;
  final ScrollController? controller;
  final bool? primary;
  final ScrollPhysics? physics;
  final bool shrinkWrap;
  final EdgeInsetsGeometry? padding;

  const StaggeredListView({
    super.key,
    required this.children,
    this.animationDuration = AppAnimations.normal,
    this.staggerDelay = AppAnimations.staggerDelay,
    this.curve = AppCurves.softEntry,
    this.scrollDirection = Axis.vertical,
    this.reverse = false,
    this.controller,
    this.primary,
    this.physics,
    this.shrinkWrap = false,
    this.padding,
  });

  @override
  State<StaggeredListView> createState() => _StaggeredListViewState();
}

class _StaggeredListViewState extends State<StaggeredListView>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      scrollDirection: widget.scrollDirection,
      reverse: widget.reverse,
      controller: widget.controller,
      primary: widget.primary,
      physics: widget.physics,
      shrinkWrap: widget.shrinkWrap,
      padding: widget.padding,
      itemCount: widget.children.length,
      itemBuilder: (context, index) {
        final start = (index / widget.children.length).clamp(0.0, 1.0);
        final end = ((index + 1) / widget.children.length).clamp(0.0, 1.0);

        final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Interval(start, end, curve: widget.curve),
          ),
        );

        return AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, 30 * (1 - animation.value)),
              child: Opacity(
                opacity: animation.value,
                child: widget.children[index],
              ),
            );
          },
        );
      },
    );
  }
}

/// A widget that provides smooth slide-in animation for its child
class SlideInAnimation extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Curve curve;
  final Offset begin;
  final Offset end;
  final bool autoStart;

  const SlideInAnimation({
    super.key,
    required this.child,
    this.duration = AppAnimations.normal,
    this.curve = AppCurves.softEntry,
    this.begin = const Offset(0, 0.3),
    this.end = Offset.zero,
    this.autoStart = true,
  });

  @override
  State<SlideInAnimation> createState() => _SlideInAnimationState();
}

class _SlideInAnimationState extends State<SlideInAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(duration: widget.duration, vsync: this);

    _slideAnimation = Tween<Offset>(
      begin: widget.begin,
      end: widget.end,
    ).animate(CurvedAnimation(parent: _controller, curve: widget.curve));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: widget.curve));

    if (widget.autoStart) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void startAnimation() {
    _controller.forward();
  }

  void reverseAnimation() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return FractionalTranslation(
          translation: _slideAnimation.value,
          child: Opacity(opacity: _fadeAnimation.value, child: widget.child),
        );
      },
    );
  }
}
