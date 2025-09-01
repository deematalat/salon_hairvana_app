import 'package:flutter/material.dart';

class ResponsiveUtils {
  static const double _mobileBreakpoint = 600;
  static const double _tabletBreakpoint = 900;
  static const double _desktopBreakpoint = 1200;

  /// Get screen size category
  static ScreenSize getScreenSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    if (width < _mobileBreakpoint) {
      return ScreenSize.mobile;
    } else if (width < _tabletBreakpoint) {
      return ScreenSize.tablet;
    } else if (width < _desktopBreakpoint) {
      return ScreenSize.smallDesktop;
    } else {
      return ScreenSize.desktop;
    }
  }

  /// Check if current screen is mobile
  static bool isMobile(BuildContext context) {
    return getScreenSize(context) == ScreenSize.mobile;
  }

  /// Check if current screen is tablet
  static bool isTablet(BuildContext context) {
    return getScreenSize(context) == ScreenSize.tablet;
  }

  /// Check if current screen is desktop
  static bool isDesktop(BuildContext context) {
    final screenSize = getScreenSize(context);
    return screenSize == ScreenSize.smallDesktop || screenSize == ScreenSize.desktop;
  }

  /// Get responsive padding based on screen size
  static EdgeInsets getResponsivePadding(BuildContext context) {
    final screenSize = getScreenSize(context);
    
    switch (screenSize) {
      case ScreenSize.mobile:
        return const EdgeInsets.all(16);
      case ScreenSize.tablet:
        return const EdgeInsets.all(24);
      case ScreenSize.smallDesktop:
        return const EdgeInsets.all(32);
      case ScreenSize.desktop:
        return const EdgeInsets.all(40);
    }
  }

  /// Get responsive horizontal padding
  static EdgeInsets getResponsiveHorizontalPadding(BuildContext context) {
    final screenSize = getScreenSize(context);
    
    switch (screenSize) {
      case ScreenSize.mobile:
        return const EdgeInsets.symmetric(horizontal: 16);
      case ScreenSize.tablet:
        return const EdgeInsets.symmetric(horizontal: 24);
      case ScreenSize.smallDesktop:
        return const EdgeInsets.symmetric(horizontal: 32);
      case ScreenSize.desktop:
        return const EdgeInsets.symmetric(horizontal: 40);
    }
  }

  /// Get responsive card width
  static double getResponsiveCardWidth(BuildContext context) {
    final screenSize = getScreenSize(context);
    final screenWidth = MediaQuery.of(context).size.width;
    
    switch (screenSize) {
      case ScreenSize.mobile:
        return screenWidth * 0.9;
      case ScreenSize.tablet:
        return screenWidth * 0.7;
      case ScreenSize.smallDesktop:
        return screenWidth * 0.5;
      case ScreenSize.desktop:
        return screenWidth * 0.4;
    }
  }

  /// Get responsive grid cross axis count
  static int getResponsiveGridCrossAxisCount(BuildContext context) {
    final screenSize = getScreenSize(context);
    
    switch (screenSize) {
      case ScreenSize.mobile:
        return 1;
      case ScreenSize.tablet:
        return 2;
      case ScreenSize.smallDesktop:
        return 3;
      case ScreenSize.desktop:
        return 4;
    }
  }

  /// Get responsive font size
  static double getResponsiveFontSize(BuildContext context, {
    required double mobile,
    required double tablet,
    required double desktop,
  }) {
    final screenSize = getScreenSize(context);
    
    switch (screenSize) {
      case ScreenSize.mobile:
        return mobile;
      case ScreenSize.tablet:
        return tablet;
      case ScreenSize.smallDesktop:
      case ScreenSize.desktop:
        return desktop;
    }
  }

  /// Get responsive spacing
  static double getResponsiveSpacing(BuildContext context, {
    required double mobile,
    required double tablet,
    required double desktop,
  }) {
    final screenSize = getScreenSize(context);
    
    switch (screenSize) {
      case ScreenSize.mobile:
        return mobile;
      case ScreenSize.tablet:
        return tablet;
      case ScreenSize.smallDesktop:
      case ScreenSize.desktop:
        return desktop;
    }
  }

  /// Get responsive border radius
  static BorderRadius getResponsiveBorderRadius(BuildContext context) {
    final screenSize = getScreenSize(context);
    
    switch (screenSize) {
      case ScreenSize.mobile:
        return BorderRadius.circular(12);
      case ScreenSize.tablet:
        return BorderRadius.circular(16);
      case ScreenSize.smallDesktop:
      case ScreenSize.desktop:
        return BorderRadius.circular(20);
    }
  }

  /// Get responsive icon size
  static double getResponsiveIconSize(BuildContext context) {
    final screenSize = getScreenSize(context);
    
    switch (screenSize) {
      case ScreenSize.mobile:
        return 24;
      case ScreenSize.tablet:
        return 28;
      case ScreenSize.smallDesktop:
      case ScreenSize.desktop:
        return 32;
    }
  }

  /// Get responsive button height
  static double getResponsiveButtonHeight(BuildContext context) {
    final screenSize = getScreenSize(context);
    
    switch (screenSize) {
      case ScreenSize.mobile:
        return 48;
      case ScreenSize.tablet:
        return 56;
      case ScreenSize.smallDesktop:
      case ScreenSize.desktop:
        return 64;
    }
  }

  /// Get responsive text field height
  static double getResponsiveTextFieldHeight(BuildContext context) {
    final screenSize = getScreenSize(context);
    
    switch (screenSize) {
      case ScreenSize.mobile:
        return 48;
      case ScreenSize.tablet:
        return 56;
      case ScreenSize.smallDesktop:
      case ScreenSize.desktop:
        return 64;
    }
  }
}

enum ScreenSize {
  mobile,
  tablet,
  smallDesktop,
  desktop,
} 