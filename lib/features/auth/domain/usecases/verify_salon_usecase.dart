import '../repositories/auth_repository.dart';

class VerifySalonUseCase {
  final AuthRepository repository;

  VerifySalonUseCase(this.repository);

  Future<bool> call(List<String> documents) async {
    return await repository.verifySalon(documents);
  }
} 