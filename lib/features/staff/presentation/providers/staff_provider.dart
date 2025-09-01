import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/staff_member.dart';
import '../../domain/entities/staff_statistics.dart';
import '../../domain/repositories/staff_repository.dart';
import '../../domain/usecases/get_staff_members.dart';
import '../../domain/usecases/create_staff_member.dart';
import '../../domain/usecases/update_staff_member.dart';
import '../../domain/usecases/delete_staff_member.dart';
import '../../domain/usecases/get_staff_statistics.dart';
import '../../data/repositories/staff_repository_impl.dart';
import '../../../salon_owner/presentation/providers/salon_owner_provider.dart';
import '../../../../core/utils/logger.dart';

// Repository provider
final staffRepositoryProvider = Provider<StaffRepository>((ref) {
  return StaffRepositoryImpl();
});

// Use case providers
final getStaffMembersProvider = Provider<GetStaffMembers>((ref) {
  final repository = ref.watch(staffRepositoryProvider);
  return GetStaffMembers(repository);
});

final createStaffMemberProvider = Provider<CreateStaffMember>((ref) {
  final repository = ref.watch(staffRepositoryProvider);
  return CreateStaffMember(repository);
});

final updateStaffMemberProvider = Provider<UpdateStaffMember>((ref) {
  final repository = ref.watch(staffRepositoryProvider);
  return UpdateStaffMember(repository);
});

final deleteStaffMemberProvider = Provider<DeleteStaffMember>((ref) {
  final repository = ref.watch(staffRepositoryProvider);
  return DeleteStaffMember(repository);
});

final getStaffStatisticsProvider = Provider<GetStaffStatistics>((ref) {
  final repository = ref.watch(staffRepositoryProvider);
  return GetStaffStatistics(repository);
});

// State class
class StaffState {
  final List<StaffMember> staffMembers;
  final StaffStatistics? statistics;
  final bool isLoading;
  final bool isCreating;
  final bool isUpdating;
  final bool isDeleting;
  final String? error;
  final String? successMessage;
  final String? currentSalonId;

  StaffState({
    this.staffMembers = const [],
    this.statistics,
    this.isLoading = false,
    this.isCreating = false,
    this.isUpdating = false,
    this.isDeleting = false,
    this.error,
    this.successMessage,
    this.currentSalonId,
  });

  StaffState copyWith({
    List<StaffMember>? staffMembers,
    StaffStatistics? statistics,
    bool? isLoading,
    bool? isCreating,
    bool? isUpdating,
    bool? isDeleting,
    String? error,
    String? successMessage,
    String? currentSalonId,
  }) {
    return StaffState(
      staffMembers: staffMembers ?? this.staffMembers,
      statistics: statistics ?? this.statistics,
      isLoading: isLoading ?? this.isLoading,
      isCreating: isCreating ?? this.isCreating,
      isUpdating: isUpdating ?? this.isUpdating,
      isDeleting: isDeleting ?? this.isDeleting,
      error: error,
      successMessage: successMessage,
      currentSalonId: currentSalonId ?? this.currentSalonId,
    );
  }
}

// State notifier
class StaffNotifier extends StateNotifier<StaffState> {
  final GetStaffMembers _getStaffMembers;
  final CreateStaffMember _createStaffMember;
  final UpdateStaffMember _updateStaffMember;
  final DeleteStaffMember _deleteStaffMember;
  final GetStaffStatistics _getStaffStatistics;

  StaffNotifier(
    this._getStaffMembers,
    this._createStaffMember,
    this._updateStaffMember,
    this._deleteStaffMember,
    this._getStaffStatistics,
  ) : super(StaffState());

