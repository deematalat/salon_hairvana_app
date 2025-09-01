import 'dart:io';
import 'dart:async';
import '../utils/logger.dart';
import '../utils/enhanced_error_handler.dart';
import '../exceptions/auth_exceptions.dart';

class NetworkService {
  static final NetworkService _instance = NetworkService._internal();
  factory NetworkService() => _instance;
  NetworkService._internal();

  Timer? _connectionTimer;
  bool _isConnected = true;
  final List<Function(bool)> _connectionListeners = [];

  /// Check internet connection with timeout
  Future<bool> checkInternetConnection({Duration timeout = const Duration(seconds: 10)}) async {
    try {
      Logger.info('Checking internet connection...');
      
      final result = await InternetAddress.lookup('google.com')
          .timeout(timeout);
      
      final isConnected = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
      
      Logger.info('Internet connection status: $isConnected');
      
      _updateConnectionStatus(isConnected);
      
      return isConnected;
    } on SocketException catch (e) {
      Logger.warning('No internet connection: ${e.message}');
      _updateConnectionStatus(false);
      return false;
    } on TimeoutException catch (e) {
      Logger.warning('Internet connection check timed out: ${e.message}');
      _updateConnectionStatus(false);
      return false;
    } catch (e) {
      Logger.error('Network check failed', e, null);
      _updateConnectionStatus(false);
      return false;
    }
  }

  /// Check API server connection with timeout
  Future<bool> checkApiConnection({Duration timeout = const Duration(seconds: 15)}) async {
    try {
      Logger.info('Checking API server connection...');
      
      final result = await InternetAddress.lookup('hairvana.uplancerps.com')
          .timeout(timeout);
      
      final isConnected = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
      
      Logger.info('API server connection status: $isConnected');
      
      return isConnected;
    } on SocketException catch (e) {
      Logger.warning('API server not reachable: ${e.message}');
      return false;
    } on TimeoutException catch (e) {
      Logger.warning('API connection check timed out: ${e.message}');
      return false;
    } catch (e) {
      Logger.error('API connection check failed', e, null);
      return false;
    }
  }

  /// Check if device has network connectivity
  Future<bool> hasNetworkConnectivity() async {
    try {
      final result = await InternetAddress.lookup('8.8.8.8');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (e) {
      Logger.warning('No network connectivity detected');
      return false;
    }
  }

  /// Get network type (WiFi, Mobile, etc.)
  Future<String> getNetworkType() async {
    try {
      // This is a simplified implementation
      // In a real app, you might use platform-specific code to get actual network type
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty ? 'Connected' : 'Disconnected';
    } catch (e) {
      return 'Disconnected';
    }
  }

  /// Start periodic connection monitoring
  void startConnectionMonitoring({Duration interval = const Duration(seconds: 30)}) {
    Logger.info('Starting connection monitoring with interval: $interval');
    
    _connectionTimer?.cancel();
    _connectionTimer = Timer.periodic(interval, (timer) async {
      await checkInternetConnection();
    });
  }

  /// Stop periodic connection monitoring
  void stopConnectionMonitoring() {
    Logger.info('Stopping connection monitoring');
    _connectionTimer?.cancel();
    _connectionTimer = null;
  }

  /// Add connection status listener
  void addConnectionListener(Function(bool) listener) {
    _connectionListeners.add(listener);
    // Immediately notify with current status
    listener(_isConnected);
  }

  /// Remove connection status listener
  void removeConnectionListener(Function(bool) listener) {
    _connectionListeners.remove(listener);
  }

  /// Update connection status and notify listeners
  void _updateConnectionStatus(bool isConnected) {
    if (_isConnected != isConnected) {
      _isConnected = isConnected;
      Logger.info('Connection status changed: ${isConnected ? "Connected" : "Disconnected"}');
      
      // Notify all listeners
      for (final listener in _connectionListeners) {
        try {
          listener(isConnected);
        } catch (e) {
          Logger.error('Error in connection listener', e, null);
        }
      }
    }
  }

  /// Get current connection status
  bool get isConnected => _isConnected;

  /// Check if we can reach the internet and API server
  Future<NetworkStatus> getNetworkStatus() async {
    try {
      final hasInternet = await checkInternetConnection();
      final hasApi = await checkApiConnection();
      
      if (hasInternet && hasApi) {
        return NetworkStatus.fullyConnected;
      } else if (hasInternet && !hasApi) {
        return NetworkStatus.internetOnly;
      } else if (!hasInternet && hasApi) {
        return NetworkStatus.apiOnly;
      } else {
        return NetworkStatus.disconnected;
      }
    } catch (e) {
      Logger.error('Error getting network status', e, null);
      return NetworkStatus.disconnected;
    }
  }

  /// Get user-friendly network status message
  String getNetworkStatusMessage(NetworkStatus status) {
    switch (status) {
      case NetworkStatus.fullyConnected:
        return 'Connected to internet and API server';
      case NetworkStatus.internetOnly:
        return 'Connected to internet, but API server is unreachable';
      case NetworkStatus.apiOnly:
        return 'API server is reachable, but internet connection is limited';
      case NetworkStatus.disconnected:
        return 'No internet connection available';
    }
  }

  /// Get network error exception based on status
  AuthException getNetworkException(NetworkStatus status) {
    switch (status) {
      case NetworkStatus.fullyConnected:
        return NetworkException('Unexpected network error');
      case NetworkStatus.internetOnly:
        return ServerException('API server is currently unavailable');
      case NetworkStatus.apiOnly:
        return NetworkException('Limited internet connectivity');
      case NetworkStatus.disconnected:
        return NetworkException('No internet connection available');
    }
  }

  /// Dispose resources
  void dispose() {
    stopConnectionMonitoring();
    _connectionListeners.clear();
  }
}

enum NetworkStatus {
  fullyConnected,
  internetOnly,
  apiOnly,
  disconnected,
} 