import '../entities/support_ticket.dart';
import '../repositories/support_repository.dart';

class GetSupportTicketById {
  final SupportRepository repository;

  GetSupportTicketById(this.repository);

  Future<SupportTicket> call(String ticketId) async {
    return await repository.getSupportTicketById(ticketId);
  }
}










