import 'package:flutter/material.dart';
import '../core/animations/animations.dart';
import '../services/haptic/haptic_service.dart';

/// An enhanced button with smooth animations and haptic feedback
class AnimatedButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final double? elevation;
  final Size? minimumSize;
  final bool enableHapticFeedback;
  final Duration animationDuration;

  const AnimatedButton({
    super.key,
    required this.child,
    this.onPressed,
    this.onLongPress,
    this.backgroundColor,
    this.foregroundColor,
    this.padding,
    this.borderRadius,
    this.elevation,
    this.minimumSize,
    this.enableHapticFeedback = true,
    this.animationDuration =
        AppAnimations.normal, // Changed from fast to normal for smoother feel
  });

  @override
  State<AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<AnimatedButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    // Use a smoother curve with slight overshoot for more natural feel
    _scaleAnimation =
        Tween<double>(
          begin: 1.0,
          end: 0.96, // Less aggressive scaling for smoother feel
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: AppCurves.emphasized, // More natural curve
            reverseCurve:
                Curves.easeOutBack, // Smooth return with slight overshoot
          ),
        );

    // Smoother elevation transition
    _elevationAnimation =
        Tween<double>(
          begin: widget.elevation ?? 2.0,
          end:
              (widget.elevation ?? 2.0) * 1.2, // Less dramatic elevation change
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: AppCurves.softEntry,
            reverseCurve: AppCurves.softExit,
          ),
        );

    // Add subtle opacity animation for visual feedback
    _opacityAnimation = Tween<double>(
      begin: 1.0,
      end: 0.9,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    // Add a small delay before reversing for more natural feel
    Future.delayed(const Duration(milliseconds: 50), () {
      if (mounted) {
        _controller.reverse();
      }
    });
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  void _onTap() {
    if (widget.enableHapticFeedback) {
      HapticService.light();
    }
    widget.onPressed?.call();
  }

  void _onLongPress() {
    if (widget.enableHapticFeedback) {
      HapticService.longPress();
    }
    widget.onLongPress?.call();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return AnimatedOpacity(
          opacity: _opacityAnimation.value,
          duration: const Duration(milliseconds: 100),
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: Material(
              elevation: _elevationAnimation.value,
              borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
              color:
                  widget.backgroundColor ??
                  Theme.of(context).colorScheme.primary,
              child: InkWell(
                onTap: widget.onPressed != null ? _onTap : null,
                onLongPress: widget.onLongPress != null ? _onLongPress : null,
                onTapDown: _onTapDown,
                onTapUp: _onTapUp,
                onTapCancel: _onTapCancel,
                borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
                splashColor: Colors.white.withOpacity(0.1), // Subtle splash
                highlightColor: Colors.white.withOpacity(
                  0.05,
                ), // Subtle highlight
                child: Container(
                  padding:
                      widget.padding ??
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  constraints: BoxConstraints(
                    minWidth: widget.minimumSize?.width ?? 0,
                    minHeight: widget.minimumSize?.height ?? 0,
                  ),
                  child: DefaultTextStyle(
                    style: TextStyle(
                      color:
                          widget.foregroundColor ??
                          Theme.of(context).colorScheme.onPrimary,
                    ),
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// An animated floating action button with enhanced interactions
class AnimatedFAB extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? elevation;
  final String? heroTag;
  final bool enableHapticFeedback;

  const AnimatedFAB({
    super.key,
    required this.child,
    this.onPressed,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation,
    this.heroTag,
    this.enableHapticFeedback = true,
  });

  @override
  State<AnimatedFAB> createState() => _AnimatedFABState();
}

class _AnimatedFABState extends State<AnimatedFAB>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _rotationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();

    _scaleController = AnimationController(
      duration:
          AppAnimations.normal, // Changed from fast for smoother transitions
      vsync: this,
    );

    _rotationController = AnimationController(
      duration: AppAnimations.normal,
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      // Less aggressive scaling
      CurvedAnimation(
        parent: _scaleController,
        curve: AppCurves.emphasized, // More natural curve
        reverseCurve: Curves.easeOutBack, // Smooth return with slight overshoot
      ),
    );

    _rotationAnimation = Tween<double>(begin: 0.0, end: 0.05).animate(
      // Reduced rotation for subtlety
      CurvedAnimation(parent: _rotationController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  void _onTap() {
    if (widget.enableHapticFeedback) {
      HapticService.medium();
    }

    _rotationController.forward().then((_) {
      _rotationController.reverse();
    });

    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_scaleController, _rotationController]),
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Transform.rotate(
            angle: _rotationAnimation.value,
            child: FloatingActionButton(
              heroTag: widget.heroTag ?? AppAnimations.fabHeroTag,
              onPressed: widget.onPressed != null ? _onTap : null,
              backgroundColor: widget.backgroundColor,
              foregroundColor: widget.foregroundColor,
              elevation: widget.elevation,
              child: GestureDetector(
                onTapDown: (_) => _scaleController.forward(),
                onTapUp: (_) {
                  // Add a small delay for more natural feel
                  Future.delayed(const Duration(milliseconds: 50), () {
                    if (mounted) {
                      _scaleController.reverse();
                    }
                  });
                },
                onTapCancel: () => _scaleController.reverse(),
                child: widget.child,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// An animated icon button with smooth transitions
class AnimatedIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? color;
  final double? size;
  final bool enableHapticFeedback;
  final Duration animationDuration;

  const AnimatedIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.color,
    this.size,
    this.enableHapticFeedback = true,
    this.animationDuration =
        AppAnimations.normal, // Changed from fast for smoother feel
  });

  @override
  State<AnimatedIconButton> createState() => _AnimatedIconButtonState();
}

class _AnimatedIconButtonState extends State<AnimatedIconButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    _scaleAnimation =
        Tween<double>(
          begin: 1.0,
          end: 0.9, // Less aggressive scaling
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: AppCurves.emphasized, // More natural curve
            reverseCurve: Curves.easeOutBack, // Smooth return
          ),
        );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTap() {
    if (widget.enableHapticFeedback) {
      HapticService.light();
    }

    // Smoother animation sequence
    _controller.forward().then((_) {
      Future.delayed(const Duration(milliseconds: 50), () {
        if (mounted) {
          _controller.reverse();
        }
      });
    });

    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: IconButton(
            onPressed: widget.onPressed != null ? _onTap : null,
            icon: Icon(widget.icon, color: widget.color, size: widget.size),
          ),
        );
      },
    );
  }
}
