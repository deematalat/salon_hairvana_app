import '../repositories/hairstyle_repository.dart';

class DeleteHairstyle {
  final HairstyleRepository repository;

  DeleteHairstyle(this.repository);

  Future<void> call(String id) async {
    return await repository.deleteHairstyle(id);
  }
} 