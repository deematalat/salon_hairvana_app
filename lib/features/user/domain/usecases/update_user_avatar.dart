import '../entities/user.dart';
import '../repositories/user_repository.dart';

class UpdateUserAvatar {
  final UserRepository _repository;

  UpdateUserAvatar(this._repository);

  Future<User> call(String avatarPath) async {
    return await _repository.updateUserAvatar(avatarPath);
  }
} 