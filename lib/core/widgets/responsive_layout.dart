import 'package:flutter/material.dart';
import '../utils/responsive_utils.dart';

class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;
  final Widget? smallDesktop;

  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
    this.smallDesktop,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = ResponsiveUtils.getScreenSize(context);
    
    switch (screenSize) {
      case ScreenSize.mobile:
        return mobile;
      case ScreenSize.tablet:
        return tablet ?? mobile;
      case ScreenSize.smallDesktop:
        return smallDesktop ?? tablet ?? mobile;
      case ScreenSize.desktop:
        return desktop ?? smallDesktop ?? tablet ?? mobile;
    }
  }
}

class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, ScreenSize screenSize) builder;

  const ResponsiveBuilder({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = ResponsiveUtils.getScreenSize(context);
    return builder(context, screenSize);
  }
}

class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double? maxWidth;
  final EdgeInsets? padding;
  final AlignmentGeometry? alignment;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth,
    this.padding,
    this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = ResponsiveUtils.getScreenSize(context);
    final responsivePadding = ResponsiveUtils.getResponsivePadding(context);
    
    double? effectiveMaxWidth;
    switch (screenSize) {
      case ScreenSize.mobile:
        effectiveMaxWidth = maxWidth ?? double.infinity;
        break;
      case ScreenSize.tablet:
        effectiveMaxWidth = maxWidth ?? 600;
        break;
      case ScreenSize.smallDesktop:
        effectiveMaxWidth = maxWidth ?? 800;
        break;
      case ScreenSize.desktop:
        effectiveMaxWidth = maxWidth ?? 1200;
        break;
    }

    return Container(
      width: double.infinity,
      alignment: alignment ?? Alignment.center,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: effectiveMaxWidth,
        ),
        child: Padding(
          padding: padding ?? responsivePadding,
          child: child,
        ),
      ),
    );
  }
}

class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final double? childAspectRatio;
  final double? crossAxisSpacing;
  final double? mainAxisSpacing;

  const ResponsiveGrid({
    super.key,
    required this.children,
    this.childAspectRatio,
    this.crossAxisSpacing,
    this.mainAxisSpacing,
  });

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = ResponsiveUtils.getResponsiveGridCrossAxisCount(context);
    final responsiveSpacing = ResponsiveUtils.getResponsiveSpacing(
      context,
      mobile: 12,
      tablet: 16,
      desktop: 20,
    );

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: crossAxisCount,
      crossAxisSpacing: crossAxisSpacing ?? responsiveSpacing,
      mainAxisSpacing: mainAxisSpacing ?? responsiveSpacing,
      childAspectRatio: childAspectRatio ?? (ResponsiveUtils.isMobile(context) ? 1.2 : 1.4),
      children: children,
    );
  }
}

class ResponsiveRow extends StatelessWidget {
  final List<Widget> children;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;
  final double? spacing;

  const ResponsiveRow({
    super.key,
    required this.children,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.spacing,
  });

  @override
  Widget build(BuildContext context) {
    final responsiveSpacing = ResponsiveUtils.getResponsiveSpacing(
      context,
      mobile: 8,
      tablet: 12,
      desktop: 16,
    );

    return Row(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children.asMap().entries.map((entry) {
        final index = entry.key;
        final child = entry.value;
        
        if (index == children.length - 1) {
          return child;
        }
        
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            child,
            SizedBox(width: spacing ?? responsiveSpacing),
          ],
        );
      }).toList(),
    );
  }
}

class ResponsiveColumn extends StatelessWidget {
  final List<Widget> children;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;
  final double? spacing;

  const ResponsiveColumn({
    super.key,
    required this.children,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.spacing,
  });

  @override
  Widget build(BuildContext context) {
    final responsiveSpacing = ResponsiveUtils.getResponsiveSpacing(
      context,
      mobile: 8,
      tablet: 12,
      desktop: 16,
    );

    return Column(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children.asMap().entries.map((entry) {
        final index = entry.key;
        final child = entry.value;
        
        if (index == children.length - 1) {
          return child;
        }
        
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            child,
            SizedBox(height: spacing ?? responsiveSpacing),
          ],
        );
      }).toList(),
    );
  }
} 