import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/salon_owner_provider.dart';
import '../../../../core/models/shared_models.dart';
import '../screens/create_salon_screen.dart';
import '../../../mainnav/mainnav_screen.dart';

class SalonSelectorDialog extends ConsumerWidget {
  final VoidCallback? onSalonSelected;

  const SalonSelectorDialog({
    Key? key,
    this.onSalonSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salonOwnerState = ref.watch(salonOwnerProvider);
    final salons = salonOwnerState.salonOwner?.salons ?? [];
    final selectedSalon = salonOwnerState.selectedSalon;
    final hasMultipleSalons = salons.length > 1;

    if (!hasMultipleSalons) {
      return const SizedBox.shrink();
    }

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400, maxHeight: 500),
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
                  const Icon(Icons.business, color: Colors.white, size: 24),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Switch Salon',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            
            // Salon List
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.all(16),
                itemCount: salons.length,
                itemBuilder: (context, index) {
                  final salon = salons[index];
                  final isSelected = selectedSalon?.id == salon.id;
                  
                  return _buildSalonItem(
                    context,
                    ref,
                    salon,
                    isSelected,
                    onSalonSelected,
                  );
                },
              ),
            ),
            
            // Add New Salon Button
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    // Navigate to create salon screen using proper route
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const CreateSalonScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_business, size: 20),
                  label: const Text('Add New Salon'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFB16CEA),
                    side: const BorderSide(color: Color(0xFFB16CEA)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSalonItem(
    BuildContext context,
    WidgetRef ref,
    Salon salon,
    bool isSelected,
    VoidCallback? onSalonSelected,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFB16CEA).withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: isSelected 
            ? Border.all(color: const Color(0xFFB16CEA), width: 2)
            : Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: const Color(0xFFB16CEA),
          backgroundImage: salon.avatar != null ? CachedNetworkImageProvider(salon.avatar!) : null,
          onBackgroundImageError: salon.avatar != null ? (exception, stackTrace) {
            // Silently handle image loading errors to prevent ErrorBoundary from catching them
            // Avatar loading failed
          } : null,
          child: salon.avatar == null
              ? Text(
                  salon.name.isNotEmpty ? salon.name[0].toUpperCase() : 'S',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                )
              : null,
        ),
        title: Text(
          salon.name,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? const Color(0xFFB16CEA) : Colors.black87,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              salon.location ?? '',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: _getStatusColor(salon.status),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                salon.status,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        trailing: isSelected
            ? const Icon(
                Icons.check_circle,
                color: Color(0xFFB16CEA),
                size: 24,
              )
            : const Icon(
                Icons.arrow_forward_ios,
                color: Colors.grey,
                size: 16,
              ),
        onTap: () async {
          if (!isSelected) {
            // Show loading indicator
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (BuildContext context) {
                return const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFB16CEA)),
                  ),
                );
              },
            );

            try {
              // Switch salon and trigger data refresh
              await ref.read(salonOwnerProvider.notifier).selectSalon(salon);
              
              // Wait a moment for data refresh to complete
              await Future.delayed(const Duration(milliseconds: 1000));
              
              // Close loading dialog
              Navigator.of(context).pop();
              
              // Close salon selector dialog
              Navigator.of(context).pop();
              
              if (onSalonSelected != null) {
                onSalonSelected!();
              }
            } catch (e) {
              // Handle error silently in production
              // Close loading dialog
              Navigator.of(context).pop();
              
              // Show error message
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error switching salon: $e'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          } else {
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'inactive':
        return Colors.grey;
      case 'suspended':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
} 