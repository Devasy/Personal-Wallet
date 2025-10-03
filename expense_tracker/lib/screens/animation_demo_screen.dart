import 'package:flutter/material.dart';
import '../widgets/animated_button.dart';
import '../widgets/animated_counter.dart';
import '../widgets/animated_progress_bar.dart';
import '../core/animations/animations.dart';
import '../core/animations/staggered_animations.dart';

class AnimationDemoScreen extends StatefulWidget {
  const AnimationDemoScreen({super.key});

  @override
  State<AnimationDemoScreen> createState() => _AnimationDemoScreenState();
}

class _AnimationDemoScreenState extends State<AnimationDemoScreen>
    with TickerProviderStateMixin {
  late AnimationController _staggerController;
  double _progressValue = 0.3;
  double _counterValue = 1250.75;
  double _percentage = 65.5;

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      duration: AppAnimations.slow,
      vsync: this,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _staggerController.forward();
    });
  }

  @override
  void dispose() {
    _staggerController.dispose();
    super.dispose();
  }

  void _updateValues() {
    setState(() {
      _progressValue = (_progressValue + 0.2) % 1.0;
      _counterValue += 100;
      _percentage = (_percentage + 10) % 100;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animation Demo'),
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Staggered animations demo
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Staggered Animations',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    StaggeredAnimationBuilder(
                      controller: _staggerController,
                      itemCount: 4,
                      itemBuilder: (context, index, animation) {
                        return Transform.translate(
                          offset: Offset(0, 30 * (1 - animation.value)),
                          child: Opacity(
                            opacity: animation.value,
                            child: Card(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              child: ListTile(
                                leading: CircleAvatar(
                                  child: Text('${index + 1}'),
                                ),
                                title: Text('Animated Item ${index + 1}'),
                                subtitle: Text('This item appears with delay'),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Animated counters demo
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Animated Counters',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            const Text('Currency'),
                            AnimatedCurrencyDisplay(
                              amount: _counterValue,
                              currencySymbol: '\$',
                              textStyle: Theme.of(
                                context,
                              ).textTheme.headlineMedium,
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            const Text('Percentage'),
                            AnimatedPercentageDisplay(
                              percentage: _percentage,
                              textStyle: Theme.of(
                                context,
                              ).textTheme.headlineMedium,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Progress bars demo
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Animated Progress',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    AnimatedProgressBar(
                      value: _progressValue,
                      height: 12,
                      label: 'Budget Progress',
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        AnimatedCircularProgress(
                          value: _progressValue,
                          size: 80,
                          child: Text(
                            '${(_progressValue * 100).toInt()}%',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        AnimatedCircularProgress(
                          value: _percentage / 100,
                          size: 80,
                          strokeWidth: 6,
                          child: Text(
                            '${_percentage.toInt()}%',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Animated buttons demo
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Animated Buttons',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        AnimatedButton(
                          onPressed: _updateValues,
                          child: const Text('Update Values'),
                        ),
                        AnimatedButton(
                          onPressed: () {
                            _staggerController.reset();
                            _staggerController.forward();
                          },
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.secondary,
                          child: const Text('Replay Stagger'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        AnimatedIconButton(
                          icon: Icons.favorite,
                          onPressed: () {},
                          color: Colors.red,
                        ),
                        AnimatedIconButton(
                          icon: Icons.share,
                          onPressed: () {},
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        AnimatedIconButton(
                          icon: Icons.bookmark,
                          onPressed: () {},
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Slide-in animation demo
            SlideInAnimation(
              begin: const Offset(1.0, 0),
              child: Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Icon(
                        Icons.animation,
                        size: 48,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Slide-in Animation',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Theme.of(
                            context,
                          ).colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'This card slides in from the right',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(
                            context,
                          ).colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: AnimatedFAB(
        heroTag: 'demo-fab',
        onPressed: _updateValues,
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
