import '../entities/support_ticket.dart';
import '../repositories/support_repository.dart';

class AddMessageToSupportTicket {
  final SupportRepository repository;

  AddMessageToSupportTicket(this.repository);

  Future<SupportTicket> call(
    String ticketId,
    AddSupportTicketMessageRequest request,
  ) async {
    return await repository.addMessageToSupportTicket(ticketId, request);
  }
}










