import '../repositories/user_repository.dart';

class UpdatePassword {
  final UserRepository _repository;

  UpdatePassword(this._repository);

  Future<bool> call(String oldPassword, String newPassword) async {
    return await _repository.updatePassword(oldPassword, newPassword);
  }
} 