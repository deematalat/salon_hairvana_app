import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/service_repository_impl.dart';
import '../../../../core/models/shared_models.dart';
import '../../domain/usecases/create_service.dart';
import '../../domain/usecases/get_services.dart';
import '../../domain/usecases/get_all_available_services.dart';
import '../../domain/usecases/get_specific_service.dart';
import '../../domain/usecases/update_service.dart';
import '../../domain/usecases/delete_service.dart';
import '../../domain/usecases/add_existing_service_to_salon.dart';
import '../../../../core/services/api_service.dart';
import '../../../salon_owner/presentation/providers/salon_owner_provider.dart';

final serviceRepositoryProvider = Provider<ServiceRepositoryImpl>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return ServiceRepositoryImpl(apiService);
});

final getServicesProvider = Provider<GetServices>((ref) {
  final repository = ref.watch(serviceRepositoryProvider);
  return GetServices(repository);
});

final getAllAvailableServicesProvider = Provider<GetAllAvailableServices>((ref) {
  final repository = ref.watch(serviceRepositoryProvider);
  return GetAllAvailableServices(repository);
});

final getSpecificServiceProvider = Provider<GetSpecificService>((ref) {
  final repository = ref.watch(serviceRepositoryProvider);
  return GetSpecificService(repository);
});

final createServiceProvider = Provider<CreateService>((ref) {
  final repository = ref.watch(serviceRepositoryProvider);
  return CreateService(repository);
});

final updateServiceProvider = Provider<UpdateService>((ref) {
  final repository = ref.watch(serviceRepositoryProvider);
  return UpdateService(repository);
});

final deleteServiceProvider = Provider<DeleteService>((ref) {
  final repository = ref.watch(serviceRepositoryProvider);
  return DeleteService(repository);
});

final addExistingServiceToSalonProvider = Provider<AddExistingServiceToSalon>((ref) {
  final repository = ref.watch(serviceRepositoryProvider);
  return AddExistingServiceToSalon(repository);
});

// Filtered services provider that shows only services for the selected salon
final filteredServicesProvider = Provider<List<Service>>((ref) {
  final serviceState = ref.watch(serviceProvider);
  final selectedSalon = ref.watch(selectedSalonProvider);
  
  if (selectedSalon == null || serviceState.services.isEmpty) {
    return [];
  }
  
  // Filter services to only show those belonging to the selected salon
  final filteredServices = serviceState.services.where((service) {
    // Check if the service belongs to the selected salon
    if (service.salonService != null) {
      return service.salonService!.salonId == selectedSalon.id;
    }
    // If service has salons list, check if selected salon is in it
    if (service.salons != null && service.salons!.isNotEmpty) {
      final matchingSalon = service.salons!.firstWhere(
        (salon) => salon.id == selectedSalon.id,
        orElse: () => Salon(
          id: '',
          name: '',
          email: '',
          phone: '',
          status: '',
          joinDate: DateTime.now(),
          revenue: 0,
          bookings: 0,
          rating: 0,
          hours: {},
          ownerId: '',
          gallery: [],
          services: [],
        ),
      );
      
      return matchingSalon.id.isNotEmpty;
    }
    // If no salon info is available, show the service (it might be newly created)
    // This is a fallback for services that don't have salon information yet
    return true;
  }).toList();
  
  return filteredServices;
});

class ServiceNotifier extends StateNotifier<ServiceState> {
  final GetServices _getServices;
  final GetAllAvailableServices _getAllAvailableServices;
  final GetSpecificService _getSpecificService;
  final CreateService _createService;
  final UpdateService _updateService;
  final DeleteService _deleteService;
  final AddExistingServiceToSalon _addExistingServiceToSalon;

  ServiceNotifier(
    this._getServices,
    this._getAllAvailableServices,
    this._getSpecificService,
    this._createService,
    this._updateService,
    this._deleteService,
    this._addExistingServiceToSalon,
  ) : super(ServiceState.initial());

  Future<void> loadServices() async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      final services = await _getServices();
      
