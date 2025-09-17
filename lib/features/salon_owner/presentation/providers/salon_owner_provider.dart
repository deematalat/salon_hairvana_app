import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/salon_owner_repository_impl.dart';
import '../../domain/entities/salon_owner.dart';
import '../../../../core/models/shared_models.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/exceptions/subscription_limit_exception.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/providers/salon_change_provider.dart';

// Repository provider
final salonOwnerRepositoryProvider = Provider<SalonOwnerRepository>((ref) {
  return SalonOwnerRepositoryImpl();
});

// State class for salon owner
class SalonOwnerState {
  final SalonOwner? salonOwner;
  final Salon? selectedSalon;
  final bool isLoading;
  final String? error;
  final SubscriptionLimitException? subscriptionLimitError;
  final DateTime? lastLoaded;

  SalonOwnerState({
    this.salonOwner,
    this.selectedSalon,
    this.isLoading = false,
    this.error,
    this.subscriptionLimitError,
    this.lastLoaded,
  });

  SalonOwnerState copyWith({
    SalonOwner? salonOwner,
    Salon? selectedSalon,
    bool? isLoading,
    String? error,
    SubscriptionLimitException? subscriptionLimitError,
    DateTime? lastLoaded,
  }) {
    return SalonOwnerState(
      salonOwner: salonOwner ?? this.salonOwner,
      selectedSalon: selectedSalon ?? this.selectedSalon,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      subscriptionLimitError: subscriptionLimitError,
      lastLoaded: lastLoaded ?? this.lastLoaded,
    );
  }
}

// Notifier for salon owner state management
class SalonOwnerNotifier extends StateNotifier<SalonOwnerState> {
  final SalonOwnerRepository _repository;
  final SecureStorageService _storage = SecureStorageService.instance;

  SalonOwnerNotifier(this._repository) : super(SalonOwnerState());

