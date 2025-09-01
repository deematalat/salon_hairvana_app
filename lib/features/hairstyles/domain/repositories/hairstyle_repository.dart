import '../entities/hairstyle.dart';

abstract class HairstyleRepository {
  Future<List<Hairstyle>> getHairStyles();
  Future<Hairstyle> createHairstyle(Map<String, dynamic> hairstyleData);
  Future<Hairstyle> updateHairstyle(String id, Map<String, dynamic> hairstyleData);
  Future<void> deleteHairstyle(String id);
} 