      state = state.copyWith(
        isLoading: false,
        services: services,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadServicesForSalon(String salonId) async {
    // Always load when salon changes, even if it's the same salon ID
    // This ensures fresh data is loaded
    try {
      state = state.copyWith(isLoading: true, error: null, currentSalonId: salonId);
      
      final services = await _getServices();
      
      state = state.copyWith(
        isLoading: false,
        services: services,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> createService({
    required String name,
    required String description,
    required String price,
    required int duration,
    String? imagePath,
    bool isPopular = false,
    Map<String, dynamic>? specialOffers,
  }) async {
    try {
      state = state.copyWith(isCreating: true, error: null);
      
      final newService = await _createService(
        name: name,
        description: description,
        price: price,
        duration: duration,
        imagePath: imagePath,
        isPopular: isPopular,
        specialOffers: specialOffers,
      );
      
      // After creating a service, refresh the services list to get the latest data
      // This ensures we have the correct salon information
      final refreshedServices = await _getServices();
      
      state = state.copyWith(
        isCreating: false,
        services: refreshedServices,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isCreating: false,
        error: e.toString(),
      );
    }
  }

  Future<void> updateService({
    required String serviceId,
    required String name,
    required String description,
    required String price,
    required int duration,
    String? imagePath,
    bool isPopular = false,
    Map<String, dynamic>? specialOffers,
  }) async {
    try {
      state = state.copyWith(isUpdating: true, error: null);
      
      final updatedService = await _updateService(
        serviceId: serviceId,
        name: name,
        description: description,
        price: price,
        duration: duration,
        imagePath: imagePath,
        isPopular: isPopular,
        specialOffers: specialOffers,
      );
      
      // After updating a service, refresh the services list to get the latest data
      final refreshedServices = await _getServices();
      
      state = state.copyWith(
        isUpdating: false,
        services: refreshedServices,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isUpdating: false,
        error: e.toString(),
      );
    }
  }

  Future<void> deleteService(String serviceId) async {
    try {
      state = state.copyWith(isDeleting: true, error: null);
      
      await _deleteService(serviceId);
      
      // Remove the service from the list
      final updatedServices = state.services.where((service) => service.id != serviceId).toList();
      
      state = state.copyWith(
        isDeleting: false,
        services: updatedServices,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isDeleting: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadAllAvailableServices() async {
    try {
      state = state.copyWith(isLoadingAvailableServices: true, error: null);
      
      final services = await _getAllAvailableServices();
      
      state = state.copyWith(
        isLoadingAvailableServices: false,
        availableServices: services,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingAvailableServices: false,
        error: e.toString(),
      );
    }
  }

  Future<Service?> getSpecificService(String serviceId) async {
    try {
      state = state.copyWith(isLoadingSpecificService: true, error: null);
      
      final service = await _getSpecificService(serviceId);
      
      state = state.copyWith(
        isLoadingSpecificService: false,
        specificService: service,
        error: null,
      );
      
      return service;
    } catch (e) {
      state = state.copyWith(
        isLoadingSpecificService: false,
        error: e.toString(),
      );
      return null;
    }
  }

  Future<void> addExistingServiceToSalon(String serviceId) async {
    try {
      state = state.copyWith(isAddingExistingService: true, error: null);
      
      final newService = await _addExistingServiceToSalon(serviceId);
      
      // Add the new service to the list
      final updatedServices = [...state.services, newService];
      
      state = state.copyWith(
        isAddingExistingService: false,
        services: updatedServices,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isAddingExistingService: false,
        error: e.toString(),
      );
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void clearData() {
    state = state.copyWith(
      services: [],
      availableServices: [],
      specificService: null,
      currentSalonId: null,
      error: null,
    );
  }
}

class ServiceState {
  final List<Service> services;
  final List<Service> availableServices;
  final Service? specificService;
  final bool isLoading;
  final bool isLoadingAvailableServices;
  final bool isLoadingSpecificService;
  final bool isCreating;
  final bool isUpdating;
  final bool isDeleting;
  final bool isAddingExistingService;
  final String? error;
  final String? currentSalonId;

  ServiceState({
    required this.services,
    required this.availableServices,
    this.specificService,
    required this.isLoading,
    required this.isLoadingAvailableServices,
    required this.isLoadingSpecificService,
    required this.isCreating,
    required this.isUpdating,
    required this.isDeleting,
    required this.isAddingExistingService,
    this.error,
    this.currentSalonId,
  });

  factory ServiceState.initial() {
    return ServiceState(
      services: [],
      availableServices: [],
      specificService: null,
      isLoading: false,
      isLoadingAvailableServices: false,
      isLoadingSpecificService: false,
      isCreating: false,
      isUpdating: false,
      isDeleting: false,
      isAddingExistingService: false,
      error: null,
      currentSalonId: null,
    );
  }

  ServiceState copyWith({
    List<Service>? services,
    List<Service>? availableServices,
    Service? specificService,
    bool? isLoading,
    bool? isLoadingAvailableServices,
    bool? isLoadingSpecificService,
    bool? isCreating,
    bool? isUpdating,
    bool? isDeleting,
    bool? isAddingExistingService,
    String? error,
    String? currentSalonId,
  }) {
    return ServiceState(
      services: services ?? this.services,
      availableServices: availableServices ?? this.availableServices,
      specificService: specificService ?? this.specificService,
      isLoading: isLoading ?? this.isLoading,
      isLoadingAvailableServices: isLoadingAvailableServices ?? this.isLoadingAvailableServices,
      isLoadingSpecificService: isLoadingSpecificService ?? this.isLoadingSpecificService,
      isCreating: isCreating ?? this.isCreating,
      isUpdating: isUpdating ?? this.isUpdating,
      isDeleting: isDeleting ?? this.isDeleting,
      isAddingExistingService: isAddingExistingService ?? this.isAddingExistingService,
      error: error,
      currentSalonId: currentSalonId ?? this.currentSalonId,
    );
  }
}

final serviceProvider = StateNotifierProvider<ServiceNotifier, ServiceState>((ref) {
  final getServices = ref.watch(getServicesProvider);
  final getAllAvailableServices = ref.watch(getAllAvailableServicesProvider);
  final getSpecificService = ref.watch(getSpecificServiceProvider);
  final createService = ref.watch(createServiceProvider);
  final updateService = ref.watch(updateServiceProvider);
  final deleteService = ref.watch(deleteServiceProvider);
  final addExistingServiceToSalon = ref.watch(addExistingServiceToSalonProvider);
  
  final notifier = ServiceNotifier(
    getServices, 
    getAllAvailableServices, 
    getSpecificService, 
    createService, 
    updateService, 
    deleteService, 
    addExistingServiceToSalon
  );
  
  // Listen to salon changes and automatically refresh data
  ref.listen<SalonOwnerState>(salonOwnerProvider, (previous, next) {
    final selectedSalon = next.selectedSalon;
          if (selectedSalon != null && selectedSalon.id != notifier.state.currentSalonId) {
        // Salon has changed, clear old data and refresh services
        // Use Future.microtask to avoid modifying state during build
        Future.microtask(() {
          notifier.clearData(); // Clear old data first
          notifier.loadServicesForSalon(selectedSalon.id);
        });
      }
  });
  
  return notifier;
}); 