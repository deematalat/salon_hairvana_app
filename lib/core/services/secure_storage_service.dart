import 'package:shared_preferences/shared_preferences.dart';

class SecureStorageService {
  static const String _tokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userKey = 'user_data';
  static const String _selectedSalonIdKey = 'selected_salon_id';
  static const String _lastSelectedSalonIdKey = 'last_selected_salon_id';
  static const String _onboardingCompletedKey = 'onboarding_completed';
  static const String _advancedPromoShownKey = 'advanced_promo_shown';
  static const String _newUserFlagKey = 'new_user_flag';
  
  static SecureStorageService? _instance;
  static SecureStorageService get instance => _instance ??= SecureStorageService._();
  
  SecureStorageService._();
  
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }
  
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }
  
  Future<void> saveRefreshToken(String refreshToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_refreshTokenKey, refreshToken);
  }
  
  Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_refreshTokenKey);
  }
  
  Future<void> saveUserData(String userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, userData);
  }
  
  Future<String?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userKey);
  }

  // Salon selection persistence methods
  Future<void> saveSelectedSalonId(String salonId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedSalonIdKey, salonId);
    // Also save as last selected for future sessions
    await prefs.setString(_lastSelectedSalonIdKey, salonId);
  }

  Future<String?> getSelectedSalonId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_selectedSalonIdKey);
  }

  Future<String?> getLastSelectedSalonId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastSelectedSalonIdKey);
  }

  Future<void> clearSalonSelection() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_selectedSalonIdKey);
  }

  // Onboarding completion tracking
  static Future<void> saveOnboardingCompleted(bool completed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingCompletedKey, completed);
  }

  static Future<bool> isOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingCompletedKey) ?? false;
  }

  // Method to clear onboarding completion (for testing/reset purposes)
  static Future<void> clearOnboardingCompletion() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_onboardingCompletedKey);
  }

  // Advanced features promo tracking
  static Future<void> saveAdvancedPromoShown(bool shown) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_advancedPromoShownKey, shown);
  }

  static Future<bool> isAdvancedPromoShown() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_advancedPromoShownKey) ?? false;
  }

  // User-scoped advanced promo tracking (preferred)
  static String _advancedPromoKeyForUser(String userId) => '${_advancedPromoShownKey}_$userId';

  static Future<void> saveAdvancedPromoShownForUser(String userId, bool shown) async {
    if (userId.isEmpty) {
      return saveAdvancedPromoShown(shown);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_advancedPromoKeyForUser(userId), shown);
  }

  static Future<bool> isAdvancedPromoShownForUser(String userId) async {
    if (userId.isEmpty) {
      return isAdvancedPromoShown();
    }
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_advancedPromoKeyForUser(userId)) ?? false;
  }

  // New-user per-user flag
  static String _newUserKeyForUser(String userId) => '${_newUserFlagKey}_$userId';

  static Future<void> saveNewUserFlagForUser(String userId, bool isNew) async {
    if (userId.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_newUserKeyForUser(userId), isNew);
  }

  static Future<bool> isNewUserFlagForUser(String userId) async {
    if (userId.isEmpty) return false;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_newUserKeyForUser(userId)) ?? false;
  }

  static Future<void> clearNewUserFlagForUser(String userId) async {
    if (userId.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_newUserKeyForUser(userId));
  }
  
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_userKey);
    await prefs.remove(_selectedSalonIdKey);
    await prefs.remove(_lastSelectedSalonIdKey);
    // Don't clear onboarding completion - it should persist across sessions
    // await prefs.remove(_onboardingCompletedKey);
  }
  
  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // Method to check if user should be automatically logged out
  Future<bool> shouldAutoLogout() async {
    final token = await getToken();
    final userData = await getUserData();
    
    // If no token or user data, should logout
    if (token == null || token.isEmpty || userData == null) {
      return true;
    }
    
    // For now, we'll rely on the server to tell us if the token is expired
    // This method can be extended in the future to check token expiration locally
    return false;
  }
} 