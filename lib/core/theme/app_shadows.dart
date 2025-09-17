import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_spacing.dart';

/// Modern shadow system for depth and elevation
class AppShadows {
  
  // Light mode shadows
  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: AppColors.shadowLight,
      blurRadius: AppSpacing.elevationMd,
      offset: const Offset(0, 2),
      spreadRadius: 0,
    ),
  ];
  
  static List<BoxShadow> get cardShadowHover => [
    BoxShadow(
      color: AppColors.shadowLight,
      blurRadius: AppSpacing.elevationLg,
      offset: const Offset(0, 4),
      spreadRadius: 0,
    ),
  ];
  
  static List<BoxShadow> get cardShadowPressed => [
    BoxShadow(
      color: AppColors.shadowLight,
      blurRadius: AppSpacing.elevationSm,
      offset: const Offset(0, 1),
      spreadRadius: 0,
    ),
  ];
  
  static List<BoxShadow> get elevatedCardShadow => [
    BoxShadow(
      color: AppColors.shadowMedium,
      blurRadius: AppSpacing.elevationLg,
      offset: const Offset(0, 8),
      spreadRadius: 0,
    ),
  ];
  
  static List<BoxShadow> get buttonShadow => [
    BoxShadow(
      color: AppColors.shadowLight,
      blurRadius: AppSpacing.elevationSm,
      offset: const Offset(0, 2),
      spreadRadius: 0,
    ),
  ];
  
  static List<BoxShadow> get buttonShadowPressed => [
    BoxShadow(
      color: AppColors.shadowLight,
      blurRadius: AppSpacing.elevationXs,
      offset: const Offset(0, 1),
      spreadRadius: 0,
    ),
  ];
  
  static List<BoxShadow> get floatingActionButtonShadow => [
    BoxShadow(
      color: AppColors.shadowMedium,
      blurRadius: AppSpacing.elevationXl,
      offset: const Offset(0, 8),
      spreadRadius: 0,
    ),
  ];
  
  static List<BoxShadow> get dialogShadow => [
    BoxShadow(
      color: AppColors.shadowDark,
      blurRadius: AppSpacing.elevationXxl,
      offset: const Offset(0, 16),
      spreadRadius: 0,
    ),
  ];
  
  // Dark mode shadows
  static List<BoxShadow> get cardShadowDark => [
    BoxShadow(
      color: AppColors.shadowDarkMode,
      blurRadius: AppSpacing.elevationMd,
      offset: const Offset(0, 2),
      spreadRadius: 0,
    ),
  ];
  
  static List<BoxShadow> get cardShadowHoverDark => [
    BoxShadow(
      color: AppColors.shadowDarkMode,
      blurRadius: AppSpacing.elevationLg,
      offset: const Offset(0, 4),
      spreadRadius: 0,
    ),
  ];
  
  static List<BoxShadow> get elevatedCardShadowDark => [
    BoxShadow(
      color: AppColors.shadowDarkMode,
      blurRadius: AppSpacing.elevationLg,
      offset: const Offset(0, 8),
      spreadRadius: 0,
    ),
  ];
  
  static List<BoxShadow> get buttonShadowDark => [
    BoxShadow(
      color: AppColors.shadowDarkMode,
      blurRadius: AppSpacing.elevationSm,
      offset: const Offset(0, 2),
      spreadRadius: 0,
    ),
  ];
  
  static List<BoxShadow> get floatingActionButtonShadowDark => [
    BoxShadow(
      color: AppColors.shadowDarkMode,
      blurRadius: AppSpacing.elevationXl,
      offset: const Offset(0, 8),
      spreadRadius: 0,
    ),
  ];
  
  static List<BoxShadow> get dialogShadowDark => [
    BoxShadow(
      color: AppColors.shadowDarkMode,
      blurRadius: AppSpacing.elevationXxl,
      offset: const Offset(0, 16),
      spreadRadius: 0,
    ),
  ];
  
  // Helper method to get appropriate shadows based on theme
  static List<BoxShadow> getCardShadow(bool isDark) => isDark ? cardShadowDark : cardShadow;
  static List<BoxShadow> getCardShadowHover(bool isDark) => isDark ? cardShadowHoverDark : cardShadowHover;
  static List<BoxShadow> getElevatedCardShadow(bool isDark) => isDark ? elevatedCardShadowDark : elevatedCardShadow;
  static List<BoxShadow> getButtonShadow(bool isDark) => isDark ? buttonShadowDark : buttonShadow;
  static List<BoxShadow> getFloatingActionButtonShadow(bool isDark) => isDark ? floatingActionButtonShadowDark : floatingActionButtonShadow;
  static List<BoxShadow> getDialogShadow(bool isDark) => isDark ? dialogShadowDark : dialogShadow;
}
