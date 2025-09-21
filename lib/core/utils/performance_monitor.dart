import 'package:flutter/foundation.dart';
import 'logger.dart';

/// Utility class for monitoring app performance
class PerformanceMonitor {
  static final Map<String, DateTime> _startTimes = {};
  static final Map<String, List<Duration>> _measurements = {};

  /// Start timing a performance measurement
  static void startTimer(String operationName) {
    if (kDebugMode) {
      _startTimes[operationName] = DateTime.now();
      Logger.info('⏱️ Started timing: $operationName');
    }
  }

  /// End timing and log the duration
  static Duration endTimer(String operationName) {
    if (kDebugMode) {
      final startTime = _startTimes[operationName];
      if (startTime != null) {
        final duration = DateTime.now().difference(startTime);
        _startTimes.remove(operationName);
        
        // Store measurement for statistics
        _measurements.putIfAbsent(operationName, () => []).add(duration);
        
        Logger.info('⏱️ Completed: $operationName in ${duration.inMilliseconds}ms');
        return duration;
      } else {
        Logger.warning('No start time found for operation: $operationName');
        return Duration.zero;
      }
    }
    return Duration.zero;
  }

  /// Measure async operation execution time
  static Future<T> measureAsync<T>(
    String operationName,
    Future<T> Function() operation,
  ) async {
    startTimer(operationName);
    try {
      final result = await operation();
      endTimer(operationName);
      return result;
    } catch (e) {
      endTimer(operationName);
      rethrow;
    }
  }

  /// Measure sync operation execution time
  static T measureSync<T>(
    String operationName,
    T Function() operation,
  ) {
    startTimer(operationName);
    try {
      final result = operation();
      endTimer(operationName);
      return result;
    } catch (e) {
      endTimer(operationName);
      rethrow;
    }
  }

  /// Get performance statistics for an operation
  static Map<String, dynamic> getStats(String operationName) {
    final measurements = _measurements[operationName];
    if (measurements == null || measurements.isEmpty) {
      return {
        'operation': operationName,
        'count': 0,
        'averageMs': 0,
        'minMs': 0,
        'maxMs': 0,
      };
    }

    final durations = measurements.map((d) => d.inMilliseconds).toList();
    durations.sort();

    return {
      'operation': operationName,
      'count': measurements.length,
      'averageMs': (durations.reduce((a, b) => a + b) / durations.length).round(),
      'minMs': durations.first,
      'maxMs': durations.last,
      'medianMs': durations[durations.length ~/ 2],
    };
  }

  /// Get all performance statistics
  static Map<String, Map<String, dynamic>> getAllStats() {
    final stats = <String, Map<String, dynamic>>{};
    for (final operation in _measurements.keys) {
      stats[operation] = getStats(operation);
    }
    return stats;
  }

  /// Log performance summary
  static void logPerformanceSummary() {
    if (kDebugMode) {
      Logger.info('📊 Performance Summary:');
      final allStats = getAllStats();
      for (final entry in allStats.entries) {
        final stats = entry.value;
        Logger.info(
          '  ${stats['operation']}: '
          '${stats['count']} calls, '
          'avg: ${stats['averageMs']}ms, '
          'min: ${stats['minMs']}ms, '
          'max: ${stats['maxMs']}ms',
        );
      }
    }
  }

  /// Clear all measurements
  static void clearMeasurements() {
    _measurements.clear();
    _startTimes.clear();
    Logger.info('🧹 Cleared all performance measurements');
  }

  /// Check if an operation is taking too long
  static bool isSlowOperation(String operationName, {Duration threshold = const Duration(seconds: 2)}) {
    final measurements = _measurements[operationName];
    if (measurements == null || measurements.isEmpty) return false;
    
    final lastMeasurement = measurements.last;
    return lastMeasurement > threshold;
  }

  /// Get slow operations
  static List<String> getSlowOperations({Duration threshold = const Duration(seconds: 2)}) {
    return _measurements.keys
        .where((operation) => isSlowOperation(operation, threshold: threshold))
        .toList();
  }
}

/// Performance measurement mixin for widgets
mixin PerformanceMixin {
  /// Measure widget build time
  void measureBuild(String widgetName, VoidCallback buildFunction) {
    PerformanceMonitor.measureSync('build_$widgetName', buildFunction);
  }

  /// Measure async operation in widget
  Future<T> measureAsync<T>(String operationName, Future<T> Function() operation) {
    return PerformanceMonitor.measureAsync('${runtimeType}_$operationName', operation);
  }
}

/// Performance measurement extensions
extension PerformanceExtensions<T> on Future<T> Function() {
  /// Measure the execution time of a future
  Future<T> measure(String operationName) {
    return PerformanceMonitor.measureAsync(operationName, this);
  }
}

extension PerformanceExtensionsSync<T> on T Function() {
  /// Measure the execution time of a sync function
  T measure(String operationName) {
    return PerformanceMonitor.measureSync(operationName, this);
  }
}
