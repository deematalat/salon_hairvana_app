import 'package:flutter/material.dart';

/// Consistent spacing system for the app
class AppSpacing {
  // Base spacing unit (4px)
  static const double baseUnit = 4.0;
  
  // Spacing scale
  static const double xs = baseUnit * 1; // 4px
  static const double sm = baseUnit * 2; // 8px
  static const double md = baseUnit * 3; // 12px
  static const double lg = baseUnit * 4; // 16px
  static const double xl = baseUnit * 5; // 20px
  static const double xxl = baseUnit * 6; // 24px
  static const double xxxl = baseUnit * 8; // 32px
  static const double huge = baseUnit * 12; // 48px
  
  // Common spacing patterns
  static const EdgeInsets screenPadding = EdgeInsets.all(lg);
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);
  static const EdgeInsets sectionPadding = EdgeInsets.symmetric(vertical: xl);
  static const EdgeInsets listItemPadding = EdgeInsets.symmetric(horizontal: lg, vertical: md);
  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(horizontal: xl, vertical: md);
  static const EdgeInsets inputPadding = EdgeInsets.symmetric(horizontal: lg, vertical: md);
  
  // Border radius scale
  static const double radiusXs = 4.0;
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 20.0;
  static const double radiusXxl = 24.0;
  static const double radiusRound = 999.0;
  
  // Common border radius patterns
  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(radiusMd));
  static const BorderRadius buttonRadius = BorderRadius.all(Radius.circular(radiusSm));
  static const BorderRadius inputRadius = BorderRadius.all(Radius.circular(radiusSm));
  static const BorderRadius chipRadius = BorderRadius.all(Radius.circular(radiusRound));
  
  // Elevation scale
  static const double elevationNone = 0.0;
  static const double elevationXs = 1.0;
  static const double elevationSm = 2.0;
  static const double elevationMd = 4.0;
  static const double elevationLg = 8.0;
  static const double elevationXl = 16.0;
  static const double elevationXxl = 24.0;
}
