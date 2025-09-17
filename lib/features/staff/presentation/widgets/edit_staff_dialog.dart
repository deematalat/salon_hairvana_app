import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../../../../core/utils/logger.dart';
import '../providers/staff_provider.dart';
import '../../domain/entities/staff_member.dart';

class EditStaffDialog extends ConsumerStatefulWidget {
  final StaffMember staffMember;
  final VoidCallback onStaffUpdated;

  const EditStaffDialog({
    Key? key,
    required this.staffMember,
    required this.onStaffUpdated,
  }) : super(key: key);

  @override
  ConsumerState<EditStaffDialog> createState() => _EditStaffDialogState();
}

class _EditStaffDialogState extends ConsumerState<EditStaffDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _experienceController;
  late TextEditingController _bioController;
  late TextEditingController _commissionController;
  late TextEditingController _hourlyRateController;
  
  late List<String> _specializations;
  final List<String> _availableSpecializations = [
    'haircut', 'coloring', 'styling', 'treatment', 'extensions',
    'braiding', 'updo', 'men\'s cut', 'kids cut', 'bridal',
  ];
  late TextEditingController _customSpecializationController;

  String? _selectedAvatar;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.staffMember.name);
    _emailController = TextEditingController(text: widget.staffMember.email);
    _phoneController = TextEditingController(text: widget.staffMember.phone);
    _experienceController = TextEditingController(text: widget.staffMember.experienceYears.toString());
    _bioController = TextEditingController(text: widget.staffMember.bio ?? '');
    _commissionController = TextEditingController(text: widget.staffMember.commissionRate.toString());
    _hourlyRateController = TextEditingController(
      text: widget.staffMember.hourlyRate?.toString() ?? '',
    );
    _customSpecializationController = TextEditingController();
    _specializations = List.from(widget.staffMember.specializations);
  }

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
    
    // Log the formatted phone number for debugging
    Logger.info('Original phone: $phone, Formatted phone: $cleanPhone');
    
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

    _formKey.currentState!.save();
    
    try {
      await ref.read(staffNotifierProvider.notifier).updateStaffMember(
        staffId: widget.staffMember.id,
        salonId: widget.staffMember.salonId,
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
      );
      
      // Close dialog on success
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      // Error will be handled by the main screen's error listener
      Logger.error('Error in _submitForm: $e');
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
    
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFB16CEA),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.edit, color: Colors.white, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Edit Staff Member',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Updating ${widget.staffMember.name}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            
            // Form
            Flexible(
              child: SingleChildScrollView(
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
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                                  borderRadius: BorderRadius.circular(40),
                                  border: Border.all(
                                    color: const Color(0xFFB16CEA),
                                    width: 2,
                                  ),
                                ),
                                child: _selectedAvatar != null
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(38),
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
                                                      borderRadius: BorderRadius.circular(38),
                                                    ),
                                                    child: const Icon(
                                                      Icons.person,
                                                      size: 40,
                                                      color: Color(0xFFB16CEA),
                                                    ),
                                                  );
                                                },
                                              );
                                            } else {
                                              return Container(
                                                decoration: BoxDecoration(
                                                  color: isDarkMode ? Colors.grey[700] : Colors.grey[300],
                                                  borderRadius: BorderRadius.circular(38),
                                                ),
                                                child: const Icon(
                                                  Icons.person,
                                                  size: 40,
                                                  color: Color(0xFFB16CEA),
                                                ),
                                              );
                                            }
                                          },
                                        ),
                                      )
                                    : const Icon(
                                        Icons.person,
                                        size: 40,
                                        color: Color(0xFFB16CEA),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: _pickAvatar,
                              icon: const Icon(Icons.camera_alt, size: 16),
                              label: const Text('Change Photo'),
                              style: TextButton.styleFrom(
                                foregroundColor: const Color(0xFFB16CEA),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Basic Information
                      const Text(
                        'Basic Information',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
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
                        padding: const EdgeInsets.all(8),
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
                      
                      const SizedBox(height: 20),
                      
                      // Financial Information
                      const Text(
                        'Financial Information',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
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
                      
                      const SizedBox(height: 20),
                      
                      // Specializations
                      const Text(
                        'Specializations',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Select from common specializations or add custom ones:',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 12),
                      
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
                        const SizedBox(height: 16),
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
                      
                      const SizedBox(height: 16),
                      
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
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: _addCustomSpecialization,
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('Add'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFB16CEA),
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // Actions
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDarkMode ? Colors.grey[900] : Colors.grey[50],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB16CEA),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                        : const Text('Update'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
} 