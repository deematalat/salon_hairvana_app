import '../services/cache_service.dart';
import '../services/secure_storage_service.dart';
import 'logger.dart';

/// Utility class for invalidating cache when data is updated
class CacheInvalidation {
  static final CacheService _cacheService = CacheService();
  static final SecureStorageService _storage = SecureStorageService.instance;

  /// Invalidate appointment-related cache
  static Future<void> invalidateAppointments({String? salonId}) async {
    try {
      final targetSalonId = salonId ?? await _storage.getLastSelectedSalonId();
      
      if (targetSalonId != null) {
        await _cacheService.clearCache(
          CacheKeys.withSalonId('${CacheKeys.appointments}_upcoming', targetSalonId),
        );
        await _cacheService.clearCache(
          CacheKeys.withSalonId('${CacheKeys.appointments}_past', targetSalonId),
        );
        await _cacheService.clearCache(
          CacheKeys.withSalonId('${CacheKeys.appointments}_requests', targetSalonId),
        );
        Logger.info('Invalidated appointment cache for salon: $targetSalonId');
      }
    } catch (e) {
      Logger.error('Error invalidating appointment cache: $e');
    }
  }

  /// Invalidate client-related cache
  static Future<void> invalidateClients({String? salonId}) async {
    try {
      final targetSalonId = salonId ?? await _storage.getLastSelectedSalonId();
      
      if (targetSalonId != null) {
        await _cacheService.clearCache(
          CacheKeys.withSalonId(CacheKeys.clients, targetSalonId),
        );
        Logger.info('Invalidated client cache for salon: $targetSalonId');
      }
    } catch (e) {
      Logger.error('Error invalidating client cache: $e');
    }
  }

  /// Invalidate staff-related cache
  static Future<void> invalidateStaff({String? salonId}) async {
    try {
      final targetSalonId = salonId ?? await _storage.getLastSelectedSalonId();
      
      if (targetSalonId != null) {
        await _cacheService.clearCache(
          CacheKeys.withSalonId(CacheKeys.staff, targetSalonId),
        );
        Logger.info('Invalidated staff cache for salon: $targetSalonId');
      }
    } catch (e) {
      Logger.error('Error invalidating staff cache: $e');
    }
  }

  /// Invalidate service-related cache
  static Future<void> invalidateServices({String? salonId}) async {
    try {
      final targetSalonId = salonId ?? await _storage.getLastSelectedSalonId();
      
      if (targetSalonId != null) {
        await _cacheService.clearCache(
          CacheKeys.withSalonId(CacheKeys.services, targetSalonId),
        );
        Logger.info('Invalidated service cache for salon: $targetSalonId');
      }
    } catch (e) {
      Logger.error('Error invalidating service cache: $e');
    }
  }

  /// Invalidate hairstyle-related cache
  static Future<void> invalidateHairstyles({String? salonId}) async {
    try {
      final targetSalonId = salonId ?? await _storage.getLastSelectedSalonId();
      
      if (targetSalonId != null) {
        await _cacheService.clearCache(
          CacheKeys.withSalonId(CacheKeys.hairstyles, targetSalonId),
        );
        Logger.info('Invalidated hairstyle cache for salon: $targetSalonId');
      }
    } catch (e) {
      Logger.error('Error invalidating hairstyle cache: $e');
    }
  }

  /// Invalidate salon info cache
  static Future<void> invalidateSalonInfo({String? salonId}) async {
    try {
      final targetSalonId = salonId ?? await _storage.getLastSelectedSalonId();
      
      if (targetSalonId != null) {
        await _cacheService.clearCache(
          CacheKeys.withSalonId(CacheKeys.salonInfo, targetSalonId),
        );
        Logger.info('Invalidated salon info cache for salon: $targetSalonId');
      }
    } catch (e) {
      Logger.error('Error invalidating salon info cache: $e');
    }
  }

  /// Invalidate user profile cache
  static Future<void> invalidateUserProfile() async {
    try {
      await _cacheService.clearCache(CacheKeys.userProfile);
      Logger.info('Invalidated user profile cache');
    } catch (e) {
      Logger.error('Error invalidating user profile cache: $e');
    }
  }

  /// Invalidate subscription-related cache
  static Future<void> invalidateSubscriptions() async {
    try {
      await _cacheService.clearCache(CacheKeys.subscriptionPlans);
      await _cacheService.clearCache(CacheKeys.currentSubscription);
      Logger.info('Invalidated subscription cache');
    } catch (e) {
      Logger.error('Error invalidating subscription cache: $e');
    }
  }

  /// Invalidate all cache for a specific salon
  static Future<void> invalidateAllForSalon(String salonId) async {
    try {
      await invalidateAppointments(salonId: salonId);
      await invalidateClients(salonId: salonId);
      await invalidateStaff(salonId: salonId);
      await invalidateServices(salonId: salonId);
      await invalidateHairstyles(salonId: salonId);
      await invalidateSalonInfo(salonId: salonId);
      Logger.info('Invalidated all cache for salon: $salonId');
    } catch (e) {
      Logger.error('Error invalidating all cache for salon: $e');
    }
  }

  /// Invalidate all cache (use sparingly)
  static Future<void> invalidateAll() async {
    try {
      await _cacheService.clearAllCache();
      Logger.info('Invalidated all cache');
    } catch (e) {
      Logger.error('Error invalidating all cache: $e');
    }
  }
}

