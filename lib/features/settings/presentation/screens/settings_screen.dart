import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../main.dart';
import '../../../../core/services/theme_service.dart';
import '../../domain/entities/salon_info.dart';
import '../../domain/entities/app_settings.dart';
import '../providers/settings_provider.dart';
import '../../../subscriptions/presentation/screens/subscriptions_screen.dart';
import '../../../subscriptions/presentation/screens/billing_history_screen.dart';
import '../../../subscriptions/presentation/screens/subscription_usage_screen.dart';
import '../../../subscriptions/presentation/screens/manage_subscription_screen.dart';
import '../../../salon_owner/presentation/screens/create_salon_screen.dart';
import '../../../salon_owner/presentation/screens/salon_selection_screen.dart';
import '../../../salon_owner/presentation/widgets/salon_selector_dialog.dart';
import '../../../salon_owner/presentation/providers/salon_owner_provider.dart';
import '../../../mainnav/mainnav_screen.dart';
import '../../../../core/services/auth_handler.dart';
import '../widgets/address_management_card.dart';
import '../../../support/presentation/screens/support_statistics_screen.dart';
import '../../../support/presentation/screens/support_tickets_screen.dart';
import '../../../support/presentation/screens/support_message_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    // Salon owner data is already loaded by other screens, no need to load again
  }

  @override
  Widget build(BuildContext context) {
    final settingsState = ref.watch(settingsNotifierProvider);
    final salonOwnerState = ref.watch(salonOwnerProvider);
    
    // Get the current salon info from salon owner data
    final currentSalon = salonOwnerState.selectedSalon;
    final salonInfo = currentSalon != null ? SalonInfo(
      id: currentSalon.id,
      name: currentSalon.name,
      email: currentSalon.email,
      phone: currentSalon.phone,
      ownerId: currentSalon.ownerId,
      status: currentSalon.status,
      joinDate: currentSalon.joinDate.toIso8601String(),
      hours: currentSalon.hours is List ? List<String>.from(currentSalon.hours) : [],
      images: currentSalon.gallery,
      createdAt: currentSalon.joinDate.toIso8601String(),
      updatedAt: currentSalon.joinDate.toIso8601String(),
      location: currentSalon.location,
      website: currentSalon.website,
      description: currentSalon.description,
      businessLicense: currentSalon.businessLicense,
      taxId: currentSalon.taxId,
    ) : settingsState.salonInfo;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            // Refresh settings and salon owner data
            await ref.read(settingsNotifierProvider.notifier).loadSettings();
            await ref.read(salonOwnerProvider.notifier).loadOwnerSalons(forceRefresh: true);
          },
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
            children: [
              // Header
              Container(
                margin: const EdgeInsets.only(top: 16, bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF667eea),
                      Color(0xFF764ba2),
                      Color(0xFFf093fb),
                      Color(0xFFf5576c),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF667eea).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(Icons.settings, color: Colors.white, size: 36),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Settings', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22)),
                          const SizedBox(height: 2),
                          Text('Manage your preferences', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70, fontSize: 15)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.logout, color: Colors.white, size: 28),
                      onPressed: () async {
                        // Show confirmation dialog
                        final shouldLogout = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Logout'),
                            content: const Text('Are you sure you want to logout?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(true),
                                child: const Text('Logout'),
                              ),
                            ],
                          ),
                        );
                        
                        if (shouldLogout == true) {
                          // Use the auth handler to properly logout
                          await AuthHandler().logout();
                        }
                      },
                    ),
                  ],
                ),
              ),
              // Title
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  'Salon Settings',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, fontSize: 26),
                ),
              ),
            _SalonInfoCard(salonInfo: salonInfo),
            const AddressManagementCard(),
            _BankCryptoCard(),
            _AppSettingsCard(appSettings: settingsState.appSettings),
            _SupportCard(),
            _ManageSalonCard(),
            _SubscriptionPlansCard(),
            _SubscriptionManagementCard(),
            const SizedBox(height: 80),
          ],
        ),
      ),
    ));
  }
}
class _SupportCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.support_agent,
                color: Theme.of(context).colorScheme.primary,
                size: 24,
              ),
              const SizedBox(width: 8),
              const Text(
                'Support',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Need help? Contact our technical support team.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 18),
          
          // Support Statistics Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SupportStatisticsScreen()),
                );
              },
              icon: const Icon(Icons.analytics),
              label: const Text('Support Statistics'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7953D2),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          
          // Support Tickets Button
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SupportTicketsScreen()),
                );
              },
              icon: const Icon(Icons.support_agent),
              label: const Text('Support Tickets'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2196F3),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          
          // Support Message Button
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SupportMessageScreen()),
                );
              },
              icon: const Icon(Icons.message),
              label: const Text('Support Message'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


class _SalonInfoCard extends ConsumerStatefulWidget {
  final SalonInfo salonInfo;
  const _SalonInfoCard({required this.salonInfo});

  @override
  ConsumerState<_SalonInfoCard> createState() => _SalonInfoCardState();
}

class _SalonInfoCardState extends ConsumerState<_SalonInfoCard> {
  bool _isEditing = false;
  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;
  late TextEditingController websiteController;
  late TextEditingController descriptionController;
  late TextEditingController businessLicenseController;
  late TextEditingController taxIdController;
  late TextEditingController locationController;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    nameController = TextEditingController(text: widget.salonInfo.name);
    emailController = TextEditingController(text: widget.salonInfo.email);
    phoneController = TextEditingController(text: widget.salonInfo.phone);
    websiteController = TextEditingController(text: widget.salonInfo.website ?? '');
    descriptionController = TextEditingController(text: widget.salonInfo.description ?? '');
    businessLicenseController = TextEditingController(text: widget.salonInfo.businessLicense ?? '');
    taxIdController = TextEditingController(text: widget.salonInfo.taxId ?? '');
    locationController = TextEditingController(text: widget.salonInfo.location ?? '');
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    websiteController.dispose();
    descriptionController.dispose();
    businessLicenseController.dispose();
    taxIdController.dispose();
    locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Salon Information', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
              IconButton(
                onPressed: () {
                  setState(() {
                    if (_isEditing) {
                      // Cancel editing - reset controllers
                      _initializeControllers();
                    }
                    _isEditing = !_isEditing;
                  });
                },
                icon: Icon(_isEditing ? Icons.close : Icons.edit, color: Colors.purple),
                tooltip: _isEditing ? 'Cancel' : 'Edit',
              ),
            ],
          ),
          const SizedBox(height: 18),
          _buildInfoRow('Salon Name', widget.salonInfo.name, nameController),
          _buildInfoRow('Email', widget.salonInfo.email, emailController, keyboardType: TextInputType.emailAddress),
          _buildInfoRow('Phone', widget.salonInfo.phone, phoneController, keyboardType: TextInputType.phone),
          _buildInfoRow('Location', widget.salonInfo.location ?? 'Not set', locationController),
          _buildInfoRow('Website', widget.salonInfo.website ?? 'Not set', websiteController, keyboardType: TextInputType.url),
          _buildInfoRow('Description', widget.salonInfo.description ?? 'Not set', descriptionController, maxLines: 3),
          _buildInfoRow('Business License', widget.salonInfo.businessLicense ?? 'Not set', businessLicenseController),
          _buildInfoRow('Tax ID', widget.salonInfo.taxId ?? 'Not set', taxIdController),
          if (_isEditing) ...[
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final newInfo = widget.salonInfo.copyWith(
                    name: nameController.text,
                    email: emailController.text,
                    phone: phoneController.text,
                    location: locationController.text.isEmpty ? null : locationController.text,
                    website: websiteController.text.isEmpty ? null : websiteController.text,
                    description: descriptionController.text.isEmpty ? null : descriptionController.text,
                    businessLicense: businessLicenseController.text.isEmpty ? null : businessLicenseController.text,
                    taxId: taxIdController.text.isEmpty ? null : taxIdController.text,
                  );
                  
                  try {
                    await ref.read(settingsNotifierProvider.notifier).saveSalonInfo(newInfo);
                    setState(() {
                      _isEditing = false;
                    });
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Salon information updated successfully!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Failed to update salon information: ${e.toString()}'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purpleAccent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, TextEditingController controller, {
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        if (_isEditing)
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          )
        else
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Text(
              value,
              style: TextStyle(
                color: value == 'Not set' ? Colors.grey[600] : Colors.black87,
                fontStyle: value == 'Not set' ? FontStyle.italic : FontStyle.normal,
              ),
            ),
          ),
        const SizedBox(height: 14),
      ],
    );
  }
}

