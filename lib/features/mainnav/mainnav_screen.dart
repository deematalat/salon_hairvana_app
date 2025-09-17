import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../services/presentation/widgets/add_service_dialog.dart';
import '../../features/staff/presentation/screens/stylist_analytics_screen.dart';
import 'dashboard_card.dart';
import 'large_button.dart';
import '../../features/appointments/presentation/screens/appointments_screen.dart';
import '../../features/clients/presentation/screens/clients_screen.dart';
import '../../features/earnings/presentation/screens/earnings_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/hairstyles/presentation/screens/hairstyles_screen.dart';
import '../../features/user/presentation/screens/user_profile_screen.dart';
import '../../features/services/presentation/screens/services_screen.dart';
import '../../features/salon_owner/presentation/providers/salon_owner_provider.dart';
import '../../features/salon_owner/presentation/widgets/salon_selector_dialog.dart';
import '../../features/staff/presentation/screens/staff_members_screen.dart';
import '../../features/subscriptions/presentation/providers/subscription_plans_provider.dart';
import '../../features/subscriptions/presentation/screens/subscriptions_screen.dart';
import '../../core/services/secure_storage_service.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';

class MainNavScreen extends ConsumerStatefulWidget {
  const MainNavScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<MainNavScreen> createState() => _MainNavScreenState();
}

// Lightweight chip widget to avoid rebuild cost of Row/container composition
class _AdvancedFeatureChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _AdvancedFeatureChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: theme.dividerColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: theme.dividerColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: theme.primaryColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.textTheme.bodySmall?.color?.withOpacity(0.9),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _MainNavScreenState extends ConsumerState<MainNavScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    // Only load salon data when needed, not automatically on startup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeShowAdvancedPromo();
    });
  }

  Future<void> _maybeShowAdvancedPromo() async {
    // Determine current user id for per-user tracking
    String currentUserId = '';
    try {
      final user = ref.read(currentUserProvider);
      currentUserId = user?.id ?? '';
    } catch (_) {}

    // Only show if this is the user's first time ever (new-user flag is true)
    final isNewUser = await SecureStorageService.isNewUserFlagForUser(currentUserId);
    if (!isNewUser) return;

    try {
      final currentSubscription = await ref.read(ownerCurrentSubscriptionProvider.future);
      final isActive = currentSubscription?.isActive == true;
      if (!isActive && mounted) {
        _showAdvancedPromoCard(context);
        // Clear the new-user flag so it only shows once in lifetime
        await SecureStorageService.clearNewUserFlagForUser(currentUserId);
      }
    } catch (_) {
      // If fetching fails, do nothing
    }
  }

  void _showAdvancedPromoCard(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Gradient header
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            theme.primaryColor.withOpacity(0.15),
                            theme.primaryColor.withOpacity(0.05),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: theme.primaryColor.withOpacity(0.2)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: theme.primaryColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.workspace_premium, color: Color(0xFF9C27B0)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Unlock Advanced Features',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Boost your salon with premium booking, analytics, and more.',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.textTheme.bodySmall?.color?.withOpacity(0.8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),
                    // Feature chips
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: const [
                        // Use const where possible
                        // ignore: prefer_const_constructors
                        SizedBox.shrink(),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        const _AdvancedFeatureChip(icon: Icons.analytics, label: 'Advanced analytics'),
                        const _AdvancedFeatureChip(icon: Icons.people, label: 'More staff limits'),
                        const _AdvancedFeatureChip(icon: Icons.calendar_today, label: 'Priority booking'),
                        const _AdvancedFeatureChip(icon: Icons.support_agent, label: 'Priority support'),
                      ],
                    ),

                    const SizedBox(height: 18),
                    // CTA buttons
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: const Text('Maybe later'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(ctx).pop();
                              Navigator.of(ctx).push(
                                MaterialPageRoute(builder: (_) => const SubscriptionsScreen()),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('View Plans & Pricing'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 4,
                top: 4,
                child: IconButton(
                  icon: Icon(Icons.close, color: theme.iconTheme.color),
                  onPressed: () => Navigator.of(ctx).pop(),
                  tooltip: 'Close',
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          const _DashboardPage(),
          const AppointmentsScreen(),
          const ClientsScreen(),
          const EarningsScreen(),
          const SettingsScreen(),
          const UserProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        selectedItemColor: Colors.purple,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Appointments',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Clients',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.attach_money),
            label: 'Earnings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
} 

// Extracted dashboard page to avoid full rebuilds of its subtree on tab switches
class _DashboardPage extends ConsumerWidget {
  const _DashboardPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF0A0A0A) : const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isDarkMode
                  ? [
                      const Color(0xFF1A1A1A),
                      const Color(0xFF0A0A0A),
                    ]
                  : [
                      const Color(0xFFF8F9FA),
                      Colors.white,
                    ],
            ),
          ),
          child: RefreshIndicator(
            onRefresh: () async {
              await ref.read(salonOwnerProvider.notifier).loadOwnerSalons(forceRefresh: true);
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 16, bottom: 24),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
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
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF667eea).withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: const Icon(
                          FontAwesomeIcons.wandMagicSparkles,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Text(
                          'Hairvana',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 24,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      Consumer(
                        builder: (context, ref, child) {
                          // Activate salon change listener
                          ref.watch(salonOwnerListenerProvider);
                          
                          final salonOwnerState = ref.watch(salonOwnerProvider);
                          final hasMultipleSalons = (salonOwnerState.salonOwner?.salons.length ?? 0) > 1;
                          if (!hasMultipleSalons) return const SizedBox.shrink();
                          return GestureDetector(
                            onTap: () {
                              showDialog(
                                context: context,
                                barrierDismissible: true,
                                builder: (context) => SalonSelectorDialog(
                                  onSalonSelected: () {
                                    // Salon selection already triggers data refresh, no need to reload
                                  },
                                ),
                              );
                            },
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.3),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Padding(
                                padding: EdgeInsets.all(8),
                                child: Icon(
                                  Icons.swap_horiz,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const UserProfileScreen(),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(8),
                            child: Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const Text(
                  'Quick Actions',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: LargeButton(
                        text: 'Add Service',
                        icon: Icons.add_circle,
                        onTap: () async {
                          final result = await showDialog<bool>(
                            context: context,
                            builder: (context) => const AddServiceDialog(),
                          );
                          if (result == true) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Service added successfully!'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: LargeButton(
                        text: 'Stylist Analytics',
                        icon: Icons.analytics,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const StylistAnalyticsScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),


                const SizedBox(height: 24),

                const Text(
                  'Overview',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                RepaintBoundary(
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.2,
                    children: [
                      DashboardCard(
                        title: 'Services',
                        subtitle: 'Manage services',
                        icon: Icons.spa,
                        color: const Color(0xFFB16CEA),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const ServicesScreen(),
                            ),
                          );
                        },
                      ),
                      DashboardCard(
                        title: 'Hairstyles',
                        subtitle: 'Manage hairstyles',
                        icon: Icons.style,
                        color: const Color(0xFFFF6FB5),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const HairstylesScreen(),
                            ),
                          );
                        },
                      ),
                      DashboardCard(
                        title: 'Stylists',
                        subtitle: 'Manage stylists',
                        icon: Icons.person,
                        color: const Color(0xFF4CAF50),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const StaffMembersScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}