import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/support_provider.dart';
import '../../domain/entities/support_ticket.dart';

class SupportMessageScreen extends ConsumerStatefulWidget {
  const SupportMessageScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SupportMessageScreen> createState() => _SupportMessageScreenState();
}

class _SupportMessageScreenState extends ConsumerState<SupportMessageScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  String? _selectedCategory;
  String _selectedPriority = 'medium';
  bool _isSubmitting = false;

  final List<String> _priorities = [
    'low',
    'medium',
    'high',
  ];

  @override
  void initState() {
    super.initState();
    // Load support categories when the screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(supportCategoriesNotifierProvider.notifier).loadSupportCategories();
    });
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final createTicketNotifier = ref.read(createSupportTicketNotifierProvider.notifier);
    final categoriesAsync = ref.watch(supportCategoriesNotifierProvider);

    // Listen for successful ticket creation
    ref.listen<AsyncValue<SupportTicket?>>(createSupportTicketNotifierProvider, (previous, next) {
      next.whenOrNull(
        data: (ticket) {
          if (ticket != null && mounted && _isSubmitting) {
            _subjectController.clear();
            _messageController.clear();
            setState(() {
              _isSubmitting = false;
            });
            
            // Show success message
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Support message sent successfully!'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 2),
              ),
            );
            
            // Safely navigate back with a small delay to ensure UI is updated
            final navigator = Navigator.of(context);
            Future.delayed(const Duration(milliseconds: 500), () {
              if (mounted && navigator.canPop()) {
                navigator.pop();
              }
            });
          }
        },
        error: (error, stack) {
          if (mounted) {
            setState(() {
              _isSubmitting = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to send message: $error'),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 3),
              ),
            );
          }
        },
      );
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Send Support Message'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Subject field
              TextFormField(
                controller: _subjectController,
                decoration: const InputDecoration(
                  labelText: 'Subject',
                  hintText: 'Brief description of your issue',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a subject';
                  }
                  if (value.trim().length < 5) {
                    return 'Subject must be at least 5 characters long';
                  }
                  if (value.trim().length > 200) {
                    return 'Subject must be no more than 200 characters long';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Category dropdown
              categoriesAsync.when(
                data: (categories) => DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  hint: const Text('Select a category'),
                  items: categories.map((category) {
                    return DropdownMenuItem(
                      value: category.value,
                      child: Text(category.label),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedCategory = value;
                      });
                    }
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select a category';
                    }
                    return null;
                  },
                ),
                loading: () => DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  hint: const Text('Loading categories...'),
                  items: const [],
                  onChanged: (value) {},
                ),
                error: (error, stack) => DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                    errorText: 'Failed to load categories',
                  ),
                  hint: const Text('Error loading categories'),
                  items: const [],
                  onChanged: (value) {},
                ),
              ),
              const SizedBox(height: 16),

              // Priority dropdown
              DropdownButtonFormField<String>(
                value: _selectedPriority,
                decoration: const InputDecoration(
                  labelText: 'Priority',
                  border: OutlineInputBorder(),
                ),
                items: _priorities.map((priority) {
                  return DropdownMenuItem(
                    value: priority,
                    child: Text(priority.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedPriority = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),

              // Message field
              TextFormField(
                controller: _messageController,
                decoration: const InputDecoration(
                  labelText: 'Message',
                  hintText: 'Describe your issue or question in detail',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 6,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a message';
                  }
                  if (value.trim().length < 10) {
                    return 'Message must be at least 10 characters long';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Submit button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : () async => await _submitMessage(createTicketNotifier),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4CAF50),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isSubmitting
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            ),
                            SizedBox(width: 12),
                            Text('Sending...'),
                          ],
                        )
                      : const Text(
                          'Send Message',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitMessage(CreateSupportTicketNotifier createTicketNotifier) async {
    if (_formKey.currentState!.validate() && !_isSubmitting) {
      setState(() {
        _isSubmitting = true;
      });

      final request = CreateSupportTicketRequest(
        subject: _subjectController.text.trim(),
        description: _messageController.text.trim(),
        category: _selectedCategory ?? 'general_inquiry',
        priority: _selectedPriority,
      );

      try {
        await createTicketNotifier.createSupportTicket(request);
        // Success handling is done in the listener above
        // No need to duplicate navigation or success message here
      } catch (e) {
        if (mounted) {
          setState(() {
            _isSubmitting = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to send message: ${e.toString()}'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    }
  }
}
