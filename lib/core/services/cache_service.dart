import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/logger.dart';

/// Service for caching API responses and other data
class CacheService {
  static final CacheService _instance = CacheService._internal();
  factory CacheService() => _instance;
  CacheService._internal();

  static const String _cachePrefix = 'api_cache_';
  static const String _timestampPrefix = 'cache_timestamp_';
  static const Duration _defaultCacheDuration = Duration(minutes: 5);
  
  final Map<String, dynamic> _memoryCache = {};
  final Map<String, DateTime> _memoryCacheTimestamps = {};

  /// Cache data in memory with optional disk persistence
  Future<void> cacheData(
    String key,
    dynamic data, {
    Duration? duration,
    bool persistToDisk = false,
  }) async {
    final cacheKey = '${_cachePrefix}$key';
    final timestampKey = '${_timestampPrefix}$key';
    final expiryTime = DateTime.now().add(duration ?? _defaultCacheDuration);
    
    // Cache in memory
    _memoryCache[cacheKey] = data;
    _memoryCacheTimestamps[timestampKey] = expiryTime;
    
    Logger.info('Cached data for key: $key (expires: $expiryTime)');
    
    // Persist to disk if requested
    if (persistToDisk) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(cacheKey, json.encode(data));
        await prefs.setString(timestampKey, expiryTime.toIso8601String());
        Logger.info('Persisted cache to disk for key: $key');
      } catch (e) {
        Logger.error('Failed to persist cache to disk: $e');
      }
    }
  }

  /// Get cached data
  Future<T?> getCachedData<T>(String key) async {
    final cacheKey = '${_cachePrefix}$key';
    final timestampKey = '${_timestampPrefix}$key';
    
    // Check memory cache first
    if (_memoryCache.containsKey(cacheKey) && _memoryCacheTimestamps.containsKey(timestampKey)) {
      final expiryTime = _memoryCacheTimestamps[timestampKey]!;
      if (DateTime.now().isBefore(expiryTime)) {
        Logger.info('Cache hit (memory) for key: $key');
        return _memoryCache[cacheKey] as T?;
      } else {
        // Expired, remove from memory
        _memoryCache.remove(cacheKey);
        _memoryCacheTimestamps.remove(timestampKey);
      }
    }
    
    // Check disk cache
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString(cacheKey);
      final timestampString = prefs.getString(timestampKey);
      
      if (cachedData != null && timestampString != null) {
        final expiryTime = DateTime.parse(timestampString);
        if (DateTime.now().isBefore(expiryTime)) {
          final data = json.decode(cachedData);
          // Load back into memory cache
          _memoryCache[cacheKey] = data;
          _memoryCacheTimestamps[timestampKey] = expiryTime;
          Logger.info('Cache hit (disk) for key: $key');
          return data as T?;
        } else {
          // Expired, remove from disk
          await prefs.remove(cacheKey);
          await prefs.remove(timestampKey);
        }
      }
    } catch (e) {
      Logger.error('Error reading from disk cache: $e');
    }
    
    Logger.info('Cache miss for key: $key');
    return null;
  }

  /// Check if data is cached and not expired
  Future<bool> isCached(String key) async {
    final cachedData = await getCachedData(key);
    return cachedData != null;
  }

  /// Clear cache for a specific key
  Future<void> clearCache(String key) async {
    final cacheKey = '${_cachePrefix}$key';
    final timestampKey = '${_timestampPrefix}$key';
    
    // Remove from memory
    _memoryCache.remove(cacheKey);
    _memoryCacheTimestamps.remove(timestampKey);
    
    // Remove from disk
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(cacheKey);
      await prefs.remove(timestampKey);
      Logger.info('Cleared cache for key: $key');
    } catch (e) {
      Logger.error('Error clearing cache from disk: $e');
    }
  }

  /// Clear all cache
  Future<void> clearAllCache() async {
    // Clear memory cache
    _memoryCache.clear();
    _memoryCacheTimestamps.clear();
    
    // Clear disk cache
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      for (final key in keys) {
        if (key.startsWith(_cachePrefix) || key.startsWith(_timestampPrefix)) {
          await prefs.remove(key);
        }
      }
      Logger.info('Cleared all cache');
    } catch (e) {
      Logger.error('Error clearing all cache: $e');
    }
  }

  /// Get cache statistics
  Map<String, dynamic> getCacheStats() {
    return {
      'memoryCacheSize': _memoryCache.length,
      'memoryCacheKeys': _memoryCache.keys.toList(),
      'expiredEntries': _memoryCacheTimestamps.entries
          .where((entry) => DateTime.now().isAfter(entry.value))
          .length,
    };
  }

  /// Clean up expired entries from memory cache
  void cleanupExpiredEntries() {
    final now = DateTime.now();
    final expiredKeys = _memoryCacheTimestamps.entries
        .where((entry) => now.isAfter(entry.value))
        .map((entry) => entry.key.replaceFirst(_timestampPrefix, ''))
        .toList();
    
    for (final key in expiredKeys) {
      _memoryCache.remove('${_cachePrefix}$key');
      _memoryCacheTimestamps.remove('${_timestampPrefix}$key');
    }
    
    if (expiredKeys.isNotEmpty) {
      Logger.info('Cleaned up ${expiredKeys.length} expired cache entries');
    }
  }
}

/// Cache keys for different types of data
class CacheKeys {
  static const String appointments = 'appointments';
  static const String clients = 'clients';
  static const String staff = 'staff';
  static const String services = 'services';
  static const String hairstyles = 'hairstyles';
  static const String salonInfo = 'salon_info';
  static const String userProfile = 'user_profile';
  static const String subscriptionPlans = 'subscription_plans';
  static const String currentSubscription = 'current_subscription';
  
  // Helper method to create salon-specific cache keys
  static String withSalonId(String baseKey, String salonId) {
    return '${baseKey}_$salonId';
  }
}

/// Cache durations for different types of data
class CacheDurations {
  static const Duration appointments = Duration(minutes: 2);
  static const Duration clients = Duration(minutes: 5);
  static const Duration staff = Duration(minutes: 10);
  static const Duration services = Duration(minutes: 15);
  static const Duration hairstyles = Duration(minutes: 15);
  static const Duration salonInfo = Duration(hours: 1);
  static const Duration userProfile = Duration(hours: 1);
  static const Duration subscriptionPlans = Duration(hours: 2);
  static const Duration currentSubscription = Duration(minutes: 10);
}

