import '../repositories/staff_repository.dart';

class DeleteStaffMember {
  final StaffRepository repository;

  DeleteStaffMember(this.repository);

  Future<void> call(String staffId) {
    return repository.deleteStaffMember(staffId);
  }
} 