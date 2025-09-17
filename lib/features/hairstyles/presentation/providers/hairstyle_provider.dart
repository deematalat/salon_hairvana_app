import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/hairstyle.dart';
import '../../domain/usecases/get_hairstyles.dart';
import '../../domain/usecases/create_hairstyle.dart';
import '../../domain/usecases/update_hairstyle.dart';
import '../../domain/usecases/delete_hairstyle.dart';
import '../../data/repositories/hairstyle_repository_impl.dart';
import '../../../salon_owner/presentation/providers/salon_owner_provider.dart';
import '../../../../core/utils/logger.dart';

// Repository provider
final hairstyleRepositoryProvider = Provider<HairstyleRepositoryImpl>((ref) {
  return HairstyleRepositoryImpl();
});

// Use case providers
final getHairStylesProvider = Provider<GetHairStyles>((ref) {
  final repository = ref.watch(hairstyleRepositoryProvider);
  return GetHairStyles(repository);
});

final createHairstyleProvider = Provider<CreateHairstyle>((ref) {
  final repository = ref.watch(hairstyleRepositoryProvider);
  return CreateHairstyle(repository);
});

final updateHairstyleProvider = Provider<UpdateHairstyle>((ref) {
  final repository = ref.watch(hairstyleRepositoryProvider);
  return UpdateHairstyle(repository);
});

final deleteHairstyleProvider = Provider<DeleteHairstyle>((ref) {
  final repository = ref.watch(hairstyleRepositoryProvider);
  return DeleteHairstyle(repository);
});

// Hairstyle state
class HairstyleState {
  final bool isLoading;
  final bool isCreating;
  final bool isUpdating;
  final bool isDeleting;
  final List<Hairstyle> hairstyles;
  final String? error;
  final String? currentSalonId;

  HairstyleState({
    this.isLoading = false,
    this.isCreating = false,
    this.isUpdating = false,
    this.isDeleting = false,
    this.hairstyles = const [],
    this.error,
    this.currentSalonId,
  });

  HairstyleState copyWith({
    bool? isLoading,
    bool? isCreating,
    bool? isUpdating,
    bool? isDeleting,
    List<Hairstyle>? hairstyles,
    String? error,
    String? currentSalonId,
  }) {
    return HairstyleState(
      isLoading: isLoading ?? this.isLoading,
      isCreating: isCreating ?? this.isCreating,
      isUpdating: isUpdating ?? this.isUpdating,
      isDeleting: isDeleting ?? this.isDeleting,
      hairstyles: hairstyles ?? this.hairstyles,
      error: error,
      currentSalonId: currentSalonId ?? this.currentSalonId,
    );
  }
}

// Hairstyle notifier
class HairstyleNotifier extends StateNotifier<HairstyleState> {
  final GetHairStyles _getHairStyles;
  final CreateHairstyle _createHairstyle;
  final UpdateHairstyle _updateHairstyle;
  final DeleteHairstyle _deleteHairstyle;

  HairstyleNotifier(this._getHairStyles, this._createHairstyle, this._updateHairstyle, this._deleteHairstyle) : super(HairstyleState());

  Future<void> loadHairStyles() async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      final hairstyles = await _getHairStyles();
      
