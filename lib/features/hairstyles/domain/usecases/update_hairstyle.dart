import '../entities/hairstyle.dart';
import '../repositories/hairstyle_repository.dart';

class UpdateHairstyle {
  final HairstyleRepository repository;

  UpdateHairstyle(this.repository);

  Future<Hairstyle> call(String id, Map<String, dynamic> hairstyleData) async {
    return await repository.updateHairstyle(id, hairstyleData);
  }
} 