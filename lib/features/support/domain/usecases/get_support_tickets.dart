import '../entities/support_ticket.dart';
import '../repositories/support_repository.dart';

class GetSupportTickets {
  final SupportRepository repository;

  GetSupportTickets(this.repository);

  Future<PaginatedSupportTickets> call({
    int page = 1,
    int limit = 10,
    String? status,
    String? category,
    String? priority,
  }) async {
    return await repository.getSupportTickets(
      page: page,
      limit: limit,
      status: status,
      category: category,
      priority: priority,
    );
  }
}










