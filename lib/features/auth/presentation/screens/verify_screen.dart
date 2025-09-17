import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/file_upload_box.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../providers/auth_provider.dart';
import '../../../mainnav/mainnav_screen.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../salon_owner/presentation/screens/salon_selection_screen.dart';
import '../../../salon_owner/presentation/providers/salon_owner_provider.dart';
import 'sign_in_screen.dart';

class VerifyScreen extends ConsumerStatefulWidget {
  final bool isPendingApproval;
  
  const VerifyScreen({Key? key, this.isPendingApproval = false}) : super(key: key);

  @override
  ConsumerState<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends ConsumerState<VerifyScreen> {
  bool _isUploading = false;
  bool _isPickingFile = false;
  String? _commercialRegistrationFile;
  String? _certificateFile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authProvider);
    
    // Show loading indicator
    if (authState.isLoading) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Verify Salon', style: TextStyle(color: theme.textTheme.titleLarge?.color)),
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.iconTheme.color),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.isPendingApproval 
                  ? 'Complete Account Verification'
                  : 'Upload Required Documents',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.textTheme.headlineSmall?.color,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.isPendingApproval
                  ? 'Your account is pending approval. Please upload the required documents to complete verification and activate your account.'
                  : 'Please upload the following required documents to verify your salon:',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
              ),
            ),
            const SizedBox(height: 24),
            
            // Commercial Registration
            _buildDocumentSection(
              theme,
              'Commercial Registration',
              'Upload your salon commercial registration document',
              Icons.business,
              true,
            ),
            
            const SizedBox(height: 16),
            
            // Certificate
            _buildDocumentSection(
              theme,
              'Certificate',
              'Upload your salon certificate or license',
              Icons.verified,
              false,
            ),
            
            const SizedBox(height: 16),
            

            
            const SizedBox(height: 32),
            
            // Show error message if any
            if (authState.error != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  authState.error!,
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontSize: 14,
                  ),
                ),
              ),
            
            GradientButton(
              text: _isUploading ? 'Uploading...' : 'Submit for Verification',
              onPressed: () => _submitForVerification(),
              isEnabled: !_isUploading,
            ),
            
            const SizedBox(height: 16),
            
            Text(
              widget.isPendingApproval
                  ? 'Note: Your account will be activated within 1-3 business days after document verification. You\'ll receive an email notification once approved.'
                  : 'Note: Verification typically takes 1-3 business days. You\'ll receive an email notification once your salon is verified.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  

  Widget _buildDocumentSection(
    ThemeData theme,
    String title,
    String description,
    IconData icon,
    bool isCommercialRegistration,
  ) {
    final currentFile = isCommercialRegistration ? _commercialRegistrationFile : _certificateFile;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: theme.colorScheme.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.textTheme.titleMedium?.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 12),
          
          // Show selected file if any
          if (currentFile != null)
            Container(
              padding: const EdgeInsets.all(8),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: theme.colorScheme.primary.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.file_present, color: theme.colorScheme.primary, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentFile.split('/').last,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'File selected • ${currentFile.split('.').last.toUpperCase()}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.primary.withOpacity(0.7),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: theme.colorScheme.primary, size: 16),
                    onPressed: () {
                      setState(() {
                        if (isCommercialRegistration) {
                          _commercialRegistrationFile = null;
                        } else {
                          _certificateFile = null;
                        }
                      });
                    },
                  ),
                ],
              ),
            ),
          
          FileUploadBox(
            onFileSelected: (filePath) {
              setState(() {
                _isPickingFile = false;
                if (isCommercialRegistration) {
                  _commercialRegistrationFile = filePath;
                } else {
                  _certificateFile = filePath;
                }
              });
            },
            onFileRemoved: (filePath) {
              setState(() {
                if (isCommercialRegistration) {
                  _commercialRegistrationFile = null;
                } else {
                  _certificateFile = null;
                }
              });
            },
            onTap: _isPickingFile ? null : () {
              setState(() {
                _isPickingFile = true;
              });
            },
          ),
        ],
      ),
    );
  }

  Future<void> _submitForVerification() async {
    // Clear any previous errors
    ref.read(authProvider.notifier).clearError();
    // Ensure we have a valid token before attempting upload
    final token = await SecureStorageService.instance.getToken();
    if (token == null || token.isEmpty) {
      // Try to restore auth silently
      final restored = await ref.read(authProvider.notifier).checkAndRestoreAuth();
      final tokenAfter = await SecureStorageService.instance.getToken();
      if (!restored || tokenAfter == null || tokenAfter.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Session expired. Please sign in again to upload documents.'),
              backgroundColor: Colors.red,
            ),
          );
          // Go to sign-in to obtain a token instead of popping to an empty route stack
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const SignInScreen()),
            (route) => false,
          );
        }
        return;
      }
    }
    
    // Check if both required files are uploaded
    if (_commercialRegistrationFile == null || _certificateFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload both commercial registration and certificate documents'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    // Validate file extensions
    final commercialExt = _commercialRegistrationFile!.split('.').last.toLowerCase();
    final certificateExt = _certificateFile!.split('.').last.toLowerCase();
    final allowedExtensions = ['pdf', 'jpg', 'jpeg', 'png'];
    
    if (!allowedExtensions.contains(commercialExt)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Commercial registration file must be PDF, JPG, or PNG format. Current: $commercialExt'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    if (!allowedExtensions.contains(certificateExt)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Certificate file must be PDF, JPG, or PNG format. Current: $certificateExt'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    setState(() {
      _isUploading = true;
    });
    
    try {
      // Submit for verification with both files
      // Order: commercial_registration first, certificate second
      final success = await ref.read(authProvider.notifier).verifySalon([
        _commercialRegistrationFile!,
        _certificateFile!,
      ]);
      
      if (success) {
        // Show success message and navigate
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isPendingApproval
                  ? 'Documents submitted successfully! Your account will be activated once approved.'
                  : 'Documents submitted successfully! We\'ll review and get back to you soon.'
            ),
            backgroundColor: Colors.green,
          ),
        );
        
        // Follow the same salon-aware flow as sign-in
        // Try to restore the user's last selected salon
        final lastSelectedSalonId = await SecureStorageService.instance.getLastSelectedSalonId();
        
        if (lastSelectedSalonId != null) {
          // User has a previously selected salon, try to restore it
          await ref.read(salonOwnerProvider.notifier).loadOwnerSalons();
          
          // Wait a moment for the salon data to load
          await Future.delayed(const Duration(milliseconds: 500));
          
          final salonOwnerState = ref.read(salonOwnerProvider);
          
          // Try to find and select the last selected salon
          if (salonOwnerState.salonOwner?.salons.isNotEmpty == true) {
            final lastSalon = salonOwnerState.salonOwner!.salons.firstWhere(
              (salon) => salon.id == lastSelectedSalonId,
              orElse: () => salonOwnerState.salonOwner!.salons.first,
            );
            
            // Select the salon and go directly to main app
            await ref.read(salonOwnerProvider.notifier).selectSalon(lastSalon);
            
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const MainNavScreen()),
            );
            return;
          }
        }
        
        // If no last selected salon or it doesn't exist, load salons and check
        await ref.read(salonOwnerProvider.notifier).loadOwnerSalons();
        
        // Wait a moment for the salon data to load
        await Future.delayed(const Duration(milliseconds: 500));
        
        final salonOwnerState = ref.read(salonOwnerProvider);
        
        if (salonOwnerState.salonOwner?.salons.isNotEmpty == true) {
          // User has salons, select the first one and go to main app
          final firstSalon = salonOwnerState.salonOwner!.salons.first;
          await ref.read(salonOwnerProvider.notifier).selectSalon(firstSalon);
          
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const MainNavScreen()),
          );
        } else {
          // User has no salons, show salon selection screen to create first salon
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const SalonSelectionScreen()),
          );
        }
      }
    } catch (e) {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Upload failed: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }
} 