import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/logger.dart';

/// Service to handle proper initialization sequences without hardcoded delays
class InitializationService {
  static final InitializationService _instance = InitializationService._internal();
  factory InitializationService() => _instance;
  InitializationService._internal();

  final Map<String, bool> _initializationStates = {};
  final Map<String, Completer<void>> _initializationCompleters = {};

  /// Initialize a specific component with proper dependency management
  Future<void> initializeComponent(String componentId, Future<void> Function() initializationFunction) async {
    // If already initialized, return immediately
    if (_initializationStates[componentId] == true) {
      Logger.info('Component $componentId already initialized');
      return;
    }

    // If currently initializing, wait for it to complete
    if (_initializationCompleters.containsKey(componentId)) {
      Logger.info('Component $componentId is already initializing, waiting...');
      await _initializationCompleters[componentId]!.future;
      return;
    }

    // Start initialization
    Logger.info('Initializing component: $componentId');
    final completer = Completer<void>();
    _initializationCompleters[componentId] = completer;

    try {
      await initializationFunction();
      _initializationStates[componentId] = true;
      Logger.info('Component $componentId initialized successfully');
      completer.complete();
    } catch (e) {
      Logger.error('Failed to initialize component $componentId: $e');
      _initializationStates[componentId] = false;
      completer.completeError(e);
      rethrow;
    } finally {
      _initializationCompleters.remove(componentId);
    }
  }

  /// Check if a component is initialized
  bool isInitialized(String componentId) {
    return _initializationStates[componentId] == true;
  }

  /// Reset initialization state for a component
  void resetComponent(String componentId) {
    _initializationStates[componentId] = false;
    Logger.info('Reset initialization state for component: $componentId');
  }

  /// Wait for a component to be initialized
  Future<void> waitForInitialization(String componentId) async {
    if (_initializationStates[componentId] == true) {
      return;
    }

    if (_initializationCompleters.containsKey(componentId)) {
      await _initializationCompleters[componentId]!.future;
    }
  }

  /// Initialize multiple components in sequence
  Future<void> initializeInSequence(List<MapEntry<String, Future<void> Function()>> components) async {
    for (final entry in components) {
      await initializeComponent(entry.key, entry.value);
    }
  }

  /// Initialize multiple components in parallel
  Future<void> initializeInParallel(List<MapEntry<String, Future<void> Function()>> components) async {
    final futures = components.map((entry) => initializeComponent(entry.key, entry.value));
    await Future.wait(futures);
  }
}

/// Provider for the initialization service
final initializationServiceProvider = Provider<InitializationService>((ref) {
  return InitializationService();
});
