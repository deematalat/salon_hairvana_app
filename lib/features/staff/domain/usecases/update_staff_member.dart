import '../entities/staff_member.dart';
import '../repositories/staff_repository.dart';

class UpdateStaffMember {
  final StaffRepository repository;

  UpdateStaffMember(this.repository);

  Future<StaffMember> call({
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
  }) {
    return repository.updateStaffMember(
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
  }
} 