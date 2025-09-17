import '../entities/support_statistics.dart';
import '../entities/support_ticket.dart';
import '../entities/support_category.dart';

abstract class SupportRepository {
  /// Fetches support statistics for the salon
  /// Returns support statistics including total count, breakdown by status, category, and priority
  Future<SupportStatistics> getSupportStatistics();

  /// Creates a new support ticket
  /// Returns the created support ticket with all details
  Future<SupportTicket> createSupportTicket(CreateSupportTicketRequest request);

  /// Gets paginated list of support tickets
  /// Returns a list of support tickets with pagination information
  Future<PaginatedSupportTickets> getSupportTickets({
    int page = 1,
    int limit = 10,
    String? status,
    String? category,
    String? priority,
  });

  /// Gets a specific support ticket by ID
  /// Returns the support ticket with all details including messages
  Future<SupportTicket> getSupportTicketById(String ticketId);

  /// Adds a message to an existing support ticket
  /// Returns the updated support ticket with the new message
  Future<SupportTicket> addMessageToSupportTicket(
    String ticketId,
    AddSupportTicketMessageRequest request,
  );
  
  /// Gets available support categories
  /// Returns a list of support categories with their labels and descriptions
  Future<List<SupportCategory>> getSupportCategories();
}
