import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/client.dart';
import '../../domain/usecases/get_clients.dart';
import '../../data/repositories/client_repository_impl.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/providers/salon_change_provider.dart';

// 1. Repository Provider
final clientRepositoryProvider = Provider<ClientRepositoryImpl>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return ClientRepositoryImpl(apiService);
});

// 2. Use Case Provider
final getClientsProvider = Provider<GetClients>((ref) {
  final repository = ref.watch(clientRepositoryProvider);
  return GetClients(repository);
});

// 3. State Notifier Provider for the screen
class ClientsState {
  final List<Client> clients;
  final bool isLoading;
  final String? error;

  ClientsState({
    this.clients = const [],
    this.isLoading = false,
    this.error,
  });

  ClientsState copyWith({
    List<Client>? clients,
    bool? isLoading,
    String? error,
  }) {
    return ClientsState(
      clients: clients ?? this.clients,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

final clientsProvider = StateNotifierProvider<ClientsNotifier, ClientsState>((ref) {
  final getClients = ref.watch(getClientsProvider);
  final clientsNotifier = ClientsNotifier(getClients);
  
  // Listen to salon changes and refresh clients when salon changes
  ref.listen<String?>(salonChangeProvider, (previous, next) {
    // Trigger on initial salon selection (previous is null, next is not null)
    // or when salon actually changes (both are not null and different)
    if ((previous == null && next != null) || 
        (previous != null && previous != next && next != null)) {
      Logger.info('Salon change detected in clients provider: $previous -> $next');
      clientsNotifier.onSalonChanged();
    }
  });
  
  return clientsNotifier;
});

class ClientsNotifier extends StateNotifier<ClientsState> {
  final GetClients _getClients;
  String? _currentSalonId;

  ClientsNotifier(this._getClients) : super(ClientsState()) {
    // Don't load clients automatically - use lazy loading instead
  }

  Future<void> loadClients() async {
    try {
      Logger.info('Starting to load clients...');
      
      // Check if we have a selected salon before attempting to load clients
      final selectedSalonId = await SecureStorageService.instance.getLastSelectedSalonId();
      if (selectedSalonId == null || selectedSalonId.isEmpty) {
        Logger.warning('No salon selected, cannot load clients');
        state = state.copyWith(
          isLoading: false,
          error: 'No salon selected. Please select a salon first.',
        );
        return;
      }
      
      // Check if salon has changed - if so, clear previous data first
      if (_currentSalonId != null && _currentSalonId != selectedSalonId) {
        Logger.info('Salon changed from $_currentSalonId to $selectedSalonId, clearing previous data');
        state = state.copyWith(clients: const [], error: null);
      }
      
      state = state.copyWith(isLoading: true, error: null);
      _currentSalonId = selectedSalonId;
      
      Logger.info('Loading clients for salon: $selectedSalonId');
      final clients = await _getClients();
      
      Logger.info('Successfully loaded ${clients.length} clients');
      state = state.copyWith(
        clients: clients,
        isLoading: false,
        error: null,
      );
    } catch (e) {
      Logger.error('Error loading clients: $e');
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  // Method to refresh clients when salon selection changes
  Future<void> refreshClients() async {
    Logger.info('Refreshing clients...');
    await loadClients();
  }

  // Method to clear clients (useful when salon changes)
  void clearClients() {
    Logger.info('Clearing clients data');
    _currentSalonId = null;
    state = state.copyWith(
      clients: const [],
      error: null,
      isLoading: false,
    );
  }

  // Method to handle salon change - clears cache and reloads
  Future<void> onSalonChanged() async {
    Logger.info('Salon changed detected, clearing clients cache and reloading...');
    clearClients();
    await loadClients();
  }
} 