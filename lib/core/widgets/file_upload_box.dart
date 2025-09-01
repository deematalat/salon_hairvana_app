import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';

class FileUploadBox extends StatelessWidget {
  final String? label;
  final String? description;
  final VoidCallback? onTap;
  final Function(String)? onFileSelected;
  final Function(String)? onFileRemoved;

  const FileUploadBox({
    Key? key,
    this.label,
    this.description,
    this.onTap,
    this.onFileSelected,
    this.onFileRemoved,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () {
        // Real file picker implementation
        _pickFile(context);
      },
      child: DottedBorder(
        borderType: BorderType.RRect,
        radius: const Radius.circular(12),
        dashPattern: [8, 4],
        color: Colors.purple,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            children: [
              Icon(Icons.cloud_upload, size: 40, color: Colors.purple),
              const SizedBox(height: 8),
              Text(
                label ?? 'Click to upload or drag and drop',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              Text(
                description ?? 'PDF, JPG, PNG (max 5MB)',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickFile(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        allowMultiple: false,
        withData: false, // We only need the file path
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.path != null) {
          // Check file size (5MB limit)
          if (file.size > 5 * 1024 * 1024) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('File size must be less than 5MB'),
                  backgroundColor: Colors.red,
                ),
              );
            }
            return;
          }
          
          onFileSelected?.call(file.path!);
        }
      }
    } catch (e) {
      // Show error message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking file: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
} 