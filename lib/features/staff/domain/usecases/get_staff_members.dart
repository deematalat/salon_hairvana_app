import '../repositories/staff_repository.dart';
import '../entities/staff_member.dart';

class GetStaffMembers {
  final StaffRepository _repository;

  GetStaffMembers(this._repository);

  Future<List<StaffMember>> call({String? salonId}) async {
    return await _repository.getStaffMembers(salonId: salonId);
  }
} 