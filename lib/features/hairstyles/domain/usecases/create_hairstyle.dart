import '../entities/hairstyle.dart';
import '../repositories/hairstyle_repository.dart';

class CreateHairstyle {
  final HairstyleRepository repository;

  CreateHairstyle(this.repository);

  Future<Hairstyle> call(Map<String, dynamic> hairstyleData) async {
    return await repository.createHairstyle(hairstyleData);
  }
} 