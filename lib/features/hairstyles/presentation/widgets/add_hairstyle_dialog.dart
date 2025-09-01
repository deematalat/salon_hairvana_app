import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../../domain/entities/hairstyle.dart';
import '../providers/hairstyle_provider.dart';
import '../../../salon_owner/presentation/providers/salon_owner_provider.dart';


class AddHairstyleDialog extends ConsumerStatefulWidget {
  final Hairstyle? hairstyle; // null for add, not null for edit

  const AddHairstyleDialog({super.key, this.hairstyle});

  @override
  ConsumerState<AddHairstyleDialog> createState() => _AddHairstyleDialogState();
}

class _AddHairstyleDialogState extends ConsumerState<AddHairstyleDialog> {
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

  @override
  void initState() {
    super.initState();
    if (widget.hairstyle != null) {
      _populateFormForEdit();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _tagController.dispose();
    super.dispose();
  }



  void _populateFormForEdit() {
    final hairstyle = widget.hairstyle!;
    _nameController.text = hairstyle.name;
    _descriptionController.text = hairstyle.description;
    _selectedGender = hairstyle.gender;
    _selectedLength = hairstyle.length;
    _selectedColor = hairstyle.color;
    _tags = List.from(hairstyle.tags);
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
    final selectedSalon = ref.read(selectedSalonProvider);
    final currentSalonId = selectedSalon?.id;
    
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
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(widget.hairstyle != null 
                ? 'Hairstyle updated successfully!' 
                : 'Hairstyle created successfully!'),
              backgroundColor: Colors.green,
            ),
          );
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
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    // Get screen dimensions for responsive design
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;
    final isLandscape = screenWidth > screenHeight;
    final isSmallScreen = screenWidth < 400;

    // Calculate responsive dimensions
    final maxDialogHeight = isTablet 
      ? screenHeight * 0.8 
      : isLandscape 
        ? screenHeight * 0.9 
        : isSmallScreen 
          ? screenHeight * 0.85 
          : screenHeight * 0.75;
    
    final maxDialogWidth = isTablet 
      ? screenWidth * 0.6 
      : isLandscape 
        ? screenWidth * 0.8 
        : screenWidth * 0.95;

