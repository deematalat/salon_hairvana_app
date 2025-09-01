import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/salon_address.dart';
import '../../domain/repositories/address_repository.dart';
import '../../domain/usecases/get_salon_address.dart';
import '../../domain/usecases/create_salon_address.dart';
import '../../domain/usecases/update_salon_address.dart';

import '../../data/repositories/address_repository_impl.dart';

// Repository provider
final addressRepositoryProvider = Provider<AddressRepository>((ref) {
  return AddressRepositoryImpl();
});

// Use case providers
final getSalonAddressProvider = Provider<GetSalonAddress>((ref) {
  final repository = ref.watch(addressRepositoryProvider);
  return GetSalonAddress(repository);
});

final createSalonAddressProvider = Provider<CreateSalonAddress>((ref) {
  final repository = ref.watch(addressRepositoryProvider);
  return CreateSalonAddress(repository);
});

final updateSalonAddressProvider = Provider<UpdateSalonAddress>((ref) {
  final repository = ref.watch(addressRepositoryProvider);
  return UpdateSalonAddress(repository);
});



// State class
class AddressState {
  final SalonAddress? address;
  final bool isLoading;
  final bool isCreating;
  final bool isUpdating;

  final String? error;
  final String? successMessage;

  AddressState({
    this.address,
    this.isLoading = false,
    this.isCreating = false,
    this.isUpdating = false,
    this.error,
    this.successMessage,
  });

  AddressState copyWith({
    SalonAddress? address,
    bool? isLoading,
    bool? isCreating,
    bool? isUpdating,
    String? error,
    String? successMessage,
  }) {
    return AddressState(
      address: address ?? this.address,
      isLoading: isLoading ?? this.isLoading,
      isCreating: isCreating ?? this.isCreating,
      isUpdating: isUpdating ?? this.isUpdating,
      error: error,
      successMessage: successMessage,
    );
  }
}

// State notifier
class AddressNotifier extends StateNotifier<AddressState> {
  final GetSalonAddress _getSalonAddress;
  final CreateSalonAddress _createSalonAddress;
  final UpdateSalonAddress _updateSalonAddress;

  AddressNotifier(
    this._getSalonAddress,
    this._createSalonAddress,
    this._updateSalonAddress,
  ) : super(AddressState());

  Future<void> loadAddress(String salonId) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final address = await _getSalonAddress(salonId);
      state = state.copyWith(
        address: address,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> createAddress({
    required String salonId,
    required String streetAddress,
    required String city,
    required String stateName,
    required String zipCode,
    required String country,
  }) async {
    state = state.copyWith(isCreating: true, error: null);
    try {
      final address = await _createSalonAddress(
        salonId: salonId,
        streetAddress: streetAddress,
        city: city,
        state: stateName,
        zipCode: zipCode,
        country: country,
      );
      state = state.copyWith(
        address: address,
        isCreating: false,
        successMessage: 'Address created successfully',
      );
    } catch (e) {
      state = state.copyWith(
        isCreating: false,
        error: e.toString(),
      );
    }
  }

  Future<void> updateAddress({
    required String salonId,
    required String streetAddress,
    required String city,
    required String stateName,
    required String zipCode,
    required String country,
  }) async {
    state = state.copyWith(isUpdating: true, error: null);
    try {
      final address = await _updateSalonAddress(
        salonId: salonId,
        streetAddress: streetAddress,
        city: city,
        state: stateName,
        zipCode: zipCode,
        country: country,
      );
      state = state.copyWith(
        address: address,
        isUpdating: false,
        successMessage: 'Address updated successfully',
      );
    } catch (e) {
      state = state.copyWith(
        isUpdating: false,
        error: e.toString(),
      );
    }
  }



  void clearError() {
    state = state.copyWith(error: null);
  }

  void clearSuccessMessage() {
    state = state.copyWith(successMessage: null);
  }
}

// State notifier provider
final addressNotifierProvider = StateNotifierProvider<AddressNotifier, AddressState>((ref) {
  final getSalonAddress = ref.watch(getSalonAddressProvider);
  final createSalonAddress = ref.watch(createSalonAddressProvider);
  final updateSalonAddress = ref.watch(updateSalonAddressProvider);

  return AddressNotifier(
    getSalonAddress,
    createSalonAddress,
    updateSalonAddress,
  );
});

// Convenience providers
final addressProvider = Provider<SalonAddress?>((ref) {
  return ref.watch(addressNotifierProvider).address;
});

final addressLoadingProvider = Provider<bool>((ref) {
  return ref.watch(addressNotifierProvider).isLoading;
});

final addressErrorProvider = Provider<String?>((ref) {
  return ref.watch(addressNotifierProvider).error;
});

final addressSuccessMessageProvider = Provider<String?>((ref) {
  return ref.watch(addressNotifierProvider).successMessage;
}); 