  Future<void> loadStaffData({String? salonId}) async {
    // Always load when salon changes, even if it's the same salon ID
    // This ensures fresh data is loaded
    try {
      state = state.copyWith(isLoading: true, error: null, currentSalonId: salonId);
      
      final results = await Future.wait([
        _getStaffMembers(salonId: salonId),
        _getStaffStatistics(salonId: salonId),
      ]);
      
      final staffMembers = results[0] as List<StaffMember>;
      final statistics = results[1] as StaffStatistics;
      
      state = state.copyWith(
        staffMembers: staffMembers,
        statistics: statistics,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadStaffMembers({String? salonId}) async {
    // Always load when salon changes, even if it's the same salon ID
    // This ensures fresh data is loaded
    try {
      state = state.copyWith(isLoading: true, error: null, currentSalonId: salonId);
      final staffMembers = await _getStaffMembers(salonId: salonId);
      state = state.copyWith(
        staffMembers: staffMembers,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadStaffStatistics({String? salonId}) async {
    // Always load when salon changes, even if it's the same salon ID
    // This ensures fresh data is loaded
    try {
      final statistics = await _getStaffStatistics(salonId: salonId);
      state = state.copyWith(statistics: statistics, currentSalonId: salonId);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> createStaffMember({
    required String salonId,
    required String name,
    required String email,
    required String phone,
    required int experienceYears,
    String? bio,
    required List<String> specializations,
    required double commissionRate,
    double? hourlyRate,
    String? avatar,
  }) async {
    state = state.copyWith(isCreating: true, error: null);
    try {
      final newStaffMember = await _createStaffMember(
        salonId: salonId,
        name: name,
        email: email,
        phone: phone,
        experienceYears: experienceYears,
        bio: bio,
        specializations: specializations,
        commissionRate: commissionRate,
        hourlyRate: hourlyRate,
        avatar: avatar,
      );

      final updatedStaffMembers = [...state.staffMembers, newStaffMember];
      state = state.copyWith(
        staffMembers: updatedStaffMembers,
        isCreating: false,
        successMessage: 'Staff member created successfully',
      );
    } catch (e) {
      Logger.info('Setting error in createStaffMember: ${e.toString()}');
      state = state.copyWith(
        isCreating: false,
        error: e.toString(),
      );
    }
  }

  Future<void> updateStaffMember({
    required String staffId,
    required String salonId,
    required String name,
    required String email,
    required String phone,
    required int experienceYears,
    String? bio,
    required List<String> specializations,
    required double commissionRate,
    double? hourlyRate,
    String? avatar,
  }) async {
    state = state.copyWith(isUpdating: true, error: null);
    try {
      final updatedStaffMember = await _updateStaffMember(
        staffId: staffId,
        salonId: salonId,
        name: name,
        email: email,
        phone: phone,
        experienceYears: experienceYears,
        bio: bio,
        specializations: specializations,
        commissionRate: commissionRate,
        hourlyRate: hourlyRate,
        avatar: avatar,
      );

      final updatedStaffMembers = state.staffMembers.map((staff) {
        return staff.id == staffId ? updatedStaffMember : staff;
      }).toList();

      state = state.copyWith(
        staffMembers: updatedStaffMembers,
        isUpdating: false,
        successMessage: 'Staff member updated successfully',
      );
    } catch (e) {
      state = state.copyWith(
        isUpdating: false,
        error: e.toString(),
      );
    }
  }

  Future<void> deleteStaffMember(String staffId) async {
    state = state.copyWith(isDeleting: true, error: null);
    try {
      await _deleteStaffMember(staffId);
      final updatedStaffMembers = state.staffMembers.where((staff) => staff.id != staffId).toList();
      state = state.copyWith(
        staffMembers: updatedStaffMembers,
        isDeleting: false,
        successMessage: 'Staff member deleted successfully',
      );
    } catch (e) {
      state = state.copyWith(
        isDeleting: false,
        error: e.toString(),
      );
    }
  }

  void clearError() {
    Logger.info('Clearing error state');
    state = state.copyWith(error: null);
  }

  void clearSuccessMessage() {
    state = state.copyWith(successMessage: null);
  }

  void clearData() {
    state = state.copyWith(
      staffMembers: [],
      statistics: null,
      currentSalonId: null,
      error: null,
    );
  }
}

// State notifier provider
final staffNotifierProvider = StateNotifierProvider<StaffNotifier, StaffState>((ref) {
  final getStaffMembers = ref.watch(getStaffMembersProvider);
  final createStaffMember = ref.watch(createStaffMemberProvider);
  final updateStaffMember = ref.watch(updateStaffMemberProvider);
  final deleteStaffMember = ref.watch(deleteStaffMemberProvider);
  final getStaffStatistics = ref.watch(getStaffStatisticsProvider);

  final notifier = StaffNotifier(
    getStaffMembers,
    createStaffMember,
    updateStaffMember,
    deleteStaffMember,
    getStaffStatistics,
  );
  
  // Listen to salon changes and automatically refresh data
  ref.listen<SalonOwnerState>(salonOwnerProvider, (previous, next) {
    final selectedSalon = next.selectedSalon;
    final currentSalonId = notifier.state.currentSalonId;
    
    if (selectedSalon != null && selectedSalon.id != currentSalonId) {
      // Salon has changed, clear old data and refresh staff data
      notifier.clearData(); // Clear old data first
      notifier.loadStaffData(salonId: selectedSalon.id);
    }
  });
  
  return notifier;
});

// Convenience providers
final staffMembersProvider = Provider<List<StaffMember>>((ref) {
  return ref.watch(staffNotifierProvider).staffMembers;
});

final staffStatisticsProvider = Provider<StaffStatistics?>((ref) {
  return ref.watch(staffNotifierProvider).statistics;
});

final staffLoadingProvider = Provider<bool>((ref) {
  return ref.watch(staffNotifierProvider).isLoading;
});

final staffErrorProvider = Provider<String?>((ref) {
  return ref.watch(staffNotifierProvider).error;
});

final staffSuccessMessageProvider = Provider<String?>((ref) {
  return ref.watch(staffNotifierProvider).successMessage;
}); 