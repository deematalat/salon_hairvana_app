import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/support_provider.dart';
import '../../domain/entities/support_ticket.dart';

class SupportApiTestScreen extends ConsumerStatefulWidget {
  const SupportApiTestScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SupportApiTestScreen> createState() => _SupportApiTestScreenState();
}

class _SupportApiTestScreenState extends ConsumerState<SupportApiTestScreen> {
  String _testResults = '';

  void _addResult(String result) {
    setState(() {
      _testResults += '$result\n';
    });
  }

  Future<void> _testGetSupportStatistics() async {
    _addResult('🔄 Testing: Get Support Statistics...');
    try {
      final notifier = ref.read(supportStatisticsNotifierProvider.notifier);
      await notifier.loadSupportStatistics();
      final stats = ref.read(supportStatisticsNotifierProvider).value;
      if (stats != null) {
        _addResult('✅ Success: Found ${stats.total} total tickets');
        _addResult('   - Open: ${stats.byStatus.open}');
        _addResult('   - In Progress: ${stats.byStatus.inProgress}');
        _addResult('   - Resolved: ${stats.byStatus.resolved}');
        _addResult('   - Closed: ${stats.byStatus.closed}');
      } else {
        _addResult('❌ Failed: No statistics data received');
      }
    } catch (e) {
      _addResult('❌ Error: $e');
    }
    _addResult('');
  }

  Future<void> _testGetSupportTickets() async {
    _addResult('🔄 Testing: Get Support Tickets...');
    try {
      final notifier = ref.read(supportTicketsNotifierProvider.notifier);
      await notifier.loadSupportTickets(page: 1, limit: 5);
      final tickets = ref.read(supportTicketsNotifierProvider).value;
      if (tickets != null) {
        _addResult('✅ Success: Found ${tickets.tickets.length} tickets');
        _addResult('   - Total: ${tickets.pagination.total}');
        _addResult('   - Page: ${tickets.pagination.page}');
        _addResult('   - Total Pages: ${tickets.pagination.totalPages}');
        for (final ticket in tickets.tickets.take(3)) {
          _addResult('   - Ticket: ${ticket.ticketNumber} (${ticket.status})');
        }
      } else {
        _addResult('❌ Failed: No tickets data received');
      }
    } catch (e) {
      _addResult('❌ Error: $e');
    }
    _addResult('');
  }

  Future<void> _testCreateSupportTicket() async {
    _addResult('🔄 Testing: Create Support Ticket...');
    try {
      final request = CreateSupportTicketRequest(
        category: 'technical',
        priority: 'medium',
        subject: 'Test Ticket from App',
        description: 'This is a test ticket created from the mobile app to verify the API integration.',
      );

      final notifier = ref.read(createSupportTicketNotifierProvider.notifier);
      await notifier.createSupportTicket(request);
      final ticket = ref.read(createSupportTicketNotifierProvider).value;
      
      if (ticket != null) {
        _addResult('✅ Success: Created ticket ${ticket.ticketNumber}');
        _addResult('   - ID: ${ticket.id}');
        _addResult('   - Status: ${ticket.status}');
        _addResult('   - Subject: ${ticket.subject}');
      } else {
        _addResult('❌ Failed: No ticket data received');
      }
    } catch (e) {
      _addResult('❌ Error: $e');
    }
    _addResult('');
  }

  Future<void> _testGetSpecificTicket() async {
    _addResult('🔄 Testing: Get Specific Ticket...');
    try {
      // First get a list of tickets to find an ID
      final ticketsNotifier = ref.read(supportTicketsNotifierProvider.notifier);
      await ticketsNotifier.loadSupportTickets(page: 1, limit: 1);
      final tickets = ref.read(supportTicketsNotifierProvider).value;
      
      if (tickets != null && tickets.tickets.isNotEmpty) {
        final ticketId = tickets.tickets.first.id;
        _addResult('   Using ticket ID: $ticketId');
        
        final notifier = ref.read(supportTicketNotifierProvider.notifier);
        await notifier.loadSupportTicket(ticketId);
        final ticket = ref.read(supportTicketNotifierProvider).value;
        
        if (ticket != null) {
          _addResult('✅ Success: Retrieved ticket ${ticket.ticketNumber}');
          _addResult('   - Subject: ${ticket.subject}');
          _addResult('   - Status: ${ticket.status}');
          _addResult('   - Messages: ${ticket.messages.length}');
        } else {
          _addResult('❌ Failed: No ticket data received');
        }
      } else {
        _addResult('❌ Skipped: No tickets available to test with');
      }
    } catch (e) {
      _addResult('❌ Error: $e');
    }
    _addResult('');
  }

  Future<void> _testAddMessageToTicket() async {
    _addResult('🔄 Testing: Add Message to Ticket...');
    try {
      // First get a list of tickets to find an ID
      final ticketsNotifier = ref.read(supportTicketsNotifierProvider.notifier);
      await ticketsNotifier.loadSupportTickets(page: 1, limit: 1);
      final tickets = ref.read(supportTicketsNotifierProvider).value;
      
      if (tickets != null && tickets.tickets.isNotEmpty) {
        final ticketId = tickets.tickets.first.id;
        _addResult('   Using ticket ID: $ticketId');
        
        final request = AddSupportTicketMessageRequest(
          message: 'This is a test message added from the mobile app to verify the API integration.',
        );

        final notifier = ref.read(addMessageToSupportTicketNotifierProvider.notifier);
        await notifier.addMessageToSupportTicket(ticketId, request);
        final updatedTicket = ref.read(addMessageToSupportTicketNotifierProvider).value;
        
        if (updatedTicket != null) {
          _addResult('✅ Success: Added message to ticket ${updatedTicket.ticketNumber}');
          _addResult('   - Total messages: ${updatedTicket.messages.length}');
        } else {
          _addResult('❌ Failed: No updated ticket data received');
        }
      } else {
        _addResult('❌ Skipped: No tickets available to test with');
      }
    } catch (e) {
      _addResult('❌ Error: $e');
    }
    _addResult('');
  }

  Future<void> _runAllTests() async {
    setState(() {
      _testResults = '🚀 Starting Support API Tests...\n\n';
    });

    await _testGetSupportStatistics();
    await _testGetSupportTickets();
    await _testCreateSupportTicket();
    await _testGetSpecificTicket();
    await _testAddMessageToTicket();

    _addResult('🏁 All tests completed!');
  }

  void _clearResults() {
    setState(() {
      _testResults = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Support API Test'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: _clearResults,
            tooltip: 'Clear Results',
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Support API Endpoints Test',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'This screen tests all 5 support API endpoints to verify they are working correctly.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _runAllTests,
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Run All Tests'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _testGetSupportStatistics,
                          icon: const Icon(Icons.analytics),
                          label: const Text('Test Stats'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _testGetSupportTickets,
                          icon: const Icon(Icons.list),
                          label: const Text('Test Tickets'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _testCreateSupportTicket,
                          icon: const Icon(Icons.add),
                          label: const Text('Test Create'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _testGetSpecificTicket,
                          icon: const Icon(Icons.info),
                          label: const Text('Test Get'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _testAddMessageToTicket,
                          icon: const Icon(Icons.message),
                          label: const Text('Test Message'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Text(
                      _testResults.isEmpty ? 'Tap "Run All Tests" to start testing the support API endpoints...' : _testResults,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}










