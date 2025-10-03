import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'error_state_widget.dart';
import 'loading_indicator.dart';
import 'empty_state_widget.dart';

/// A generic widget that handles AsyncValue states from Riverpod providers.
/// 
/// This widget automatically handles loading, error, and data states,
/// providing a consistent UX throughout the app. It can also handle
/// empty data states with a custom empty widget.
/// 
/// Example:
/// ```dart
/// final transactions = ref.watch(transactionNotifierProvider);
/// 
/// AsyncValueWidget(
///   value: transactions,
///   data: (transactions) => ListView.builder(...),
///   isEmpty: (transactions) => transactions.isEmpty,
///   empty: EmptyStateWidget(
///     icon: Icons.receipt_long,
///     title: 'No transactions yet',
///   ),
/// )
/// ```
class AsyncValueWidget<T> extends StatelessWidget {
  /// The AsyncValue to handle
  final AsyncValue<T> value;
  
  /// Builder for the data state
  final Widget Function(T data) data;
  
  /// Optional custom error widget builder
  final Widget Function(Object error, StackTrace stackTrace)? error;
  
  /// Optional custom loading widget
  final Widget? loading;
  
  /// Optional predicate to check if data is empty
  final bool Function(T data)? isEmpty;
  
  /// Optional widget to show when data is empty
  final Widget? empty;

  const AsyncValueWidget({
    super.key,
    required this.value,
    required this.data,
    this.error,
    this.loading,
    this.isEmpty,
    this.empty,
  });

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: (d) {
        // Check if data is empty and empty widget is provided
        if (isEmpty != null && isEmpty!(d) && empty != null) {
          return empty!;
        }
        return data(d);
      },
      error: (e, st) {
        if (error != null) {
          return error!(e, st);
        }
        return ErrorStateWidget(error: e);
      },
      loading: () => loading ?? const LoadingIndicator(),
    );
  }
}
