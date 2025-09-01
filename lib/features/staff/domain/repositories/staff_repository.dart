import '../entities/staff_member.dart';
import '../entities/staff_statistics.dart';

abstract class StaffRepository {
  Future<List<StaffMember>> getStaffMembers({String? salonId});
  Future<StaffMember> createStaffMember({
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
  });
  Future<StaffMember> updateStaffMember({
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
  });
  Future<void> deleteStaffMember(String staffId);
  Future<StaffStatistics> getStaffStatistics({String? salonId});
} 