    return Dialog(
      child: Container(
        constraints: BoxConstraints(
          maxHeight: maxDialogHeight,
          maxWidth: maxDialogWidth,
        ),
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(isTablet ? 24 : 20),
              decoration: const BoxDecoration(
                color: Color(0xFFB16CEA),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    widget.hairstyle != null ? Icons.edit : Icons.add,
                    color: Colors.white,
                    size: isTablet ? 28 : 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.hairstyle != null ? 'Edit Hairstyle' : 'Add New Hairstyle',
                      style: TextStyle(
                        fontSize: isTablet ? 22 : 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(
                      minWidth: isTablet ? 40 : 32,
                      minHeight: isTablet ? 40 : 32,
                    ),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: Container(
                color: isDarkMode ? const Color(0xFF1A1A1A) : Colors.white,
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(isTablet ? 24 : 20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Name field
                        TextFormField(
                          controller: _nameController,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a hairstyle name';
                            }
                            return null;
                          },
                          style: TextStyle(
                            color: isDarkMode ? Colors.white : Colors.black,
                            fontSize: isTablet ? 18 : 16,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Hairstyle Name',
                            labelStyle: TextStyle(
                              color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                            ),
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
                            filled: true,
                            fillColor: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[50],
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: isTablet ? 20 : 16,
                              vertical: isTablet ? 16 : 12,
                            ),
                          ),
                        ),
                        SizedBox(height: isTablet ? 24 : 20),
                        
                        // Gender and Length dropdowns
                        if (isLandscape && !isTablet)
                          // Stack vertically in mobile landscape
                          Column(
                            children: [
                              _buildGenderDropdown(isDarkMode, isTablet),
                              SizedBox(height: isTablet ? 24 : 20),
                              _buildLengthDropdown(isDarkMode, isTablet),
                            ],
                          )
                        else
                          // Side by side for tablet and mobile portrait
                          Row(
                            children: [
                              Expanded(child: _buildGenderDropdown(isDarkMode, isTablet)),
                              SizedBox(width: isTablet ? 20 : 16),
                              Expanded(child: _buildLengthDropdown(isDarkMode, isTablet)),
                            ],
                          ),
                        SizedBox(height: isTablet ? 24 : 20),
                        
                        // Color dropdown
                        _buildColorDropdown(isDarkMode, isTablet),
                        SizedBox(height: isTablet ? 24 : 20),
                        
                        // Description field
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: isTablet ? 4 : 3,
                          style: TextStyle(
                            color: isDarkMode ? Colors.white : Colors.black,
                            fontSize: isTablet ? 16 : 14,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Description',
                            labelStyle: TextStyle(
                              color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                            ),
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
                            filled: true,
                            fillColor: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[50],
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: isTablet ? 20 : 16,
                              vertical: isTablet ? 16 : 12,
                            ),
                          ),
                        ),
                        SizedBox(height: isTablet ? 24 : 20),
                        
                        // Tags section
                        Text(
                          'Tags',
                          style: TextStyle(
                            fontSize: isTablet ? 18 : 16,
                            fontWeight: FontWeight.bold,
                            color: isDarkMode ? Colors.white : Colors.black,
                          ),
                        ),
                        SizedBox(height: isTablet ? 12 : 8),
                        
                        // Tags input
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _tagController,
                                style: TextStyle(
                                  color: isDarkMode ? Colors.white : Colors.black,
                                  fontSize: isTablet ? 16 : 14,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Add a tag...',
                                  hintStyle: TextStyle(
                                    color: isDarkMode ? Colors.grey[500] : Colors.grey,
                                  ),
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
                                  filled: true,
                                  fillColor: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[50],
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: isTablet ? 20 : 16,
                                    vertical: isTablet ? 16 : 12,
                                  ),
                                ),
                                onSubmitted: (value) {
                                  if (value.trim().isNotEmpty) {
                                    setState(() {
                                      _tags.add(value.trim());
                                      _tagController.clear();
                                    });
                                  }
                                },
                              ),
                            ),
                            SizedBox(width: isTablet ? 16 : 12),
                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFB16CEA),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: IconButton(
                                onPressed: () {
                                  if (_tagController.text.trim().isNotEmpty) {
                                    setState(() {
                                      _tags.add(_tagController.text.trim());
                                      _tagController.clear();
                                    });
                                  }
                                },
                                icon: const Icon(Icons.add, color: Colors.white),
                                padding: EdgeInsets.all(isTablet ? 16 : 12),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: isTablet ? 16 : 12),
                        
                        // Tags display
                        if (_tags.isNotEmpty)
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
                                onDeleted: () {
                                  setState(() {
                                    _tags.remove(tag);
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        SizedBox(height: isTablet ? 24 : 20),
                        
                        // Image upload section
                        Row(
                          children: [
                            Text(
                              'Hairstyle Image',
                              style: TextStyle(
                                fontSize: isTablet ? 18 : 16,
                                fontWeight: FontWeight.bold,
                                color: isDarkMode ? Colors.white : Colors.black,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '*',
                              style: TextStyle(
                                fontSize: isTablet ? 18 : 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '(Required)',
                              style: TextStyle(
                                fontSize: isTablet ? 14 : 12,
                                color: Colors.red,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: isTablet ? 12 : 8),
                        
                        GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            height: isTablet ? 200 : 150,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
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
                                    borderRadius: BorderRadius.circular(12),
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
                                        size: isTablet ? 48 : 40,
                                        color: _selectedImage == null 
                                          ? Colors.red.withOpacity(0.7)
                                          : isDarkMode ? Colors.grey[600] : Colors.grey[400],
                                      ),
                                      SizedBox(height: isTablet ? 12 : 8),
                                      Text(
                                        'Tap to select image',
                                        style: TextStyle(
                                          fontSize: isTablet ? 16 : 14,
                                          color: _selectedImage == null 
                                            ? Colors.red.withOpacity(0.7)
                                            : isDarkMode ? Colors.grey[500] : Colors.grey[600],
                                        ),
                                      ),
                                      if (_selectedImage == null) ...[
                                        SizedBox(height: isTablet ? 8 : 6),
                                        Text(
                                          'Image is required',
                                          style: TextStyle(
                                            fontSize: isTablet ? 12 : 10,
                                            color: Colors.red.withOpacity(0.7),
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                          ),
                        ),
                        SizedBox(height: isTablet ? 24 : 20),
                        
                        // Action buttons
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isDarkMode ? Colors.grey[700] : Colors.grey[300],
                                  foregroundColor: isDarkMode ? Colors.white : Colors.black,
                                  padding: EdgeInsets.symmetric(
                                    vertical: isTablet ? 16 : 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  'Cancel',
                                  style: TextStyle(
                                    fontSize: isTablet ? 16 : 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: isTablet ? 20 : 16),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: (_isLoading || _selectedImage == null) ? null : _saveHairstyle,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _selectedImage == null 
                                    ? Colors.grey.withOpacity(0.3)
                                    : const Color(0xFFB16CEA),
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(
                                    vertical: isTablet ? 16 : 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: _isLoading
                                    ? SizedBox(
                                        height: isTablet ? 24 : 20,
                                        width: isTablet ? 24 : 20,
                                        child: const CircularProgressIndicator(
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        _selectedImage == null 
                                          ? 'Select Image First'
                                          : (widget.hairstyle != null ? 'Update' : 'Create'),
                                        style: TextStyle(
                                          fontSize: isTablet ? 16 : 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderDropdown(bool isDarkMode, bool isTablet) {
    return DropdownButtonFormField<String>(
      value: _selectedGender,
      decoration: InputDecoration(
        labelText: 'Gender *',
        labelStyle: TextStyle(
          color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
        ),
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
        filled: true,
        fillColor: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[50],
        contentPadding: EdgeInsets.symmetric(
          horizontal: isTablet ? 20 : 16,
          vertical: isTablet ? 16 : 12,
        ),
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

  Widget _buildLengthDropdown(bool isDarkMode, bool isTablet) {
    return DropdownButtonFormField<String>(
      value: _selectedLength,
      decoration: InputDecoration(
        labelText: 'Length *',
        labelStyle: TextStyle(
          color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
        ),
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
        filled: true,
        fillColor: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[50],
        contentPadding: EdgeInsets.symmetric(
          horizontal: isTablet ? 20 : 16,
          vertical: isTablet ? 16 : 12,
        ),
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

  Widget _buildColorDropdown(bool isDarkMode, bool isTablet) {
    return DropdownButtonFormField<String>(
      value: _selectedColor,
      decoration: InputDecoration(
        labelText: 'Color *',
        labelStyle: TextStyle(
          color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
        ),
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
        filled: true,
        fillColor: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[50],
        contentPadding: EdgeInsets.symmetric(
          horizontal: isTablet ? 20 : 16,
          vertical: isTablet ? 16 : 12,
        ),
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