import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/appointment_repository_impl.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/repositories/appointment_repository.dart';
import '../../../../core/utils/logger.dart';
import '../../../salon_owner/presentation/providers/salon_owner_provider.dart';

// Repository provider
final appointmentRepositoryProvider = Provider<AppointmentRepository>((ref) {
  return AppointmentRepositoryImpl();
});

// State class for appointments
class AppointmentState {
  final List<Appointment> upcomingAppointments;
  final List<Appointment> pastAppointments;
  final List<Appointment> requestAppointments;
  final bool isLoading;
  final String? error;
  final String? successMessage;
  final String? currentSalonId;

  AppointmentState({
    this.upcomingAppointments = const [],
    this.pastAppointments = const [],
    this.requestAppointments = const [],
    this.isLoading = false,
    this.error,
    this.successMessage,
    this.currentSalonId,
  });

  AppointmentState copyWith({
    List<Appointment>? upcomingAppointments,
    List<Appointment>? pastAppointments,
    List<Appointment>? requestAppointments,
    bool? isLoading,
    String? error,
    String? successMessage,
    String? currentSalonId,
  }) {
    return AppointmentState(
      upcomingAppointments: upcomingAppointments ?? this.upcomingAppointments,
      pastAppointments: pastAppointments ?? this.pastAppointments,
      requestAppointments: requestAppointments ?? this.requestAppointments,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      successMessage: successMessage ?? this.successMessage,
      currentSalonId: currentSalonId ?? this.currentSalonId,
    );
  }
}

// Notifier for appointment state management
class AppointmentNotifier extends StateNotifier<AppointmentState> {
  final AppointmentRepository _repository;

  AppointmentNotifier(this._repository) : super(AppointmentState());

  Future<void> loadAppointments() async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      Logger.info('Loading appointments...');
      
      // Load all appointment types in parallel, but handle errors individually
      List<Appointment> upcomingAppointments = [];
      List<Appointment> pastAppointments = [];
      List<Appointment> requestAppointments = [];
      
      // Load upcoming appointments
      try {
        upcomingAppointments = await _repository.getUpcomingAppointments();
        Logger.info('✅ Successfully loaded upcoming appointments: ${upcomingAppointments.length}');
      } catch (e) {
        Logger.error('❌ Error loading upcoming appointments: $e');
        upcomingAppointments = [];
      }
      
      // Load past appointments
      try {
        pastAppointments = await _repository.getPastAppointments();
        Logger.info('✅ Successfully loaded past appointments: ${pastAppointments.length}');
      } catch (e) {
        Logger.error('❌ Error loading past appointments: $e');
        pastAppointments = [];
      }
      
      // Load request appointments
      try {
        requestAppointments = await _repository.getAppointmentRequests();
        Logger.info('✅ Successfully loaded request appointments: ${requestAppointments.length}');
      } catch (e) {
        Logger.error('❌ Error loading request appointments: $e');
        requestAppointments = [];
      }
      
      state = state.copyWith(
        upcomingAppointments: upcomingAppointments,
        pastAppointments: pastAppointments,
        requestAppointments: requestAppointments,
        isLoading: false,
        error: null,
      );
    } catch (e) {
      Logger.error('Error loading appointments: $e');
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadAppointmentsForSalon(String salonId) async {
    // Always load when salon changes, even if it's the same salon ID
    // This ensures fresh data is loaded
    try {
      state = state.copyWith(isLoading: true, error: null, currentSalonId: salonId);
      
      // Load all appointment types in parallel, but handle errors individually
      List<Appointment> upcomingAppointments = [];
      List<Appointment> pastAppointments = [];
      List<Appointment> requestAppointments = [];
      
      // Load upcoming appointments
      try {
        upcomingAppointments = await _repository.getUpcomingAppointments();
      } catch (e) {
        upcomingAppointments = [];
      }
      
      // Load past appointments
      try {
        pastAppointments = await _repository.getPastAppointments();
      } catch (e) {
        pastAppointments = [];
      }
      
      // Load request appointments
      try {
        requestAppointments = await _repository.getAppointmentRequests();
      } catch (e) {
        requestAppointments = [];
      }
      
      state = state.copyWith(
        upcomingAppointments: upcomingAppointments,
        pastAppointments: pastAppointments,
        requestAppointments: requestAppointments,
        isLoading: false,
        error: null,
      );
    } catch (e) {
      Logger.error('Error loading appointments: $e');
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void clearData() {
    state = state.copyWith(
      upcomingAppointments: [],
      pastAppointments: [],
      requestAppointments: [],
      currentSalonId: null,
      error: null,
    );
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void clearSuccessMessage() {
    state = state.copyWith(successMessage: null);
  }
}

// Provider for appointment state
final appointmentNotifierProvider = StateNotifierProvider<AppointmentNotifier, AppointmentState>((ref) {
  final repository = ref.watch(appointmentRepositoryProvider);
  
  final notifier = AppointmentNotifier(repository);
  
  // Listen to salon changes and automatically refresh data
  ref.listen<SalonOwnerState>(salonOwnerProvider, (previous, next) {
    final selectedSalon = next.selectedSalon;
    if (selectedSalon != null && selectedSalon.id != notifier.state.currentSalonId) {
      // Salon has changed, clear old data and refresh appointments
      print('Appointment provider: Salon changed from ${notifier.state.currentSalonId} to ${selectedSalon.id}');
      notifier.clearData(); // Clear old data first
      notifier.loadAppointmentsForSalon(selectedSalon.id);
    }
  });
  
  return notifier;
}); 