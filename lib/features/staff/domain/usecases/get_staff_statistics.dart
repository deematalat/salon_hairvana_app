import '../repositories/staff_repository.dart';
import '../entities/staff_statistics.dart';

class GetStaffStatistics {
  final StaffRepository _repository;

  GetStaffStatistics(this._repository);

  Future<StaffStatistics> call({String? salonId}) async {
    return await _repository.getStaffStatistics(salonId: salonId);
  }
} 