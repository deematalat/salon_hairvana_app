import '../../../../core/models/auth_models.dart';
import '../repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository repository;

  RegisterUseCase(this.repository);

  Future<RegisterResponse> call(String name, String email, String password, String confirmPassword, String salonName, String phone) async {
    return await repository.register(name, email, password, confirmPassword, salonName, phone);
  }
} 