import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/secure_storage_service.dart';
import '../utils/logger.dart';

// Provider to track salon changes and notify other providers
class SalonChangeNotifier extends StateNotifier<String?> {
  SalonChangeNotifier() : super(null);

  Future<void> checkForSalonChange() async {
    try {
      final currentSalonId = await SecureStorageService.instance.getLastSelectedSalonId();
      
      if (state != null && state != currentSalonId) {
        Logger.info('Salon changed from $state to $currentSalonId');
        state = currentSalonId;
      } else if (state == null && currentSalonId != null) {
        Logger.info('Initial salon selected: $currentSalonId');
        state = currentSalonId;
      }
    } catch (e) {
      Logger.error('Error checking salon change: $e');
    }
  }

  void setSalonId(String salonId) {
    if (state != salonId) {
      Logger.info('Salon manually set to: $salonId');
      state = salonId;
    }
  }
}

final salonChangeProvider = StateNotifierProvider<SalonChangeNotifier, String?>((ref) {
  return SalonChangeNotifier();
});
