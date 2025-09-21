import 'package:flutter/material.dart';

/// Enhanced responsive utilities with better adaptive design support
class EnhancedResponsiveUtils {
  // Breakpoints following Material Design 3 guidelines
  static const double _mobileBreakpoint = 600;
  static const double _tabletBreakpoint = 840;
  static const double _desktopBreakpoint = 1200;
  static const double _largeDesktopBreakpoint = 1600;

  /// Get comprehensive screen information
  static ScreenInfo getScreenInfo(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final size = mediaQuery.size;
    final orientation = mediaQuery.orientation;
    
    return ScreenInfo(
      size: _getScreenSize(size.width),
      orientation: orientation,
      width: size.width,
      height: size.height,
      devicePixelRatio: mediaQuery.devicePixelRatio,
      textScaleFactor: mediaQuery.textScaleFactor,
      isLandscape: orientation == Orientation.landscape,
      isPortrait: orientation == Orientation.portrait,
    );
  }

  static ScreenSize _getScreenSize(double width) {
    if (width < _mobileBreakpoint) {
      return ScreenSize.mobile;
    } else if (width < _tabletBreakpoint) {
      return ScreenSize.tablet;
    } else if (width < _desktopBreakpoint) {
      return ScreenSize.desktop;
    } else {
      return ScreenSize.largeDesktop;
    }
  }

