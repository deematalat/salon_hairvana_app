import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/client.dart';
import '../../domain/usecases/get_clients.dart';
import '../../data/repositories/client_repository_impl.dart';
import '../../../../core/services/api_service.dart';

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
  return ClientsNotifier(getClients);
});

class ClientsNotifier extends StateNotifier<ClientsState> {
  final GetClients _getClients;

  ClientsNotifier(this._getClients) : super(ClientsState()) {
    loadClients();
  }

  Future<void> loadClients() async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      final clients = await _getClients();
      
      state = state.copyWith(
        clients: clients,
        isLoading: false,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }
} 