class _BankCryptoCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Bank & Crypto Setup', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          const SizedBox(height: 18),
          const Text('Payment Gateway', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: null,
            items: const [
              DropdownMenuItem(value: null, child: Text('Select a gateway')),
              DropdownMenuItem(value: 'stripe', child: Text('Stripe')),
              DropdownMenuItem(value: 'paypal', child: Text('PayPal')),
              DropdownMenuItem(value: 'crypto', child: Text('Crypto')),
            ],
            onChanged: (value) {},
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Theme.of(context).dividerColor, width: 1),
              ),
              filled: true,
              fillColor: Theme.of(context).cardColor,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purpleAccent,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Connect Account', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppSettingsCard extends ConsumerWidget {
  final AppSettings appSettings;
  const _AppSettingsCard({required this.appSettings});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentThemeMode = ref.watch(themeModeProvider);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('App Settings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Push Notifications', style: TextStyle(fontWeight: FontWeight.bold)),
              Switch(
                value: appSettings.pushNotifications,
                onChanged: (value) {
                  ref.read(settingsNotifierProvider.notifier).saveAppSettings(
                        AppSettings(pushNotifications: value, darkMode: appSettings.darkMode),
                      );
                },
                activeColor: Colors.purple,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Theme Mode', style: TextStyle(fontWeight: FontWeight.bold)),
              DropdownButton<AppThemeMode>(
                value: currentThemeMode,
                onChanged: (AppThemeMode? newMode) async {
                  if (newMode != null) {
                    await ref.read(themeModeProvider.notifier).setThemeMode(newMode);
                    
                    // Update app settings to maintain backward compatibility
                    final isDarkMode = ThemeService.shouldUseDarkMode(newMode, context);
                    ref.read(settingsNotifierProvider.notifier).saveAppSettings(
                          AppSettings(pushNotifications: appSettings.pushNotifications, darkMode: isDarkMode),
                        );
                  }
                },
                items: const [
                  DropdownMenuItem(
                    value: AppThemeMode.system,
                    child: Text('System'),
                  ),
                  DropdownMenuItem(
                    value: AppThemeMode.light,
                    child: Text('Light'),
                  ),
                  DropdownMenuItem(
                    value: AppThemeMode.dark,
                    child: Text('Dark'),
                  ),
                ],
                underline: Container(),
                icon: const Icon(Icons.arrow_drop_down, color: Colors.purple),
                dropdownColor: Theme.of(context).cardColor,
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _getThemeDescription(currentThemeMode, context),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  String _getThemeDescription(AppThemeMode themeMode, BuildContext context) {
    switch (themeMode) {
      case AppThemeMode.system:
        final isSystemDark = ThemeService.isSystemDarkMode(context);
        return 'Follows your device setting (${isSystemDark ? 'Dark' : 'Light'} mode)';
      case AppThemeMode.light:
        return 'Always uses light mode';
      case AppThemeMode.dark:
        return 'Always uses dark mode';
    }
  }
}

class _ManageSalonCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salonOwnerState = ref.watch(salonOwnerProvider);
    final hasMultipleSalons = (salonOwnerState.salonOwner?.salons.length ?? 0) > 1;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Manage Salon', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          const SizedBox(height: 18),
          
          // Create New Salon Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CreateSalonScreen()),
                );
              },
              icon: const Icon(Icons.add_business),
              label: const Text('Create New Salon'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB16CEA),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          
          // Switch Salon Button (only show if multiple salons)
          if (hasMultipleSalons) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    barrierDismissible: true,
                    builder: (context) => SalonSelectorDialog(
                      onSalonSelected: () {
                        // Salon selection already triggers data refresh, no need to reload
                        // Navigate to main navigation screen
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const MainNavScreen()),
                          (route) => false, // Remove all previous routes
                        );
                      },
                    ),
                  );
                },
                icon: const Icon(Icons.swap_horiz),
                label: const Text('Switch Salon'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
          
          // Manage All Salons Button
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SalonSelectionScreen()),
                );
              },
              icon: const Icon(Icons.list),
              label: const Text('Manage All Salons'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2196F3),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          

        ],
      ),
    );
  }
}

class _SubscriptionPlansCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.workspace_premium,
                color: Theme.of(context).colorScheme.primary,
                size: 24,
              ),
              const SizedBox(width: 8),
              const Text(
                'Subscription Plans',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Upgrade your salon management experience',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const SubscriptionsScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.arrow_forward_ios, size: 16),
              label: const Text(
                'View Plans & Pricing',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubscriptionManagementCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.analytics,
                color: Theme.of(context).colorScheme.primary,
                size: 24,
              ),
              const SizedBox(width: 8),
              const Text(
                'Subscription Management',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Manage your subscription and view usage statistics',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 18),
          
          // Billing History Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const BillingHistoryScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.receipt_long),
              label: const Text('Billing History'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          
          // Usage Statistics Button
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const SubscriptionUsageScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.analytics),
              label: const Text('Usage Statistics'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2196F3),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          
          // Subscription Dashboard Button
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ManageSubscriptionScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.dashboard),
              label: const Text('Subscription Dashboard'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9C27B0),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

 