import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../../../../core/utils/logger.dart';
import '../../../../core/exceptions/subscription_limit_exception.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/config/api_config.dart';
import '../providers/staff_provider.dart';
import '../../../subscriptions/presentation/widgets/subscription_limit_error_dialog.dart';

class AddStaffScreen extends ConsumerStatefulWidget {
  final String salonId;
  final String salonName;

  const AddStaffScreen({
    Key? key,
    required this.salonId,
    required this.salonName,
  }) : super(key: key);

  @override
  ConsumerState<AddStaffScreen> createState() => _AddStaffScreenState();
}

class _AddStaffScreenState extends ConsumerState<AddStaffScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _experienceController = TextEditingController();
  final _bioController = TextEditingController();
  final _commissionController = TextEditingController();
  final _hourlyRateController = TextEditingController();
  
  final List<String> _specializations = [];
  final List<String> _availableSpecializations = [
    'haircut', 'coloring', 'styling', 'treatment', 'extensions',
    'braiding', 'updo', 'men\'s cut', 'kids cut', 'bridal',
  ];
  final TextEditingController _customSpecializationController = TextEditingController();

  String? _selectedAvatar;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _experienceController.dispose();
    _bioController.dispose();
    _commissionController.dispose();
    _hourlyRateController.dispose();
    _customSpecializationController.dispose();
    super.dispose();
  }

  String _formatPhoneNumber(String phone) {
    // Remove all non-digit and non-plus characters
    String cleanPhone = phone.replaceAll(RegExp(r'[^\d+]'), '');
    
    // If it doesn't start with +, add it
    if (!cleanPhone.startsWith('+')) {
      cleanPhone = '+$cleanPhone';
    }
    
    return cleanPhone;
  }

  void _addSpecialization(String specialization) {
    final trimmedSpecialization = specialization.trim();
    if (trimmedSpecialization.isNotEmpty && !_specializations.contains(trimmedSpecialization)) {
      setState(() {
        _specializations.add(trimmedSpecialization);
      });
    }
  }

  void _addCustomSpecialization() {
    final customSpec = _customSpecializationController.text.trim();
    if (customSpec.isNotEmpty) {
      _addSpecialization(customSpec);
      _customSpecializationController.clear();
    }
  }

  void _removeSpecialization(String specialization) {
    setState(() {
      _specializations.remove(specialization);
    });
  }

  Future<void> _pickAvatar() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        withData: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.path != null) {
          setState(() {
            _selectedAvatar = file.path;
          });
          Logger.info('Selected avatar: ${file.path}');
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error: Could not access the selected image'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      Logger.error('Error picking avatar: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    _formKey.currentState!.save();
    
    try {
      Logger.info('Starting staff creation in screen');
      
      await ref.read(staffNotifierProvider.notifier).createStaffMember(
        salonId: widget.salonId,
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        experienceYears: int.parse(_experienceController.text),
        commissionRate: double.tryParse(_commissionController.text) ?? 0.0,
        hourlyRate: _hourlyRateController.text.isNotEmpty 
            ? double.tryParse(_hourlyRateController.text) 
            : null,
        bio: _bioController.text.trim().isNotEmpty ? _bioController.text.trim() : null,
        specializations: _specializations,
        avatar: _selectedAvatar,
      ).timeout(
        const Duration(seconds: 60), // Add timeout to prevent hanging
        onTimeout: () {
          Logger.error('Staff creation timed out in screen after 60 seconds');
          throw Exception('Request timed out. Please check your connection and try again.');
        },
      );
      
      // Navigate back on success
      if (mounted) {
        Navigator.of(context).pop(true); // Return true to indicate success
      }
    } catch (e) {
      Logger.error('Error in _submitForm: $e');
      Logger.error('Error type: ${e.runtimeType}');
      
      // Handle subscription limit errors specially
      if (e is SubscriptionLimitException) {
        Logger.info('Subscription limit exception caught in AddStaffScreen');
        Logger.info('Exception message: ${e.message}');
        Logger.info('Exception limitType: ${e.limitType}');
        Logger.info('Exception currentUsage: ${e.currentUsage}');
        Logger.info('Exception limit: ${e.limit}');
        if (mounted) {
          Logger.info('Showing subscription limit error dialog');
          showSubscriptionLimitErrorDialog(context, e);
        } else {
          Logger.error('Widget not mounted, cannot show dialog');
        }
      } else {
        Logger.info('Non-subscription limit error in AddStaffScreen: ${e.toString()}');
        // Show generic error message to user
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add Staff Member',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Adding to ${widget.salonName}',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFB16CEA),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            )
          else
            TextButton(
              onPressed: _submitForm,
              child: const Text(
                'Save',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar Selection
              Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _pickAvatar,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                          borderRadius: BorderRadius.circular(50),
                          border: Border.all(
                            color: const Color(0xFFB16CEA),
                            width: 3,
                          ),
                        ),
                        child: _selectedAvatar != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(47),
                                child: FutureBuilder<bool>(
                                  future: File(_selectedAvatar!).exists(),
                                  builder: (context, snapshot) {
                                    if (snapshot.hasData && snapshot.data == true) {
                                      return Image.file(
                                        File(_selectedAvatar!),
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          Logger.error('Error loading image: $error');
                                          return Container(
                                            decoration: BoxDecoration(
                                              color: isDarkMode ? Colors.grey[700] : Colors.grey[300],
                                              borderRadius: BorderRadius.circular(47),
                                            ),
                                            child: const Icon(
                                              Icons.person,
                                              size: 50,
                                              color: Color(0xFFB16CEA),
                                            ),
                                          );
                                        },
                                      );
                                    } else {
                                      return Container(
                                        decoration: BoxDecoration(
                                          color: isDarkMode ? Colors.grey[700] : Colors.grey[300],
                                          borderRadius: BorderRadius.circular(47),
                                        ),
                                        child: const Icon(
                                          Icons.person,
                                          size: 50,
                                          color: Color(0xFFB16CEA),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              )
                            : const Icon(
                                Icons.person,
                                size: 50,
                                color: Color(0xFFB16CEA),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: _pickAvatar,
                      icon: const Icon(Icons.camera_alt, size: 18),
                      label: const Text('Add Photo'),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFB16CEA),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Basic Information
              Text(
                'Basic Information',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: _nameController,
                label: 'Full Name',
                hint: 'Enter full name',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Name is required';
                  }
                  if (value.length < 2) {
                    return 'Name must be at least 2 characters';
                  }
                  return null;
                },
              ),
              
              _buildTextField(
                controller: _emailController,
                label: 'Email',
                hint: 'Enter email address',
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Email is required';
                  }
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              
              _buildTextField(
                controller: _phoneController,
                label: 'Phone Number',
                hint: 'e.g., +1234567890 or +44123456789',
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Phone number is required';
                  }
                  final cleanPhone = value.replaceAll(RegExp(r'[^\d+]'), '');
                  if (cleanPhone.length < 10) {
                    return 'Phone number must be at least 10 digits';
                  }
                  if (cleanPhone.length > 15) {
                    return 'Phone number is too long';
                  }
                  
                  // Check if it has a country code (with or without +)
                  String phoneToCheck = cleanPhone;
                  if (!cleanPhone.startsWith('+')) {
                    // If no +, assume the first 1-4 digits are country code
                    if (cleanPhone.length < 11) {
                      return 'Please include country code (e.g., +1, +44)';
                    }
                    // Check if first 1-4 digits could be a valid country code
                    final possibleCountryCode = cleanPhone.substring(0, cleanPhone.length - 9);
                    if (possibleCountryCode.length < 1 || possibleCountryCode.length > 4) {
                      return 'Country code should be 1-4 digits';
                    }
                  } else {
                    // Has +, check country code after +
                    final countryCode = cleanPhone.substring(1);
                    if (countryCode.length < 1 || countryCode.length > 4) {
                      return 'Country code should be 1-4 digits';
                    }
                  }
                  return null;
                },
              ),
              
              // Phone number guidance
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.withOpacity(0.3)),
                ),
                child: const Text(
                  '💡 Tip: Use international format with country code (e.g., +1 for US, +44 for UK, +971 for UAE, +059 for Palestine)',
                  style: TextStyle(fontSize: 12, color: Colors.blue),
                ),
              ),
              
              _buildTextField(
                controller: _experienceController,
                label: 'Years of Experience',
                hint: 'e.g., 5',
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Experience is required';
                  }
                  final years = int.tryParse(value);
                  if (years == null || years < 0) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              
              _buildTextField(
                controller: _bioController,
                label: 'Bio (Optional)',
                hint: 'Tell us about the staff member...',
                maxLines: 3,
              ),
              
              const SizedBox(height: 32),
              
              // Financial Information
              Text(
                'Financial Information',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: _commissionController,
                label: 'Commission Rate (%)',
                hint: 'e.g., 15.0',
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Commission rate is required';
                  }
                  final rate = double.tryParse(value);
                  if (rate == null || rate < 0) {
                    return 'Please enter a valid percentage';
                  }
                  return null;
                },
              ),
              
              _buildTextField(
                controller: _hourlyRateController,
                label: 'Hourly Rate (\$)',
                hint: 'e.g., 20.00',
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    if (double.tryParse(value) == null) {
                      return 'Please enter a valid number';
                    }
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 32),
              
              // Specializations
              Text(
                'Specializations',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Select from common specializations or add custom ones:',
                style: TextStyle(
                  fontSize: 14, 
                  color: isDarkMode ? Colors.white70 : Colors.grey[600],
                ),
              ),
              const SizedBox(height: 16),
              
              // Selected specializations
              if (_specializations.isNotEmpty) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _specializations.map((spec) {
                    return Chip(
                      label: Text(spec),
                      onDeleted: () => _removeSpecialization(spec),
                      deleteIcon: const Icon(Icons.close, size: 16),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
              ],
              
              // Available specializations
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _availableSpecializations
                    .where((spec) => !_specializations.contains(spec))
                    .map((spec) {
                  return ActionChip(
                    label: Text(spec),
                    onPressed: () => _addSpecialization(spec),
                    backgroundColor: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                  );
                }).toList(),
              ),
              
              const SizedBox(height: 20),
              
              // Custom specialization input
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _customSpecializationController,
                      decoration: const InputDecoration(
                        labelText: 'Add Custom Specialization',
                        hintText: 'e.g., highlights, balayage, keratin treatment',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      onFieldSubmitted: (_) => _addCustomSpecialization(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: _addCustomSpecialization,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB16CEA),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 40),
              
              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: Color(0xFFB16CEA)),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          color: Color(0xFFB16CEA),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB16CEA),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text(
                              'Add Staff Member',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
