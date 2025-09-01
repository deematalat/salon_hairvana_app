import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class CustomRefreshIndicator extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final Widget child;
  final Color? color;
  final double strokeWidth;

  const CustomRefreshIndicator({
    Key? key,
    required this.onRefresh,
    required this.child,
    this.color,
    this.strokeWidth = 2.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final refreshColor = color ?? theme.colorScheme.primary;

    return RefreshIndicator(
      onRefresh: onRefresh,
      color: refreshColor,
      backgroundColor: theme.scaffoldBackgroundColor,
      strokeWidth: strokeWidth,
      child: child,
    );
  }
}

class PullToRefreshWidget extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final Widget child;
  final String? message;
  final Color? color;

  const PullToRefreshWidget({
    Key? key,
    required this.onRefresh,
    required this.child,
    this.message,
    this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final refreshColor = color ?? theme.colorScheme.primary;

    return RefreshIndicator(
      onRefresh: onRefresh,
      color: refreshColor,
      backgroundColor: theme.scaffoldBackgroundColor,
      strokeWidth: 3.0,
      child: Stack(
        children: [
          child,
          if (message != null)
            Positioned(
              top: 100,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SpinKitWave(
                        color: refreshColor,
                        size: 16,
                        itemCount: 3,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        message!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.textTheme.bodySmall?.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
} 