import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/salon_owner_provider.dart';
import '../../../mainnav/mainnav_screen.dart';
import '../../../../core/exceptions/subscription_limit_exception.dart';
import '../../../subscriptions/presentation/widgets/subscription_limit_error_dialog.dart';

class CreateSalonScreen extends ConsumerStatefulWidget {
  const CreateSalonScreen({super.key});

  @override
  ConsumerState<CreateSalonScreen> createState() => _CreateSalonScreenState();
}

class _CreateSalonScreenState extends ConsumerState<CreateSalonScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _countryController = TextEditingController();
  final _cityController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _streetAddressController = TextEditingController();
  final _zipCodeController = TextEditingController();
  final _stateController = TextEditingController();
  final _taxIdController = TextEditingController();
  final _businessLicenseController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _websiteController = TextEditingController();
  final _hoursController = TextEditingController();

  String? _selectedAvatarPath;
  List<String> _selectedGalleryPaths = [];
  List<String> _hours = [];
  bool _isLoading = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeInOut),
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.2, 0.8, curve: Curves.easeOutCubic),
    ));

    // Set default values for testing
    _nameController.text = '';
    _countryController.text = '';
    _cityController.text = '';
    _phoneController.text = '';
    _emailController.text = '';
    _streetAddressController.text = '';
    _zipCodeController.text = '';
    _stateController.text = '';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _animationController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _nameController.dispose();
    _countryController.dispose();
    _cityController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _streetAddressController.dispose();
    _zipCodeController.dispose();
    _stateController.dispose();
    _taxIdController.dispose();
    _businessLicenseController.dispose();
    _descriptionController.dispose();
    _websiteController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png'],
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _selectedAvatarPath = result.files.first.path;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking avatar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _pickGalleryImages() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png'],
        allowMultiple: true,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _selectedGalleryPaths = result.files
              .where((file) => file.path != null)
              .map((file) => file.path!)
              .toList();
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking gallery images: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _addHour() {
    if (_hoursController.text.isNotEmpty) {
      // Validate the hour format
      final hourText = _hoursController.text.trim();
      if (!hourText.contains(':') || hourText.split(':').length < 2) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please use format: day: time range (e.g., "saturday: 9:00 AM - 9:00 PM")'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
      
      setState(() {
        _hours.add(_hoursController.text);
        _hoursController.clear();
      });
    }
  }

  void _removeHour(int index) {
    setState(() {
      _hours.removeAt(index);
    });
  }

  void _clearAllHours() {
    setState(() {
      _hours.clear();
    });
  }

  void _addAllPresetHours() {
    final presetHours = [
      'monday: 9:00 AM - 6:00 PM',
      'tuesday: 9:00 AM - 6:00 PM',
      'wednesday: 9:00 AM - 6:00 PM',
      'thursday: 9:00 AM - 6:00 PM',
      'friday: 9:00 AM - 6:00 PM',
      'saturday: 9:00 AM - 5:00 PM',
      'sunday: Closed',
    ];
    setState(() {
      _hours.addAll(presetHours);
    });
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    // Check if avatar is selected (required by API)
    if (_selectedAvatarPath == null || _selectedAvatarPath!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Avatar image is required. Please select a salon avatar.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await ref.read(salonOwnerProvider.notifier).createSalon(
        name: _nameController.text,
        country: _countryController.text,
        city: _cityController.text,
        phone: _phoneController.text,
        email: _emailController.text,
        streetAddress: _streetAddressController.text,
        zipCode: _zipCodeController.text,
        stateName: _stateController.text,
        avatar: _selectedAvatarPath,
        hours: _hours.isNotEmpty ? _hours : null,
        taxId: _taxIdController.text.isNotEmpty ? _taxIdController.text : null,
        gallery: _selectedGalleryPaths.isNotEmpty ? _selectedGalleryPaths : null,
        businessLicense: _businessLicenseController.text.isNotEmpty ? _businessLicenseController.text : null,
        description: _descriptionController.text.isNotEmpty ? _descriptionController.text : null,
        website: _websiteController.text.isNotEmpty ? _websiteController.text : null,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Salon "${_nameController.text}" created successfully!',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Location: ${_cityController.text}, ${_stateController.text}',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Continue',
              textColor: Colors.white,
              onPressed: () {
                // Navigate to main navigation screen
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const MainNavScreen()),
                  (route) => false, // Remove all previous routes
                );
              },
            ),
          ),
        );
        
        // Navigate to main navigation screen after a short delay
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const MainNavScreen()),
              (route) => false, // Remove all previous routes
            );
          }
        });
      }
    } catch (e) {
      if (mounted) {
        // Handle subscription limit errors specially
        if (e is SubscriptionLimitException) {
          showSubscriptionLimitErrorDialog(context, e);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error creating salon: $e'),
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

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF0A0A0A) : const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'Create New Salon',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFB16CEA),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        elevation: 0,
      ),
      body: Stack(
        children: [
          FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(isTablet ? 32 : 16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFB16CEA), Color(0xFFFF6FB5)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.add_business,
                                size: 48,
                                color: Colors.white.withOpacity(0.9),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Create Your New Salon',
                                style: TextStyle(
                                  fontSize: isTablet ? 28 : 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Fill in the details below to create your new salon',
                                style: TextStyle(
                                  fontSize: isTablet ? 16 : 14,
                                  color: Colors.white.withOpacity(0.9),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Basic Information Section
                        _buildSectionHeader('Basic Information', Icons.info_outline),
                        const SizedBox(height: 16),

                        // Name
                        _buildTextField(
                          controller: _nameController,
                          label: 'Salon Name *',
                          hint: 'Enter salon name (2-100 characters)',
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Salon name is required';
                            }
                            if (value.length < 2) {
                              return 'Salon name must be at least 2 characters';
                            }
                            if (value.length > 100) {
                              return 'Salon name must be less than 100 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Email and Phone
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _emailController,
                                label: 'Email *',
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
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildTextField(
                                controller: _phoneController,
                                label: 'Phone *',
                                hint: 'Enter phone number',
                                keyboardType: TextInputType.phone,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Phone number is required';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Description
                        _buildTextField(
                          controller: _descriptionController,
                          label: 'Description',
                          hint: 'Enter salon description',
                          maxLines: 3,
                        ),
                        const SizedBox(height: 16),

                        // Website
                        _buildTextField(
                          controller: _websiteController,
                          label: 'Website',
                          hint: 'Enter website URL',
                          keyboardType: TextInputType.url,
                        ),
                        const SizedBox(height: 24),

                        // Location Information Section
                        _buildSectionHeader('Location Information', Icons.location_on),
                        const SizedBox(height: 16),

                        // Country and City
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _countryController,
                                label: 'Country *',
                                hint: 'Enter country',
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Country is required';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildTextField(
                                controller: _cityController,
                                label: 'City *',
                                hint: 'Enter city',
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'City is required';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // State and Zip Code
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _stateController,
                                label: 'State *',
                                hint: 'Enter state',
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'State is required';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildTextField(
                                controller: _zipCodeController,
                                label: 'Zip Code *',
                                hint: 'Enter zip code (e.g., 12345 or 12345-6789)',
                                keyboardType: TextInputType.number,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Zip code is required';
                                  }
                                  // Validate ZIP code format: 12345 or 12345-6789
                                  if (!RegExp(r'^\d{5}(-\d{4})?$').hasMatch(value)) {
                                    return 'ZIP code must be in format 12345 or 12345-6789';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Street Address
                        _buildTextField(
                          controller: _streetAddressController,
                          label: 'Street Address *',
                          hint: 'Enter street address (5-200 characters)',
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Street address is required';
                            }
                            if (value.length < 5) {
                              return 'Street address must be at least 5 characters';
                            }
                            if (value.length > 200) {
                              return 'Street address must be less than 200 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),

                        // Business Information Section
                        _buildSectionHeader('Business Information', Icons.business),
                        const SizedBox(height: 16),

                        // Tax ID and Business License
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _taxIdController,
                                label: 'Tax ID',
                                hint: 'Enter tax ID',
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildTextField(
                                controller: _businessLicenseController,
                                label: 'Business License',
                                hint: 'Enter business license',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Operating Hours Section
                        _buildSectionHeader('Operating Hours', Icons.schedule),
                        const SizedBox(height: 16),

                        // Help text for hours format
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.blue.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.info_outline, color: Colors.blue, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Format: day: time range (e.g., "saturday: 9:00 AM - 9:00 PM")',
                                  style: TextStyle(
                                    color: Colors.blue[700],
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Add Hours
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _hoursController,
                                label: 'Add Hours *',
                                hint: 'e.g., saturday: 9:00 AM - 9:00 PM',
                                validator: (value) {
                                  if (_hours.isEmpty) {
                                    return 'At least one operating hour is required';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton.icon(
                              onPressed: _addHour,
                              icon: const Icon(Icons.add),
                              label: const Text('Add'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFB16CEA),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Preset hours options
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildPresetHourChip('monday: 9:00 AM - 6:00 PM'),
                            _buildPresetHourChip('tuesday: 9:00 AM - 6:00 PM'),
                            _buildPresetHourChip('wednesday: 9:00 AM - 6:00 PM'),
                            _buildPresetHourChip('thursday: 9:00 AM - 6:00 PM'),
                            _buildPresetHourChip('friday: 9:00 AM - 6:00 PM'),
                            _buildPresetHourChip('saturday: 9:00 AM - 5:00 PM'),
                            _buildPresetHourChip('sunday: Closed'),
                          ],
                        ),
                        const SizedBox(height: 12),
                        
                        // Add All Preset Hours button
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _addAllPresetHours,
                            icon: const Icon(Icons.add_circle_outline),
                            label: const Text('Add All Preset Hours'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFB16CEA),
                              side: const BorderSide(color: Color(0xFFB16CEA)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Display Hours
                        if (_hours.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDarkMode ? Colors.grey[800] : Colors.grey[100],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Operating Hours:',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: isDarkMode ? Colors.white : Colors.black87,
                                      ),
                                    ),
                                    TextButton.icon(
                                      onPressed: _clearAllHours,
                                      icon: const Icon(Icons.clear_all, size: 16),
                                      label: const Text('Clear All'),
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.red,
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ..._hours.asMap().entries.map((entry) {
                                  final index = entry.key;
                                  final hour = entry.value;
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            hour,
                                            style: TextStyle(
                                              color: isDarkMode ? Colors.white70 : Colors.black87,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () => _removeHour(index),
                                          icon: const Icon(Icons.remove_circle, color: Colors.red),
                                          iconSize: 20,
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Media Section
                        _buildSectionHeader('Media', Icons.photo_library),
                        const SizedBox(height: 16),

                        // Avatar
                        _buildFilePicker(
                          label: 'Salon Avatar * (Required)',
                          selectedPath: _selectedAvatarPath,
                          onPick: _pickAvatar,
                          isMultiple: false,
                        ),
                        const SizedBox(height: 16),

                        // Gallery
                        _buildFilePicker(
                          label: 'Gallery Images',
                          selectedPaths: _selectedGalleryPaths,
                          onPick: _pickGalleryImages,
                          isMultiple: true,
                        ),
                        const SizedBox(height: 32),

                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _submitForm,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFB16CEA),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 4,
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'Create Salon',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Loading overlay
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: Color(0xFFB16CEA),
                      strokeWidth: 3,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Creating your salon...',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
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

  Widget _buildSectionHeader(String title, IconData icon) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Row(
      children: [
        Icon(
          icon,
          color: const Color(0xFFB16CEA),
          size: 24,
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      style: TextStyle(
        color: isDarkMode ? Colors.white : Colors.black87,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: TextStyle(
          color: isDarkMode ? Colors.white70 : Colors.black54,
        ),
        hintStyle: TextStyle(
          color: isDarkMode ? Colors.white38 : Colors.black38,
        ),
        filled: true,
        fillColor: isDarkMode ? Colors.grey[800] : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDarkMode ? Colors.grey[600]! : Colors.grey[300]!,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDarkMode ? Colors.grey[600]! : Colors.grey[300]!,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(0xFFB16CEA),
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  Widget _buildFilePicker({
    required String label,
    String? selectedPath,
    List<String>? selectedPaths,
    required VoidCallback onPick,
    required bool isMultiple,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
            if (label.contains('*')) ...[
              const SizedBox(width: 4),
              Text(
                '(Required)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.red,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDarkMode ? Colors.grey[800] : Colors.white,
            border: Border.all(
              color: isDarkMode ? Colors.grey[600]! : Colors.grey[300]!,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              if (isMultiple && selectedPaths != null && selectedPaths.isNotEmpty) ...[
                ...selectedPaths.map((path) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          path.split('/').last,
                          style: TextStyle(
                            color: isDarkMode ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            selectedPaths.remove(path);
                          });
                        },
                        icon: const Icon(Icons.remove_circle, color: Colors.red),
                        iconSize: 20,
                      ),
                    ],
                  ),
                )),
                const SizedBox(height: 12),
              ] else if (!isMultiple && selectedPath != null && selectedPath.isNotEmpty) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        selectedPath.split('/').last,
                        style: TextStyle(
                          color: isDarkMode ? Colors.white70 : Colors.black87,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _selectedAvatarPath = null;
                        });
                      },
                      icon: const Icon(Icons.remove_circle, color: Colors.red),
                      iconSize: 20,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              ElevatedButton.icon(
                onPressed: onPick,
                icon: const Icon(Icons.upload_file),
                label: Text(isMultiple ? 'Select Images' : 'Select File'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB16CEA),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPresetHourChip(String hour) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return ActionChip(
      label: Text(hour),
      onPressed: () {
        setState(() {
          _hoursController.text = hour;
          _addHour(); // Add the preset hour to the list
        });
      },
      backgroundColor: isDarkMode ? Colors.grey[800] : Colors.grey[200],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isDarkMode ? Colors.grey[600]! : Colors.grey[300]!,
        ),
      ),
      labelStyle: TextStyle(
        color: isDarkMode ? Colors.white : Colors.black87,
        fontWeight: FontWeight.bold,
      ),
    );
  }
} 