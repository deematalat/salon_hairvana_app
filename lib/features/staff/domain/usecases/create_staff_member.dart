import '../entities/staff_member.dart';
import '../repositories/staff_repository.dart';

class CreateStaffMember {
  final StaffRepository repository;

  CreateStaffMember(this.repository);

  Future<StaffMember> call({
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
    return repository.createStaffMember(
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