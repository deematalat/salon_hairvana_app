import '../entities/support_ticket.dart';
import '../repositories/support_repository.dart';

class CreateSupportTicket {
  final SupportRepository repository;

  CreateSupportTicket(this.repository);

  Future<SupportTicket> call(CreateSupportTicketRequest request) async {
    return await repository.createSupportTicket(request);
  }
}










