import '../entities/user.dart';
import '../repositories/user_repository.dart';

class UpdateUserProfile {
  final UserRepository repository;

  UpdateUserProfile(this.repository);

  Future<User> call(Map<String, dynamic> userData) async {
    return await repository.updateUserProfile(userData);
  }
} 