      state = state.copyWith(
        isLoading: false,
        hairstyles: hairstyles ?? [], // Ensure we always have a list
      );
    } catch (e) {
      Logger.error('Error loading hairstyles: $e');
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
        hairstyles: [], // Ensure we always have a list even on error
      );
    }
  }

  Future<void> loadHairStylesForSalon(String salonId) async {
    // Always load when salon changes, even if it's the same salon ID
    // This ensures fresh data is loaded
    try {
      state = state.copyWith(isLoading: true, error: null, currentSalonId: salonId);
      
      final hairstyles = await _getHairStyles();
      
      state = state.copyWith(
        isLoading: false,
        hairstyles: hairstyles ?? [], // Ensure we always have a list
      );
    } catch (e) {
      Logger.error('Error loading hairstyles for salon $salonId: $e');
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
        hairstyles: [], // Ensure we always have a list even on error
      );
    }
  }

  Future<bool> createHairstyle(Map<String, dynamic> hairstyleData) async {
    try {
      state = state.copyWith(isCreating: true, error: null);
      
      final newHairstyle = await _createHairstyle(hairstyleData);
      
      // Refresh the entire list to ensure we have the latest data
      await _getHairStyles().then((hairstyles) {
        state = state.copyWith(
          isCreating: false,
          hairstyles: hairstyles,
        );
      });
      
      return true;
    } catch (e) {
      state = state.copyWith(
        isCreating: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<bool> updateHairstyle(String id, Map<String, dynamic> hairstyleData) async {
    try {
      state = state.copyWith(isUpdating: true, error: null);
      
      final updatedHairstyle = await _updateHairstyle(id, hairstyleData);
      
      // Refresh the entire list to ensure we have the latest data
      await _getHairStyles().then((hairstyles) {
        state = state.copyWith(
          isUpdating: false,
          hairstyles: hairstyles,
        );
      });
      
      return true;
    } catch (e) {
      state = state.copyWith(
        isUpdating: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<bool> deleteHairstyle(String id) async {
    try {
      state = state.copyWith(isDeleting: true, error: null);
      
      await _deleteHairstyle(id);
      
      // Remove the hairstyle from the list
      final updatedHairstyles = state.hairstyles.where((hairstyle) => hairstyle.id != id).toList();
      
      state = state.copyWith(
        isDeleting: false,
        hairstyles: updatedHairstyles,
      );
      
      return true;
    } catch (e) {
      state = state.copyWith(
        isDeleting: false,
        error: e.toString(),
      );
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void clearData() {
    state = state.copyWith(
      hairstyles: [],
      currentSalonId: null,
      error: null,
    );
  }
}

// Hairstyle provider that automatically refreshes when salon changes
final hairstyleProvider = StateNotifierProvider<HairstyleNotifier, HairstyleState>((ref) {
  final getHairStyles = ref.watch(getHairStylesProvider);
  final createHairstyle = ref.watch(createHairstyleProvider);
  final updateHairstyle = ref.watch(updateHairstyleProvider);
  final deleteHairstyle = ref.watch(deleteHairstyleProvider);
  
  final notifier = HairstyleNotifier(getHairStyles, createHairstyle, updateHairstyle, deleteHairstyle);
  
  // Listen to salon changes and automatically refresh data
  ref.listen<SalonOwnerState>(salonOwnerProvider, (previous, next) {
    final selectedSalon = next.selectedSalon;
    if (selectedSalon != null && selectedSalon.id != notifier.state.currentSalonId) {
      // Salon has changed, clear old data and refresh hairstyles
      notifier.clearData(); // Clear old data first
      notifier.loadHairStylesForSalon(selectedSalon.id);
    }
  });
  
  return notifier;
});

// Filtered hairstyles provider that shows only hairstyles for the selected salon
final filteredHairstylesProvider = Provider<List<Hairstyle>>((ref) {
  try {
    final hairstyleState = ref.watch(hairstyleProvider);
    final selectedSalon = ref.watch(selectedSalonProvider);
    
    // Ensure we have valid data
    if (selectedSalon == null) {
      Logger.info('No salon selected, returning empty hairstyles list');
      return [];
    }
    
    if (hairstyleState.hairstyles.isEmpty) {
      Logger.info('No hairstyles available, returning empty list');
      return [];
    }
    
    // Filter hairstyles to only show those belonging to the selected salon
    final filteredHairstyles = hairstyleState.hairstyles.where((hairstyle) {
      try {
        return hairstyle.salonId == selectedSalon.id;
      } catch (e) {
        Logger.error('Error filtering hairstyle: $e');
        return false; // Skip problematic hairstyles
      }
    }).toList();
    
    Logger.info('Filtered ${filteredHairstyles.length} hairstyles for salon ${selectedSalon.id}');
    return filteredHairstyles;
  } catch (e) {
    Logger.error('Error in filteredHairstylesProvider: $e');
    return []; // Return empty list on error to prevent crashes
  }
});

// Convenience providers
final hairstylesListProvider = Provider<List<Hairstyle>>((ref) {
  return ref.watch(hairstyleProvider).hairstyles;
});

final hairstyleLoadingProvider = Provider<bool>((ref) {
  return ref.watch(hairstyleProvider).isLoading;
});

final hairstyleErrorProvider = Provider<String?>((ref) {
  return ref.watch(hairstyleProvider).error;
}); 