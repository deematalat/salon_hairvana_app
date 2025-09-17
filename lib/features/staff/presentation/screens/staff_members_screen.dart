import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/staff_provider.dart';
import '../widgets/staff_member_card.dart';
import 'add_staff_screen.dart';
import '../widgets/edit_staff_dialog.dart';
import '../widgets/staff_statistics_card.dart';
import '../../../salon_owner/presentation/providers/salon_owner_provider.dart';
import '../../../../core/models/shared_models.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/exceptions/subscription_limit_exception.dart';
import '../../domain/entities/staff_member.dart';
import '../../../subscriptions/presentation/widgets/subscription_limit_error_dialog.dart';

class StaffMembersScreen extends ConsumerStatefulWidget {
  const StaffMembersScreen({super.key});

  @override
  ConsumerState<StaffMembersScreen> createState() => _StaffMembersScreenState();
}

class _StaffMembersScreenState extends ConsumerState<StaffMembersScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  bool _hasShownError = false;
  bool _hasShownSuccess = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Logger.info('🚀 Staff Screen Initializing...');
      _animationController.forward();
      // Load data when screen is initialized (lazy loading)
      _onScreenOpened();
      Logger.info('✅ Staff Screen Initialized (lazy loading enabled)');
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadStaffData() async {
    final selectedSalon = ref.read(selectedSalonProvider);
    Logger.info('🔄 Loading staff data...');
    Logger.info('🏢 Selected salon: ${selectedSalon?.name ?? 'None'} (ID: ${selectedSalon?.id ?? 'None'})');
    
    try {
      if (selectedSalon != null) {
        Logger.info('🎯 Loading staff for specific salon: ${selectedSalon.id}');
        await ref.read(staffNotifierProvider.notifier).loadStaffData(salonId: selectedSalon.id);
        Logger.info('✅ Staff data loaded for salon: ${selectedSalon.name}');
      } else {
        Logger.info('🌍 Loading all staff (no salon selected)');
        // If no salon is selected, load all staff (fallback)
        await ref.read(staffNotifierProvider.notifier).loadStaffData();
        Logger.info('✅ All staff data loaded');
      }
    } catch (e) {
      Logger.error('❌ Error loading staff data: $e');
    }
  }

  // Method to load data when screen is actually opened
  void _onScreenOpened() {
    final staffState = ref.read(staffNotifierProvider);
    // Only load if we don't have data yet or if salon changed
    final selectedSalon = ref.read(selectedSalonProvider);
    if (staffState.staffMembers.isEmpty || staffState.currentSalonId != selectedSalon?.id) {
      Logger.info('📞 Loading staff data on screen open...');
      _loadStaffData();
    } else {
      Logger.info('📊 Staff data already loaded, skipping API call');
    }
  }

  void _showAddStaffScreen() {
    final selectedSalon = ref.read(selectedSalonProvider);
    if (selectedSalon == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a salon first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddStaffScreen(
          salonId: selectedSalon.id,
          salonName: selectedSalon.name,
        ),
      ),
    ).then((result) {
      // Reload staff data when returning from add staff screen
      if (result == true) {
        _loadStaffData();
      }
    });
  }

  void _showStaffDetails(StaffMember staffMember) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xFFB16CEA),
              child: Text(
                staffMember.name.isNotEmpty ? staffMember.name.toString()[0].toUpperCase() : '?',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                staffMember.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Email', staffMember.email),
            _buildDetailRow('Phone', staffMember.phone),
            _buildDetailRow('Role', staffMember.role),
            _buildDetailRow('Status', staffMember.status),
            _buildDetailRow('Experience', '${staffMember.experienceYears} years'),
            _buildDetailRow('Commission Rate', '${staffMember.commissionRate}%'),
            if (staffMember.hourlyRate != null)
              _buildDetailRow('Hourly Rate', '\$${staffMember.hourlyRate!.toStringAsFixed(2)}'),
            if (staffMember.bio != null && staffMember.bio!.isNotEmpty)
              _buildDetailRow('Bio', staffMember.bio!),
            if (staffMember.specializations.isNotEmpty)
              _buildDetailRow('Specializations', staffMember.specializations.join(', ')),
            if (staffMember.salon != null)
              _buildDetailRow('Salon', staffMember.salon!.name),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              _showEditStaffDialog(staffMember);
            },
            icon: const Icon(Icons.edit, size: 16),
            label: const Text('Edit'),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFB16CEA)),
          ),
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              _showDeleteConfirmation(staffMember);
            },
            icon: const Icon(Icons.delete, size: 16),
            label: const Text('Delete'),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditStaffDialog(StaffMember staffMember) {
    showDialog(
      context: context,
      builder: (context) => EditStaffDialog(
        staffMember: staffMember,
        onStaffUpdated: () {
          _loadStaffData();
        },
      ),
    );
  }

  void _showDeleteConfirmation(StaffMember staffMember) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.delete, color: Colors.red),
            const SizedBox(width: 8),
            Expanded(
              child: const Text(
                'Delete Stylist',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to delete ${staffMember.name}? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              _showEditStaffDialog(staffMember);
            },
            icon: const Icon(Icons.edit, size: 16),
            label: const Text('Edit'),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFB16CEA)),
          ),
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              _deleteStaffMember(staffMember);
            },
            icon: const Icon(Icons.delete, size: 16),
            label: const Text('Delete'),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteStaffMember(StaffMember staffMember) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.warning, color: Colors.red),
            const SizedBox(width: 8),
            Expanded(
              child: const Text(
                'Delete Stylist',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to delete ${staffMember.name}? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(staffNotifierProvider.notifier).deleteStaffMember(staffMember.id);
        // Success will be handled by the provider state
      } catch (e) {
        // Error will be handled by the main screen's error listener
        Logger.error('Error deleting staff member: $e');
      }
    }
  }

  void _showEnhancedSnackBar(BuildContext context, String message, IconData icon, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final staffState = ref.watch(staffNotifierProvider);
    final staffMembers = staffState.staffMembers;
    final isLoading = staffState.isLoading;
    final isCreating = staffState.isCreating;
    final isUpdating = staffState.isUpdating;
    final isDeleting = staffState.isDeleting;
    final error = staffState.error;
    final successMessage = staffState.successMessage;
    final subscriptionLimitError = staffState.subscriptionLimitError;
    final selectedSalon = ref.watch(selectedSalonProvider);

    // Staff data is loaded in initState to prevent infinite loops
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    // Debug logging
    Logger.info('🔍 Staff Screen Debug:');
    Logger.info('📊 Staff Members Count: ${staffMembers.length}');
    Logger.info('⏳ Is Loading: $isLoading');
    Logger.info('❌ Error: $error');
    Logger.info('🏢 Selected Salon: ${selectedSalon?.name ?? 'None'} (ID: ${selectedSalon?.id ?? 'None'})');
    
    // Log each staff member for debugging
    for (int i = 0; i < staffMembers.length; i++) {
      Logger.info('👤 Staff ${i + 1}: ${staffMembers[i].name} (${staffMembers[i].role})');
    }

    // Listen for salon changes and refresh data
    ref.listen<Salon?>(selectedSalonProvider, (Salon? previous, Salon? next) {
      Logger.info('🔄 SALON CHANGE LISTENER TRIGGERED');
      Logger.info('Previous salon: ${previous?.name ?? 'None'} (${previous?.id ?? 'None'})');
      Logger.info('New salon: ${next?.name ?? 'None'} (${next?.id ?? 'None'})');
      Logger.info('Salon changed: ${previous?.id != next?.id}');
      
      if (previous?.id != next?.id) {
        Logger.info('🔄 Selected salon changed: ${next?.name ?? 'None'} (ID: ${next?.id ?? 'None'})');
        Logger.info('🔄 Triggering staff data reload...');
        _loadStaffData();
      } else {
        Logger.info('🔄 No salon change detected');
      }
    });

    // Show success/error messages
    if (successMessage != null && !_hasShownSuccess) {
      Future.microtask(() {
        _hasShownSuccess = true;
        _showEnhancedSnackBar(
          context,
          successMessage,
          Icons.check_circle,
          Colors.green,
        );
        // Clear the success message after showing
        Future.delayed(const Duration(seconds: 3), () {
          ref.read(staffNotifierProvider.notifier).clearSuccessMessage();
          _hasShownSuccess = false;
        });
      });
    }

    if (error != null && !_hasShownError) {
      Future.microtask(() {
        _hasShownError = true;
        _showEnhancedSnackBar(
          context,
          error,
          Icons.error_outline,
          Colors.red,
        );
        // Auto-clear error after showing
        Future.delayed(const Duration(seconds: 4), () {
          if (mounted) {
            ref.read(staffNotifierProvider.notifier).clearError();
            _hasShownError = false;
          }
        });
      });
    }

    // Show subscription limit error dialog
    if (subscriptionLimitError != null) {
      Future.microtask(() {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => SubscriptionLimitErrorDialog(
            exception: subscriptionLimitError,
          ),
        );
        // Clear the subscription limit error after showing
        ref.read(staffNotifierProvider.notifier).clearSubscriptionLimitError();
      });
    }

    // Reset flags when state changes
    if (staffState.error == null) {
      _hasShownError = false;
    }
    if (staffState.successMessage == null) {
      _hasShownSuccess = false;
    }

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Stylists', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            if (selectedSalon != null)
              Text(
                '${selectedSalon.name} • ${staffMembers.length} stylists',
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              )
            else
              Text(
                'All Salons • ${staffMembers.length} stylists',
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
          ],
        ),
        backgroundColor: const Color(0xFFB16CEA),
        elevation: 0,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Stack(
            children: [
              RefreshIndicator(
                onRefresh: _loadStaffData,
                child: CustomScrollView(
                  slivers: [
                    // Removed Stylist Analytics from this screen per request
                    
                    // Creating Staff State
                    if (isCreating)
                      SliverToBoxAdapter(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFB16CEA).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFFB16CEA).withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    const Color(0xFFB16CEA),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Creating New Staff Member',
                                      style: TextStyle(
                                        fontSize: isTablet ? 16 : 14,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFFB16CEA),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Please wait while we create the new staff member...',
                                      style: TextStyle(
                                        fontSize: isTablet ? 14 : 12,
                                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Updating Staff State
                    if (isUpdating)
                      SliverToBoxAdapter(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.blue.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.blue,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Updating Staff Member',
                                      style: TextStyle(
                                        fontSize: isTablet ? 16 : 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.blue,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Please wait while we update the staff member...',
                                      style: TextStyle(
                                        fontSize: isTablet ? 14 : 12,
                                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Deleting Staff State
                    if (isDeleting)
                      SliverToBoxAdapter(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.red.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.red,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Deleting Staff Member',
                                      style: TextStyle(
                                        fontSize: isTablet ? 16 : 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.red,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Please wait while we remove the staff member...',
                                      style: TextStyle(
                                        fontSize: isTablet ? 14 : 12,
                                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  selectedSalon != null
                                      ? '${staffMembers.length} stylist${staffMembers.length != 1 ? 's' : ''} in ${selectedSalon.name}'
                                      : '${staffMembers.length} stylist${staffMembers.length != 1 ? 's' : ''} across all salons',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: isDarkMode ? Colors.white : Colors.black87,
                                  ),
                                ),
                                if (staffMembers.isNotEmpty && selectedSalon != null)
                                  TextButton.icon(
                                    onPressed: _showAddStaffScreen,
                                    icon: const Icon(Icons.add, size: 16),
                                    label: const Text('Add Stylist'),
                                    style: TextButton.styleFrom(foregroundColor: const Color(0xFFB16CEA)),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                    if (isLoading && staffMembers.isEmpty)
                      const SliverFillRemaining(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(color: Color(0xFFB16CEA)),
                              SizedBox(height: 16),
                              Text('Loading stylists...'),
                            ],
                          ),
                        ),
                      )
                    else if (staffMembers.isEmpty)
                      SliverFillRemaining(
                        child: Center(
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.people_outline,
                                  size: 64,
                                  color: isDarkMode ? Colors.white54 : Colors.grey[400],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  selectedSalon != null
                                      ? 'No stylists in ${selectedSalon.name}'
                                      : 'No stylists yet',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: isDarkMode ? Colors.white54 : Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  selectedSalon != null
                                      ? 'Add your first stylist to get started'
                                      : 'Please select a salon to manage stylists',
                                  style: TextStyle(color: isDarkMode ? Colors.white38 : Colors.grey[500]),
                                ),
                                const SizedBox(height: 24),
                                if (selectedSalon != null)
                                  ElevatedButton.icon(
                                    onPressed: _showAddStaffScreen,
                                    icon: const Icon(Icons.add),
                                    label: const Text('Add Stylist'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFB16CEA),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final staffMember = staffMembers[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: StaffMemberCard(
                                  staffMember: staffMember,
                                  onTap: () => _showStaffDetails(staffMember),
                                  onEdit: () => _showEditStaffDialog(staffMember),
                                  onDelete: () => _showDeleteConfirmation(staffMember),
                                ),
                              );
                            },
                            childCount: staffMembers.length,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (isLoading && staffMembers.isNotEmpty)
                Container(
                  color: Colors.black.withOpacity(0.3),
                  child: const Center(
                    child: CircularProgressIndicator(color: Color(0xFFB16CEA)),
                  ),
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: staffMembers.isNotEmpty && selectedSalon != null
          ? FloatingActionButton(
              heroTag: 'staff_add_button',
              onPressed: _showAddStaffScreen,
              backgroundColor: const Color(0xFFB16CEA),
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }
} 