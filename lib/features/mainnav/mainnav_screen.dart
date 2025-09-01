import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../services/presentation/widgets/add_service_dialog.dart';
import '../staff/presentation/widgets/add_staff_dialog.dart';
import 'dashboard_card.dart';
import 'large_button.dart';
import 'add_stylist_dialog.dart';
import '../../features/appointments/presentation/screens/appointments_screen.dart';
import '../../features/clients/presentation/screens/clients_screen.dart';
import '../../features/earnings/presentation/screens/earnings_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/hairstyles/presentation/screens/hairstyles_screen.dart';
import '../../features/user/presentation/screens/user_profile_screen.dart';
import '../../features/services/presentation/screens/services_screen.dart';
import '../../features/salon_owner/presentation/providers/salon_owner_provider.dart';
import '../../features/salon_owner/presentation/screens/salon_selection_screen.dart';
import '../../features/salon_owner/presentation/widgets/salon_selector_dialog.dart';
import '../../features/staff/presentation/screens/staff_members_screen.dart';
import '../../features/salon_owner/presentation/screens/create_salon_screen.dart';

class MainNavScreen extends ConsumerStatefulWidget {
  const MainNavScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends ConsumerState<MainNavScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    // Load salon data after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(salonOwnerProvider.notifier).loadOwnerSalons();
    });
  }

  Widget _buildDashboardPage(BuildContext context) {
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
              // Refresh salon owner data
              await ref.read(salonOwnerProvider.notifier).loadOwnerSalons();
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Header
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
                    // Salon switching button (only show if multiple salons)
                    Consumer(
                      builder: (context, ref, child) {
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
                                  // Refresh the UI after salon selection
                                  ref.read(salonOwnerProvider.notifier).loadOwnerSalons();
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

              // Quick Actions
              const Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: LargeButton(
                      text: 'Add Stylist',
                      icon: Icons.person_add,
                      onTap: () async {
                        // Get the selected salon
                        final salonOwnerState = ref.read(salonOwnerProvider);
                        final selectedSalon = salonOwnerState.selectedSalon;
                        
                        if (selectedSalon == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please select a salon first'),
                              backgroundColor: Colors.orange,
                            ),
                          );
                          return;
                        }
                        
                        final result = await showDialog<bool>(
                          context: context,
                          builder: (context) => AddStaffDialog(
                            salonId: selectedSalon.id,
                            salonName: selectedSalon.name,
                            onStaffAdded: () {
                              // This will be called when staff is added successfully
                            },
                          ),
                        );
                        
                        if (result == true) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Staff member added successfully!'),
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
                ],
              ),

              const SizedBox(height: 24),

              // Dashboard Cards
              const Text(
                'Overview',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              GridView.count(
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
                    title: 'Staff Members',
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
            ],
          ),
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildDashboardPage(context),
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