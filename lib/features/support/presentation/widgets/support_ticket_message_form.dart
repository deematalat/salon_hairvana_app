import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/support_ticket.dart';
import '../providers/support_provider.dart';

class SupportTicketMessageForm extends ConsumerStatefulWidget {
  final String ticketId;
  final VoidCallback? onMessageAdded;

  const SupportTicketMessageForm({
    Key? key,
    required this.ticketId,
    this.onMessageAdded,
  }) : super(key: key);

  @override
  ConsumerState<SupportTicketMessageForm> createState() => _SupportTicketMessageFormState();
}

class _SupportTicketMessageFormState extends ConsumerState<SupportTicketMessageForm> {
  final _formKey = GlobalKey<FormState>();
  final _messageController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final addMessageAsync = ref.watch(addMessageToSupportTicketNotifierProvider);
    final addMessageNotifier = ref.read(addMessageToSupportTicketNotifierProvider.notifier);

    // Listen for successful message addition
    ref.listen<AsyncValue<SupportTicket?>>(addMessageToSupportTicketNotifierProvider, (previous, next) {
      next.whenOrNull(
        data: (ticket) {
          if (ticket != null) {
            _messageController.clear();
            _isSubmitting = false;
            widget.onMessageAdded?.call();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Message added successfully'),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
        error: (error, _) {
          _isSubmitting = false;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $error'),
              backgroundColor: Colors.red,
            ),
          );
        },
      );
    });

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add Message',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _messageController,
                decoration: const InputDecoration(
                  labelText: 'Message',
                  hintText: 'Type your message here...',
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a message';
                  }
                  return null;
                },
                enabled: !_isSubmitting,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitMessage,
                  child: _isSubmitting
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 8),
                            Text('Adding Message...'),
                          ],
                        )
                      : const Text('Add Message'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitMessage() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSubmitting = true;
      });

      final request = AddSupportTicketMessageRequest(
        message: _messageController.text.trim(),
      );

      final addMessageNotifier = ref.read(addMessageToSupportTicketNotifierProvider.notifier);
      addMessageNotifier.addMessageToSupportTicket(widget.ticketId, request);
    }
  }
}










