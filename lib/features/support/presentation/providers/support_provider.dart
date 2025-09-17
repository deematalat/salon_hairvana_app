import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/support_repository_impl.dart';
import '../../domain/entities/support_statistics.dart';
import '../../domain/entities/support_ticket.dart';
import '../../domain/entities/support_category.dart';
import '../../domain/repositories/support_repository.dart';
import '../../domain/usecases/get_support_statistics.dart';
import '../../domain/usecases/get_support_tickets.dart';
import '../../domain/usecases/get_support_ticket_by_id.dart';
import '../../domain/usecases/create_support_ticket.dart';
import '../../domain/usecases/add_message_to_support_ticket.dart';
import '../../domain/usecases/get_support_categories.dart';

// Repository provider
final supportRepositoryProvider = Provider<SupportRepository>((ref) {
  return SupportRepositoryImpl();
});

// Use case providers
final getSupportStatisticsProvider = Provider<GetSupportStatistics>((ref) {
  final repository = ref.watch(supportRepositoryProvider);
  return GetSupportStatistics(repository);
});

final getSupportTicketsProvider = Provider<GetSupportTickets>((ref) {
  final repository = ref.watch(supportRepositoryProvider);
  return GetSupportTickets(repository);
});

final getSupportTicketByIdProvider = Provider<GetSupportTicketById>((ref) {
  final repository = ref.watch(supportRepositoryProvider);
  return GetSupportTicketById(repository);
});

final createSupportTicketProvider = Provider<CreateSupportTicket>((ref) {
  final repository = ref.watch(supportRepositoryProvider);
  return CreateSupportTicket(repository);
});

final addMessageToSupportTicketProvider = Provider<AddMessageToSupportTicket>((ref) {
  final repository = ref.watch(supportRepositoryProvider);
  return AddMessageToSupportTicket(repository);
});

final getSupportCategoriesProvider = Provider<GetSupportCategories>((ref) {
  final repository = ref.watch(supportRepositoryProvider);
  return GetSupportCategories(repository);
});

// State notifier for support statistics
class SupportStatisticsNotifier extends StateNotifier<AsyncValue<SupportStatistics?>> {
  final GetSupportStatistics _getSupportStatistics;

  SupportStatisticsNotifier(this._getSupportStatistics)
      : super(const AsyncValue.data(null));