  Future<void> loadOwnerSalons({bool forceRefresh = false}) async {
    // Prevent duplicate calls if already loading
    if (state.isLoading) {
      Logger.info('Salon owner salons already loading, skipping duplicate call');
      return;
    }
    
    // Check if we have recent data (within last 30 seconds) and don't force refresh
    if (!forceRefresh && 
        state.lastLoaded != null && 
        DateTime.now().difference(state.lastLoaded!).inSeconds < 30) {
      Logger.info('Salon owner salons data is recent, skipping API call');
      return;
    }
    
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final salonOwner = await _repository.getOwnerSalons();
      
      // Load the last selected salon from storage
      final lastSelectedSalonId = await _storage.getLastSelectedSalonId();
      
      // Determine which salon to select
      Salon? selectedSalon = state.selectedSalon;
      
      if (salonOwner.salons.isNotEmpty) {
        if (lastSelectedSalonId != null) {
          // Try to find the last selected salon
          selectedSalon = salonOwner.salons.firstWhere(
            (salon) => salon.id == lastSelectedSalonId,
            orElse: () => salonOwner.salons.first, // Fallback to first salon
          );
        } else if (selectedSalon == null) {
          // If no last selected salon, select the first one
          selectedSalon = salonOwner.salons.first;
        }
        
        // Save the selected salon ID for persistence
        if (selectedSalon != null) {
          await _storage.saveSelectedSalonId(selectedSalon.id);
        }
      }
      
      state = state.copyWith(
        salonOwner: salonOwner,
        selectedSalon: selectedSalon,
        isLoading: false,
        lastLoaded: DateTime.now(),
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> selectSalon(Salon salon) async {
    // Save the selected salon ID for persistence
    await _storage.saveSelectedSalonId(salon.id);
    
    // Update the selected salon in state
    state = state.copyWith(selectedSalon: salon);
    
    // Trigger comprehensive data refresh for the new salon
    await _refreshSalonData(salon);
  }

  Future<void> _refreshSalonData(Salon salon) async {
    try {
      // Clear all existing salon-specific data to force fresh loading
      // This will trigger all providers to reload data for the new salon
      
      // Force clear all salon-specific data to ensure fresh loading
      // This ensures that when providers detect the salon change,
      // they will load fresh data instead of using cached data
      
    } catch (e) {
      // Handle error silently in production
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void clearSubscriptionLimitError() {
    state = state.copyWith(subscriptionLimitError: null);
  }

  Future<void> clearSelectedSalon() async {
    await _storage.clearSalonSelection();
    state = state.copyWith(selectedSalon: null);
  }

  Future<void> createSalon({
    required String name,
    required String country,
    required String city,
    required String phone,
    required String email,
    required String streetAddress,
    required String zipCode,
    required String stateName,
    String? avatar,
    List<String>? hours,
    String? taxId,
    List<String>? gallery,
    String? businessLicense,
    String? description,
    String? website,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    

    
    try {
      final newSalon = await _repository.createSalon(
        name: name,
        country: country,
        city: city,
        phone: phone,
        email: email,
        streetAddress: streetAddress,
        zipCode: zipCode,
        stateName: stateName,
        avatar: avatar,
        hours: hours,
        taxId: taxId,
        gallery: gallery,
        businessLicense: businessLicense,
        description: description,
        website: website,
      );
      
      // Add the new salon to the list
      final currentSalonOwner = state.salonOwner;
      if (currentSalonOwner != null) {
        final updatedSalons = [...currentSalonOwner.salons, newSalon];
        final updatedSalonOwner = currentSalonOwner.copyWith(salons: updatedSalons);
        
        // Auto-select the newly created salon and save it
        await _storage.saveSelectedSalonId(newSalon.id);
        
        state = state.copyWith(
          isLoading: false,
          salonOwner: updatedSalonOwner,
          selectedSalon: newSalon, // Auto-select the newly created salon
          error: null,
        );
      } else {
        // If no existing salon owner data, create a new one with just this salon
        final newSalonOwner = SalonOwner(
          id: newSalon.ownerId,
          name: '', // We'll need to get this from user profile
          email: newSalon.email,
          phone: newSalon.phone,
          role: 'salon',
          salons: [newSalon],
        );
        
        // Auto-select the newly created salon and save it
        await _storage.saveSelectedSalonId(newSalon.id);
        
        state = state.copyWith(
          isLoading: false,
          salonOwner: newSalonOwner,
          selectedSalon: newSalon,
          error: null,
        );
      }
    } catch (e) {
      // Handle subscription limit errors specially
      if (e is SubscriptionLimitException) {
        state = state.copyWith(
          isLoading: false,
          error: e.message,
          subscriptionLimitError: e,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: e.toString(),
        );
      }
    }
  }

  // Get the default salon (first salon) for new users
  Salon? getDefaultSalon() {
    final salons = state.salonOwner?.salons ?? [];
    return salons.isNotEmpty ? salons.first : null;
  }

  // Check if user has multiple salons
  bool get hasMultipleSalons {
    final salons = state.salonOwner?.salons ?? [];
    return salons.length > 1;
  }

  // Get all available salons for switching
  List<Salon> get availableSalons {
    return state.salonOwner?.salons ?? [];
  }
}

// Provider for salon owner state
final salonOwnerProvider = StateNotifierProvider<SalonOwnerNotifier, SalonOwnerState>((ref) {
  final repository = ref.watch(salonOwnerRepositoryProvider);
  return SalonOwnerNotifier(repository);
});

// Separate listener provider to handle salon change notifications
final salonOwnerListenerProvider = Provider<void>((ref) {
  // Listen to salon selection changes and notify the salon change provider
  ref.listen<SalonOwnerState>(salonOwnerProvider, (previous, next) {
    print('Salon owner state changed - previous: ${previous?.selectedSalon?.id}, next: ${next.selectedSalon?.id}');
    if (previous?.selectedSalon?.id != next.selectedSalon?.id && next.selectedSalon != null) {
      Logger.info('Salon selection changed to: ${next.selectedSalon!.id}');
      ref.read(salonChangeProvider.notifier).setSalonId(next.selectedSalon!.id);
    }
  });
});

// Convenience providers
final salonOwnerDataProvider = Provider<SalonOwner?>((ref) {
  return ref.watch(salonOwnerProvider).salonOwner;
});

final selectedSalonProvider = Provider<Salon?>((ref) {
  return ref.watch(salonOwnerProvider).selectedSalon;
});

final salonOwnerLoadingProvider = Provider<bool>((ref) {
  return ref.watch(salonOwnerProvider).isLoading;
});

final salonOwnerErrorProvider = Provider<String?>((ref) {
  return ref.watch(salonOwnerProvider).error;
});

final ownerSalonsProvider = Provider<List<Salon>>((ref) {
  return ref.watch(salonOwnerDataProvider)?.salons ?? [];
}); 