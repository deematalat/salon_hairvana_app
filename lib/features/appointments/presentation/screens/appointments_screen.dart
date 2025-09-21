import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/appointment_provider.dart';
import '../widgets/appointment_card.dart';
import '../../domain/entities/appointment.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/widgets/enhanced_responsive_layout.dart';
import '../../../../core/utils/enhanced_responsive_utils.dart';

class AppointmentsScreen extends ConsumerStatefulWidget {
  const AppointmentsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends ConsumerState<AppointmentsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  bool _hasShownError = false;
  bool _hasShownSuccess = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    
    // Load appointments when screen is initialized (lazy loading)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appointmentState = ref.read(appointmentNotifierProvider);
      if (appointmentState.upcomingAppointments.isEmpty && 
          appointmentState.pastAppointments.isEmpty && 
          appointmentState.requestAppointments.isEmpty &&
          !appointmentState.isLoading) {
        Logger.info('AppointmentsScreen: Loading appointments on initialization...');
        ref.read(appointmentNotifierProvider.notifier).loadAppointments();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appointmentState = ref.watch(appointmentNotifierProvider);
    final screenInfo = EnhancedResponsiveUtils.getScreenInfo(context);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // Appointments are loaded in initState to prevent infinite loops

    Logger.info('AppointmentsScreen: Building UI');
    Logger.info('- Upcoming appointments: ${appointmentState.upcomingAppointments.length}');
    Logger.info('- Past appointments: ${appointmentState.pastAppointments.length}');
    Logger.info('- Request appointments: ${appointmentState.requestAppointments.length}');
    Logger.info('- Is loading: ${appointmentState.isLoading}');
    Logger.info('- Error: ${appointmentState.error}');

    // Show error message if there's an error
    if (appointmentState.error != null && !_hasShownError) {
      _hasShownError = true;
      // Use Future.microtask instead of addPostFrameCallback to avoid infinite loops
      Future.microtask(() {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(appointmentState.error!),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 4),
              action: SnackBarAction(
                label: 'Dismiss',
                textColor: Colors.white,
                onPressed: () {
                  ref.read(appointmentNotifierProvider.notifier).clearError();
                  _hasShownError = false;
                },
              ),
            ),
          );
        }
      });
    }

    // Show success message if there's a success message
    if (appointmentState.successMessage != null && !_hasShownSuccess) {
      _hasShownSuccess = true;
      // Use Future.microtask instead of addPostFrameCallback to avoid infinite loops
      Future.microtask(() {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(appointmentState.successMessage!),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
              action: SnackBarAction(
                label: 'Dismiss',
                textColor: Colors.white,
                onPressed: () {
                  ref.read(appointmentNotifierProvider.notifier).clearSuccessMessage();
                  _hasShownSuccess = false;
                },
              ),
            ),
          );
        }
      });
    }

    // Reset flags when messages are cleared
    if (appointmentState.error == null) {
      _hasShownError = false;
    }
    if (appointmentState.successMessage == null) {
      _hasShownSuccess = false;
    }

    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF0A0A0A) : const Color(0xFFF8F9FA),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            // Refresh appointments data
            await ref.read(appointmentNotifierProvider.notifier).loadAppointments();
          },
          child: Column(
            children: [
              // Header
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: EnhancedResponsiveUtils.isTablet(context) ? 24 : 16,
                  vertical: 16,
                ),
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
                    Icon(
                      Icons.calendar_today,
                      color: Colors.white,
                      size: EnhancedResponsiveUtils.isTablet(context) ? 32 : 28,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Appointments',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: EnhancedResponsiveUtils.isTablet(context) ? 28 : 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Manage your salon appointments',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: EnhancedResponsiveUtils.isTablet(context) ? 16 : 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Tab Bar
              Container(
                color: isDarkMode ? const Color(0xFF1A1A1A) : Colors.white,
                child: TabBar(
                  controller: _tabController,
                  labelColor: const Color(0xFFB16CEA),
                  unselectedLabelColor: isDarkMode ? Colors.white70 : Colors.black54,
                  indicatorColor: const Color(0xFFB16CEA),
                  indicatorWeight: 3,
                  labelStyle: TextStyle(
                    fontSize: EnhancedResponsiveUtils.isTablet(context) ? 16 : 14,
                    fontWeight: FontWeight.w600,
                  ),
                  unselectedLabelStyle: TextStyle(
                    fontSize: EnhancedResponsiveUtils.isTablet(context) ? 16 : 14,
                    fontWeight: FontWeight.w500,
                  ),
                  tabs: const [
                    Tab(text: 'Upcoming'),
                    Tab(text: 'Past'),
                    Tab(text: 'Requests'),
                  ],
                ),
              ),

              // Tab Content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // Upcoming Appointments
                    _buildAppointmentsList(
                      appointmentState.upcomingAppointments,
                      'No upcoming appointments',
                      Icons.schedule,
                      EnhancedResponsiveUtils.isTablet(context),
                      isDarkMode,
                      isRequest: false,
                      storageKey: 'appointments_upcoming',
                    ),
                    
                    // Past Appointments
                    _buildAppointmentsList(
                      appointmentState.pastAppointments,
                      'No past appointments',
                      Icons.history,
                      EnhancedResponsiveUtils.isTablet(context),
                      isDarkMode,
                      isRequest: false,
                      storageKey: 'appointments_past',
                    ),
                    
                    // Appointment Requests
                    _buildAppointmentsList(
                      appointmentState.requestAppointments,
                      'No appointment requests',
                      Icons.pending_actions,
                      EnhancedResponsiveUtils.isTablet(context),
                      isDarkMode,
                      isRequest: true,
                      storageKey: 'appointments_requests',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppointmentsList(
    List<Appointment> appointments,
    String emptyMessage,
    IconData emptyIcon,
    bool isTablet,
    bool isDarkMode, {
    bool isRequest = false,
    String? storageKey,
  }) {
    Logger.info('Building appointments list:');
    Logger.info('- isRequest: $isRequest');
    Logger.info('- appointments length: ${appointments.length}');
    Logger.info('- emptyMessage: $emptyMessage');
    
    if (appointments.isEmpty) {
      Logger.info('No appointments found, showing empty state');
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              emptyIcon,
              size: EnhancedResponsiveUtils.isTablet(context) ? 80 : 64,
              color: isDarkMode ? Colors.white54 : Colors.black38,
            ),
            const SizedBox(height: 16),
            Text(
              emptyMessage,
              style: TextStyle(
                fontSize: EnhancedResponsiveUtils.isTablet(context) ? 20 : 18,
                fontWeight: FontWeight.w600,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Check back later for new appointments',
              style: TextStyle(
                fontSize: EnhancedResponsiveUtils.isTablet(context) ? 16 : 14,
                color: isDarkMode ? Colors.white70 : Colors.black54,
              ),
            ),
          ],
        ),
      );
    }

    Logger.info('Building list with ${appointments.length} appointments');
    return ListView.builder(
      key: storageKey != null ? PageStorageKey<String>(storageKey!) : null,
      padding: EdgeInsets.all(EnhancedResponsiveUtils.isTablet(context) ? 24 : 16),
      itemCount: appointments.length,
      itemBuilder: (context, index) {
        final appointment = appointments[index];
        Logger.info('Building appointment card ${index + 1}: ID=${appointment.id}, Status=${appointment.status}');
        return AppointmentCard(
          appointment: appointment,
          isRequest: isRequest,
        );
      },
    );
  }

} 