  /// Get responsive value based on screen size
  static T responsive<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    T? desktop,
    T? largeDesktop,
  }) {
    final screenSize = getScreenInfo(context).size;
    
    switch (screenSize) {
      case ScreenSize.mobile:
        return mobile;
      case ScreenSize.tablet:
        return tablet ?? mobile;
      case ScreenSize.desktop:
        return desktop ?? tablet ?? mobile;
      case ScreenSize.largeDesktop:
        return largeDesktop ?? desktop ?? tablet ?? mobile;
    }
  }

  /// Get responsive value based on orientation
  static T orientationResponsive<T>(
    BuildContext context, {
    required T portrait,
    required T landscape,
  }) {
    final isLandscape = getScreenInfo(context).isLandscape;
    return isLandscape ? landscape : portrait;
  }

  /// Get responsive grid columns
  static int getResponsiveColumns(BuildContext context, {
    int mobile = 1,
    int tablet = 2,
    int desktop = 3,
    int largeDesktop = 4,
  }) {
    return responsive(
      context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
      largeDesktop: largeDesktop,
    );
  }

  /// Get responsive spacing
  static double getResponsiveSpacing(BuildContext context, {
    double mobile = 8.0,
    double tablet = 12.0,
    double desktop = 16.0,
    double largeDesktop = 20.0,
  }) {
    return responsive(
      context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
      largeDesktop: largeDesktop,
    );
  }

  /// Get responsive padding
  static EdgeInsets getResponsivePadding(BuildContext context, {
    double mobile = 16.0,
    double tablet = 24.0,
    double desktop = 32.0,
    double largeDesktop = 40.0,
  }) {
    final padding = responsive(
      context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
      largeDesktop: largeDesktop,
    );
    return EdgeInsets.all(padding);
  }

  /// Get responsive horizontal padding
  static EdgeInsets getResponsiveHorizontalPadding(BuildContext context, {
    double mobile = 16.0,
    double tablet = 24.0,
    double desktop = 32.0,
    double largeDesktop = 40.0,
  }) {
    final padding = responsive(
      context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
      largeDesktop: largeDesktop,
    );
    return EdgeInsets.symmetric(horizontal: padding);
  }

  /// Get responsive font size
  static double getResponsiveFontSize(BuildContext context, {
    double mobile = 14.0,
    double tablet = 16.0,
    double desktop = 18.0,
    double largeDesktop = 20.0,
  }) {
    return responsive(
      context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
      largeDesktop: largeDesktop,
    );
  }

  /// Get responsive icon size
  static double getResponsiveIconSize(BuildContext context, {
    double mobile = 24.0,
    double tablet = 28.0,
    double desktop = 32.0,
    double largeDesktop = 36.0,
  }) {
    return responsive(
      context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
      largeDesktop: largeDesktop,
    );
  }

  /// Get responsive border radius
  static BorderRadius getResponsiveBorderRadius(BuildContext context, {
    double mobile = 8.0,
    double tablet = 12.0,
    double desktop = 16.0,
    double largeDesktop = 20.0,
  }) {
    final radius = responsive(
      context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
      largeDesktop: largeDesktop,
    );
    return BorderRadius.circular(radius);
  }

  /// Get responsive button height
  static double getResponsiveButtonHeight(BuildContext context, {
    double mobile = 48.0,
    double tablet = 56.0,
    double desktop = 64.0,
    double largeDesktop = 72.0,
  }) {
    return responsive(
      context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
      largeDesktop: largeDesktop,
    );
  }

  /// Get responsive card width
  static double getResponsiveCardWidth(BuildContext context, {
    double mobile = 0.9,
    double tablet = 0.7,
    double desktop = 0.5,
    double largeDesktop = 0.4,
  }) {
    final widthFactor = responsive(
      context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
      largeDesktop: largeDesktop,
    );
    return MediaQuery.of(context).size.width * widthFactor;
  }

  /// Get responsive max width for content
  static double getResponsiveMaxWidth(BuildContext context, {
    double mobile = double.infinity,
    double tablet = 600,
    double desktop = 800,
    double largeDesktop = 1200,
  }) {
    return responsive(
      context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
      largeDesktop: largeDesktop,
    );
  }

  /// Check if screen is mobile
  static bool isMobile(BuildContext context) {
    return getScreenInfo(context).size == ScreenSize.mobile;
  }

  /// Check if screen is tablet
  static bool isTablet(BuildContext context) {
    return getScreenInfo(context).size == ScreenSize.tablet;
  }

  /// Check if screen is desktop
  static bool isDesktop(BuildContext context) {
    final size = getScreenInfo(context).size;
    return size == ScreenSize.desktop || size == ScreenSize.largeDesktop;
  }

  /// Check if screen is large desktop
  static bool isLargeDesktop(BuildContext context) {
    return getScreenInfo(context).size == ScreenSize.largeDesktop;
  }

  /// Get responsive dialog width
  static double getResponsiveDialogWidth(BuildContext context) {
    final screenInfo = getScreenInfo(context);
    final maxWidth = screenInfo.width * 0.9;
    
    return responsive(
      context,
      mobile: maxWidth,
      tablet: 600,
      desktop: 700,
      largeDesktop: 800,
    );
  }

  /// Get responsive list tile height
  static double getResponsiveListTileHeight(BuildContext context, {
    double mobile = 56.0,
    double tablet = 64.0,
    double desktop = 72.0,
    double largeDesktop = 80.0,
  }) {
    return responsive(
      context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
      largeDesktop: largeDesktop,
    );
  }

  /// Get responsive app bar height
  static double getResponsiveAppBarHeight(BuildContext context, {
    double mobile = 56.0,
    double tablet = 64.0,
    double desktop = 72.0,
    double largeDesktop = 80.0,
  }) {
    return responsive(
      context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
      largeDesktop: largeDesktop,
    );
  }

  /// Get responsive drawer width
  static double getResponsiveDrawerWidth(BuildContext context, {
    double mobile = 304.0,
    double tablet = 320.0,
    double desktop = 360.0,
    double largeDesktop = 400.0,
  }) {
    return responsive(
      context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
      largeDesktop: largeDesktop,
    );
  }
}

/// Enhanced screen size enum
enum ScreenSize {
  mobile,
  tablet,
  desktop,
  largeDesktop,
}

/// Comprehensive screen information
class ScreenInfo {
  final ScreenSize size;
  final Orientation orientation;
  final double width;
  final double height;
  final double devicePixelRatio;
  final double textScaleFactor;
  final bool isLandscape;
  final bool isPortrait;

  ScreenInfo({
    required this.size,
    required this.orientation,
    required this.width,
    required this.height,
    required this.devicePixelRatio,
    required this.textScaleFactor,
    required this.isLandscape,
    required this.isPortrait,
  });

  @override
  String toString() {
    return 'ScreenInfo(size: $size, orientation: $orientation, width: $width, height: $height)';
  }
}

