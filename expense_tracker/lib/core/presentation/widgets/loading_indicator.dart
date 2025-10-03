import 'package:flutter/material.dart';

/// A reusable loading indicator widget that can be used throughout the app.
/// 
/// This widget displays a circular progress indicator with an optional message.
/// Use this instead of creating CircularProgressIndicator instances everywhere.
/// 
/// Example:
/// ```dart
/// LoadingIndicator()
/// LoadingIndicator(message: 'Loading transactions...')
/// LoadingIndicator(size: 60)
/// ```
class LoadingIndicator extends StatelessWidget {
  final String? message;
  final double? size;

  const LoadingIndicator({
    super.key,
    this.message,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size ?? 40,
            height: size ?? 40,
            child: const CircularProgressIndicator(),
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