  Future<void> loadSupportStatistics() async {
    state = const AsyncValue.loading();
    try {
      final statistics = await _getSupportStatistics();
      state = AsyncValue.data(statistics);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void clearStatistics() {
    state = const AsyncValue.data(null);
  }
}

// State notifier provider
final supportStatisticsNotifierProvider = StateNotifierProvider<SupportStatisticsNotifier, AsyncValue<SupportStatistics?>>((ref) {
  final getSupportStatistics = ref.watch(getSupportStatisticsProvider);
  return SupportStatisticsNotifier(getSupportStatistics);
});

// State notifier for support tickets list
class SupportTicketsNotifier extends StateNotifier<AsyncValue<PaginatedSupportTickets?>> {
  final GetSupportTickets _getSupportTickets;

  SupportTicketsNotifier(this._getSupportTickets)
      : super(const AsyncValue.data(null));

  Future<void> loadSupportTickets({
    int page = 1,
    int limit = 10,
    String? status,
    String? category,
    String? priority,
  }) async {
    state = const AsyncValue.loading();
    try {
      final tickets = await _getSupportTickets(
        page: page,
        limit: limit,
        status: status,
        category: category,
        priority: priority,
      );
      state = AsyncValue.data(tickets);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void clearTickets() {
    state = const AsyncValue.data(null);
  }
}

// State notifier provider for support tickets
final supportTicketsNotifierProvider = StateNotifierProvider<SupportTicketsNotifier, AsyncValue<PaginatedSupportTickets?>>((ref) {
  final getSupportTickets = ref.watch(getSupportTicketsProvider);
  return SupportTicketsNotifier(getSupportTickets);
});

// State notifier for individual support ticket
class SupportTicketNotifier extends StateNotifier<AsyncValue<SupportTicket?>> {
  final GetSupportTicketById _getSupportTicketById;

  SupportTicketNotifier(this._getSupportTicketById)
      : super(const AsyncValue.data(null));

  Future<void> loadSupportTicket(String ticketId) async {
    state = const AsyncValue.loading();
    try {
      final ticket = await _getSupportTicketById(ticketId);
      state = AsyncValue.data(ticket);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void clearTicket() {
    state = const AsyncValue.data(null);
  }
}

// State notifier provider for individual support ticket
final supportTicketNotifierProvider = StateNotifierProvider<SupportTicketNotifier, AsyncValue<SupportTicket?>>((ref) {
  final getSupportTicketById = ref.watch(getSupportTicketByIdProvider);
  return SupportTicketNotifier(getSupportTicketById);
});

// State notifier for creating support tickets
class CreateSupportTicketNotifier extends StateNotifier<AsyncValue<SupportTicket?>> {
  final CreateSupportTicket _createSupportTicket;

  CreateSupportTicketNotifier(this._createSupportTicket)
      : super(const AsyncValue.data(null));

  Future<void> createSupportTicket(CreateSupportTicketRequest request) async {
    state = const AsyncValue.loading();
    try {
      final ticket = await _createSupportTicket(request);
      state = AsyncValue.data(ticket);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void reset() {
    state = const AsyncValue.data(null);
  }
}

// State notifier provider for creating support tickets
final createSupportTicketNotifierProvider = StateNotifierProvider<CreateSupportTicketNotifier, AsyncValue<SupportTicket?>>((ref) {
  final createSupportTicket = ref.watch(createSupportTicketProvider);
  return CreateSupportTicketNotifier(createSupportTicket);
});

// State notifier for adding messages to support tickets
class AddMessageToSupportTicketNotifier extends StateNotifier<AsyncValue<SupportTicket?>> {
  final AddMessageToSupportTicket _addMessageToSupportTicket;

  AddMessageToSupportTicketNotifier(this._addMessageToSupportTicket)
      : super(const AsyncValue.data(null));

  Future<void> addMessageToSupportTicket(
    String ticketId,
    AddSupportTicketMessageRequest request,
  ) async {
    state = const AsyncValue.loading();
    try {
      final updatedTicket = await _addMessageToSupportTicket(ticketId, request);
      state = AsyncValue.data(updatedTicket);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void reset() {
    state = const AsyncValue.data(null);
  }
}

// State notifier provider for adding messages to support tickets
final addMessageToSupportTicketNotifierProvider = StateNotifierProvider<AddMessageToSupportTicketNotifier, AsyncValue<SupportTicket?>>((ref) {
  final addMessageToSupportTicket = ref.watch(addMessageToSupportTicketProvider);
  return AddMessageToSupportTicketNotifier(addMessageToSupportTicket);
});

// State notifier for support categories
class SupportCategoriesNotifier extends StateNotifier<AsyncValue<List<SupportCategory>>> {
  final GetSupportCategories _getSupportCategories;

  SupportCategoriesNotifier(this._getSupportCategories)
      : super(const AsyncValue.loading());

  Future<void> loadSupportCategories() async {
    state = const AsyncValue.loading();
    try {
      final categories = await _getSupportCategories();
      state = AsyncValue.data(categories);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void clearCategories() {
    state = const AsyncValue.data([]);
  }
}

// State notifier provider for support categories
final supportCategoriesNotifierProvider = StateNotifierProvider<SupportCategoriesNotifier, AsyncValue<List<SupportCategory>>>((ref) {
  final getSupportCategories = ref.watch(getSupportCategoriesProvider);
  return SupportCategoriesNotifier(getSupportCategories);
});
