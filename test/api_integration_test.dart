import 'package:flutter_test/flutter_test.dart';
import 'package:salon_hairvana_app/core/models/auth_models.dart';
import 'package:salon_hairvana_app/core/config/api_config.dart';

void main() {
  group('API Integration Tests', () {
    test('API Config should have correct base URL', () {
      expect(ApiConfig.baseUrl, 'https://hairvana.uplancerps.com/backend/api/v0/salon');
    });

    test('LoginRequest should serialize correctly', () {
      final request = LoginRequest(
        email: 'test@example.com',
        password: 'password123',
      );
      
      final json = request.toJson();
      expect(json['email'], 'test@example.com');
      expect(json['password'], 'password123');
    });

    test('LoginResponse should deserialize correctly', () {
      final json = {
        'success': true,
        'token': 'test_token_123',
        'user': {
          'id': 'user_123',
          'name': 'Test User',
          'email': 'test@example.com',
        },
      };
      
      final response = LoginResponse.fromJson(json);
      expect(response.success, true);
      expect(response.token, 'test_token_123');
      expect(response.user.name, 'Test User');
      expect(response.user.email, 'test@example.com');
    });

    test('User should serialize and deserialize correctly', () {
      final user = User(
        id: 'user_123',
        name: 'Test User',
        email: 'test@example.com',
      );
      
      final json = user.toJson();
      expect(json['id'], 'user_123');
      expect(json['name'], 'Test User');
      expect(json['email'], 'test@example.com');
      
      final deserializedUser = User.fromJson(json);
      expect(deserializedUser.id, user.id);
      expect(deserializedUser.name, user.name);
      expect(deserializedUser.email, user.email);
    });
  });
} 