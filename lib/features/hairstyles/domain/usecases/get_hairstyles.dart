import '../entities/hairstyle.dart';
import '../repositories/hairstyle_repository.dart';

class GetHairStyles {
  final HairstyleRepository repository;

  GetHairStyles(this.repository);

  Future<List<Hairstyle>> call() async {
    return await repository.getHairStyles();
  }
} 