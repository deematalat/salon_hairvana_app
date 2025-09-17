import 'package:flutter/material.dart';

/// Modern color palette for Hairvana Salon Manager
class AppColors {
  // Primary Brand Colors
  static const Color primary = Color(0xFF6366F1); // Modern indigo
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color primaryDark = Color(0xFF4F46E5);
  
  // Secondary Colors
  static const Color secondary = Color(0xFFEC4899); // Modern pink
  static const Color secondaryLight = Color(0xFFF472B6);
  static const Color secondaryDark = Color(0xFFDB2777);
  
  // Accent Colors
  static const Color accent = Color(0xFF10B981); // Modern emerald
  static const Color accentLight = Color(0xFF34D399);
  static const Color accentDark = Color(0xFF059669);
  
  // Neutral Colors - Light Mode
  static const Color backgroundLight = Color(0xFFFAFAFA);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceVariantLight = Color(0xFFF8F9FA);
  static const Color outlineLight = Color(0xFFE5E7EB);
  static const Color outlineVariantLight = Color(0xFFF3F4F6);
  
  // Text Colors - Light Mode
  static const Color onBackgroundLight = Color(0xFF111827);
  static const Color onSurfaceLight = Color(0xFF111827);
  static const Color onSurfaceVariantLight = Color(0xFF6B7280);
  static const Color onPrimaryLight = Color(0xFFFFFFFF);
  
  // Neutral Colors - Dark Mode
  static const Color backgroundDark = Color(0xFF0F0F0F);
  static const Color surfaceDark = Color(0xFF1A1A1A);
  static const Color surfaceVariantDark = Color(0xFF262626);
  static const Color outlineDark = Color(0xFF404040);
  static const Color outlineVariantDark = Color(0xFF333333);
  
  // Text Colors - Dark Mode
  static const Color onBackgroundDark = Color(0xFFF9FAFB);
  static const Color onSurfaceDark = Color(0xFFF9FAFB);
  static const Color onSurfaceVariantDark = Color(0xFFD1D5DB);
  static const Color onPrimaryDark = Color(0xFF000000);
  
  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
  
  // Gradient Colors
  static const List<Color> primaryGradient = [
    Color(0xFF6366F1),
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
  ];
  
  static const List<Color> secondaryGradient = [
    Color(0xFF10B981),
    Color(0xFF06B6D4),
    Color(0xFF3B82F6),
  ];
  
  static const List<Color> surfaceGradient = [
    Color(0xFFF8FAFC),
    Color(0xFFF1F5F9),
  ];
  
  static const List<Color> surfaceGradientDark = [
    Color(0xFF1A1A1A),
    Color(0xFF262626),
  ];
  
  // Shadow Colors
  static const Color shadowLight = Color(0x1A000000);
  static const Color shadowMedium = Color(0x33000000);
  static const Color shadowDark = Color(0x4D000000);
  
  static const Color shadowDarkMode = Color(0x1AFFFFFF);
  
  // Helper methods
  static Color getBackgroundColor(bool isDark) => isDark ? backgroundDark : backgroundLight;
  static Color getSurfaceColor(bool isDark) => isDark ? surfaceDark : surfaceLight;
  static Color getSurfaceVariantColor(bool isDark) => isDark ? surfaceVariantDark : surfaceVariantLight;
  static Color getOutlineColor(bool isDark) => isDark ? outlineDark : outlineLight;
  static Color getOnBackgroundColor(bool isDark) => isDark ? onBackgroundDark : onBackgroundLight;
  static Color getOnSurfaceColor(bool isDark) => isDark ? onSurfaceDark : onSurfaceLight;
  static Color getOnSurfaceVariantColor(bool isDark) => isDark ? onSurfaceVariantDark : onSurfaceVariantLight;
}
