import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../../domain/entities/hairstyle.dart';
import '../providers/hairstyle_provider.dart';
import '../../../salon_owner/presentation/providers/salon_owner_provider.dart';

class AddHairstyleScreen extends ConsumerStatefulWidget {
  final Hairstyle? hairstyle; // null for add, not null for edit

  const AddHairstyleScreen({super.key, this.hairstyle});

  @override
  ConsumerState<AddHairstyleScreen> createState() => _AddHairstyleScreenState();
}

class _AddHairstyleScreenState extends ConsumerState<AddHairstyleScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _tagController = TextEditingController();
  
  String _selectedGender = 'male';
  String _selectedLength = 'short';
  String _selectedColor = 'brown';
  List<String> _tags = [];
  File? _selectedImage;
  bool _isLoading = false;

  final List<String> _genderOptions = ['male', 'female', 'unisex'];
  final List<String> _lengthOptions = ['short', 'medium', 'long'];
  final List<String> _colorOptions = [
    'brown', 'black', 'blonde', 'red', 'gray', 'white', 'other'
  ];

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    
    try {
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

      if (widget.hairstyle != null) {
        _populateFormForEdit();
      }

      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          _animationController.forward();
        } catch (e) {
          print('Error starting animation: $e');
        }
      });
    } catch (e) {
      print('Error in AddHairstyleScreen initState: $e');
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  void _populateFormForEdit() {
    try {
      final hairstyle = widget.hairstyle!;
      _nameController.text = hairstyle.name ?? '';
      _descriptionController.text = hairstyle.description ?? '';
      _selectedGender = hairstyle.gender ?? 'male';
      _selectedLength = hairstyle.length ?? 'short';
      _selectedColor = hairstyle.color ?? 'brown';
      _tags = List.from(hairstyle.tags ?? []);
    } catch (e) {
      print('Error populating form for edit: $e');
      // Set default values if there's an error
      _nameController.text = '';
      _descriptionController.text = '';
      _selectedGender = 'male';
      _selectedLength = 'short';
      _selectedColor = 'brown';
      _tags = [];
    }
  }

  Future<void> _pickImage() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = File(result.files.first.path!);
        setState(() {
          _selectedImage = file;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  void _addTag() {
    final tag = _tagController.text.trim();
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() {
        _tags.add(tag);
        _tagController.clear();
      });
    }
  }

  void _removeTag(String tag) {
    setState(() {
      _tags.remove(tag);
    });
  }

  Future<void> _saveHairstyle() async {
    if (!_formKey.currentState!.validate()) return;
    
    // Validate image is selected
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an image for the hairstyle'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    // Get the current selected salon ID at the time of saving
    String? currentSalonId;
    try {
      final selectedSalon = ref.read(selectedSalonProvider);
      currentSalonId = selectedSalon?.id;
    } catch (e) {
      print('Error reading selected salon: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error accessing salon information')),
      );
      return;
    }
    
    if (currentSalonId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No salon selected')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final hairstyleData = {
        'name': _nameController.text.trim(),
        'gender': _selectedGender,
        'length': _selectedLength,
        'color': _selectedColor,
        'tags': _tags,
        'description': _descriptionController.text.trim(),
        'salon_id': currentSalonId,
        'image': _selectedImage, // Image is now required
      };

      bool success;
      
      if (widget.hairstyle != null) {
        // Update existing hairstyle
        success = await ref.read(hairstyleProvider.notifier).updateHairstyle(
          widget.hairstyle!.id,
          hairstyleData,
        );
      } else {
        // Create new hairstyle
        success = await ref.read(hairstyleProvider.notifier).createHairstyle(hairstyleData);
      }

      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.hairstyle != null 
                      ? 'Hairstyle "${_nameController.text.trim()}" updated successfully!'
                      : 'Hairstyle "${_nameController.text.trim()}" created successfully!',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_selectedGender.capitalize()} • ${_selectedLength.capitalize()} • ${_selectedColor.capitalize()}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
              action: SnackBarAction(
                label: 'Continue',
                textColor: Colors.white,
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ),
          );
          
          // Navigate back after a short delay
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) {
              Navigator.of(context).pop();
            }
          });
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(widget.hairstyle != null 
                ? 'Failed to update hairstyle'
                : 'Failed to create hairstyle'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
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
    try {
      final isDarkMode = Theme.of(context).brightness == Brightness.dark;
      final isTablet = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF0A0A0A) : const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(
          widget.hairstyle != null ? 'Edit Hairstyle' : 'Add New Hairstyle',
          style: const TextStyle(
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
        actions: [
          if (!_isLoading)
            TextButton(
              onPressed: _selectedImage != null ? _saveHairstyle : null,
              child: Text(
                _selectedImage == null ? 'Select Image First' : 'Save',
                style: TextStyle(
                  color: _selectedImage == null ? Colors.white70 : Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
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
                                widget.hairstyle != null ? Icons.edit : Icons.content_cut,
                                size: 48,
                                color: Colors.white.withOpacity(0.9),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                widget.hairstyle != null ? 'Edit Hairstyle' : 'Create New Hairstyle',
                                style: TextStyle(
                                  fontSize: isTablet ? 28 : 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                widget.hairstyle != null 
                                  ? 'Update your hairstyle details'
                                  : 'Add a new hairstyle to your collection',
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

                        // Hairstyle Image Section
                        _buildSectionHeader('Hairstyle Image', Icons.photo_camera),
                        const SizedBox(height: 16),

                        GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            height: 200,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[100],
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _selectedImage == null 
                                  ? Colors.red.withOpacity(0.5)
                                  : isDarkMode ? Colors.grey[600]! : Colors.grey[300]!,
                                width: _selectedImage == null ? 2 : 1,
                                style: BorderStyle.solid,
                              ),
                            ),
                            child: _selectedImage != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: Image.file(
                                      _selectedImage!,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.add_photo_alternate,
                                        size: 60,
                                        color: _selectedImage == null 
                                          ? Colors.red.withOpacity(0.7)
                                          : isDarkMode ? Colors.grey[600] : Colors.grey[400],
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'Tap to select hairstyle image',
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: _selectedImage == null 
                                            ? Colors.red.withOpacity(0.7)
                                            : isDarkMode ? Colors.grey[500] : Colors.grey[600],
                                        ),
                                      ),
                                      if (_selectedImage == null) ...[
                                        const SizedBox(height: 8),
                                        Text(
                                          'Image is required',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.red.withOpacity(0.7),
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Basic Information Section
                        _buildSectionHeader('Basic Information', Icons.info_outline),
                        const SizedBox(height: 16),

                        // Name field
                        _buildTextField(
                          controller: _nameController,
                          label: 'Hairstyle Name *',
                          hint: 'Enter hairstyle name',
                          icon: Icons.content_cut,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a hairstyle name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Gender and Length dropdowns
                        Row(
                          children: [
                            Expanded(child: _buildGenderDropdown()),
                            const SizedBox(width: 16),
                            Expanded(child: _buildLengthDropdown()),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Color dropdown
                        _buildColorDropdown(),
                        const SizedBox(height: 16),

                        // Description field
                        _buildTextField(
                          controller: _descriptionController,
                          label: 'Description',
                          hint: 'Describe the hairstyle',
                          icon: Icons.description,
                          maxLines: 3,
                        ),
                        const SizedBox(height: 24),

                        // Tags Section
                        _buildSectionHeader('Tags', Icons.label),
                        const SizedBox(height: 16),

                        // Tags input
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _tagController,
                                label: 'Add Tag',
                                hint: 'Enter a tag...',
                                icon: Icons.add,
                                onFieldSubmitted: (value) {
                                  if (value.trim().isNotEmpty) {
                                    setState(() {
                                      _tags.add(value.trim());
                                      _tagController.clear();
                                    });
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFB16CEA),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: IconButton(
                                onPressed: _addTag,
                                icon: const Icon(Icons.add, color: Colors.white),
                                padding: const EdgeInsets.all(16),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Tags display
                        if (_tags.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDarkMode ? Colors.grey[800] : Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Current Tags:',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: isDarkMode ? Colors.white70 : Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: _tags.map((tag) {
                                    return Chip(
                                      label: Text(
                                        tag,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                      backgroundColor: const Color(0xFFB16CEA),
                                      deleteIcon: const Icon(
                                        Icons.close,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                      onDeleted: () => _removeTag(tag),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 32),

                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: (_isLoading || _selectedImage == null) ? null : _saveHairstyle,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _selectedImage == null 
                                ? Colors.grey.withOpacity(0.3)
                                : const Color(0xFFB16CEA),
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
                                : Text(
                                    _selectedImage == null 
                                      ? 'Select Image First'
                                      : (widget.hairstyle != null ? 'Update Hairstyle' : 'Create Hairstyle'),
                                    style: const TextStyle(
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
                      'Saving hairstyle...',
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
    } catch (e) {
      // If there's an error in the build method, show error screen
      print('Error in AddHairstyleScreen build: $e');
      return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.background,
        appBar: AppBar(
          title: const Text('Error'),
          backgroundColor: Colors.red,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red[400],
              ),
              const SizedBox(height: 24),
              Text(
                'Error loading hairstyle form',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.red[400],
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  'Something went wrong while loading the hairstyle form. Please try again.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      );
    }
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
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
    void Function(String)? onFieldSubmitted,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      onFieldSubmitted: onFieldSubmitted,
      style: TextStyle(
        color: isDarkMode ? Colors.white : Colors.black87,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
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

  Widget _buildGenderDropdown() {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return DropdownButtonFormField<String>(
      value: _selectedGender,
      decoration: InputDecoration(
        labelText: 'Gender *',
        labelStyle: TextStyle(
          color: isDarkMode ? Colors.white70 : Colors.black54,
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      items: _genderOptions.map((gender) {
        return DropdownMenuItem(
          value: gender,
          child: Text(gender.capitalize()),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedGender = value!;
        });
      },
    );
  }

  Widget _buildLengthDropdown() {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return DropdownButtonFormField<String>(
      value: _selectedLength,
      decoration: InputDecoration(
        labelText: 'Length *',
        labelStyle: TextStyle(
          color: isDarkMode ? Colors.white70 : Colors.black54,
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      items: _lengthOptions.map((length) {
        return DropdownMenuItem(
          value: length,
          child: Text(length.capitalize()),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedLength = value!;
        });
      },
    );
  }

  Widget _buildColorDropdown() {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return DropdownButtonFormField<String>(
      value: _selectedColor,
      decoration: InputDecoration(
        labelText: 'Color *',
        labelStyle: TextStyle(
          color: isDarkMode ? Colors.white70 : Colors.black54,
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      items: _colorOptions.map((color) {
        return DropdownMenuItem(
          value: color,
          child: Text(color.capitalize()),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedColor = value!;
        });
      },
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
