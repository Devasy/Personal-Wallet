import 'package:flutter/material.dart';
import '../core/animations/animations.dart';

/// A widget that animates counting from one number to another
class AnimatedCounter extends StatefulWidget {
  final double value;
  final Duration duration;
  final Curve curve;
  final TextStyle? textStyle;
  final String Function(double)? formatter;
  final String prefix;
  final String suffix;

  const AnimatedCounter({
    super.key,
    required this.value,
    this.duration = AppAnimations.slow,
    this.curve = AppCurves.standard,
    this.textStyle,
    this.formatter,
    this.prefix = '',
    this.suffix = '',
  });

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  double _previousValue = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);

    _animation = Tween<double>(
      begin: 0.0,
      end: widget.value,
    ).animate(CurvedAnimation(parent: _controller, curve: widget.curve));

    _controller.forward();
  }

  @override
  void didUpdateWidget(AnimatedCounter oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.value != widget.value) {
      _previousValue = _animation.value;
      _animation = Tween<double>(
        begin: _previousValue,
        end: widget.value,
      ).animate(CurvedAnimation(parent: _controller, curve: widget.curve));

      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatValue(double value) {
    if (widget.formatter != null) {
      return widget.formatter!(value);
    }

    // Default formatting
    if (value == value.toInt()) {
      return value.toInt().toString();
    } else {
      return value.toStringAsFixed(2);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final displayValue = _formatValue(_animation.value);
        return Text(
          '${widget.prefix}$displayValue${widget.suffix}',
          style: widget.textStyle ?? Theme.of(context).textTheme.bodyLarge,
        );
      },
    );
  }
}

/// A widget that displays currency amounts with animation
class AnimatedCurrencyDisplay extends StatelessWidget {
  final double amount;
  final String currencySymbol;
  final TextStyle? textStyle;
  final Duration duration;
  final Curve curve;
  final bool showDecimals;

  const AnimatedCurrencyDisplay({
    super.key,
    required this.amount,
    required this.currencySymbol,
    this.textStyle,
    this.duration = AppAnimations.slow,
    this.curve = AppCurves.standard,
    this.showDecimals = true,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedCounter(
      value: amount,
      duration: duration,
      curve: curve,
      textStyle: textStyle,
      prefix: currencySymbol,
      formatter: (value) {
        if (showDecimals) {
          return value.abs().toStringAsFixed(2);
        } else {
          return value.abs().toStringAsFixed(0);
        }
      },
    );
  }
}

/// A widget that animates percentage values
class AnimatedPercentageDisplay extends StatelessWidget {
  final double percentage;
  final TextStyle? textStyle;
  final Duration duration;
  final Curve curve;
  final int decimalPlaces;

  const AnimatedPercentageDisplay({
    super.key,
    required this.percentage,
    this.textStyle,
    this.duration = AppAnimations.slow,
    this.curve = AppCurves.standard,
    this.decimalPlaces = 1,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedCounter(
      value: percentage,
      duration: duration,
      curve: curve,
      textStyle: textStyle,
      suffix: '%',
      formatter: (value) => value.toStringAsFixed(decimalPlaces),
    );
  }
}
