import 'package:flutter/material.dart';
import '../utils/enhanced_responsive_utils.dart';

/// Enhanced responsive layout widget with better adaptive design
class EnhancedResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;
  final Widget? largeDesktop;

  const EnhancedResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
    this.largeDesktop,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = EnhancedResponsiveUtils.getScreenInfo(context).size;
    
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
}

/// Enhanced responsive builder with screen info
class EnhancedResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, ScreenInfo screenInfo) builder;

  const EnhancedResponsiveBuilder({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    final screenInfo = EnhancedResponsiveUtils.getScreenInfo(context);
    return builder(context, screenInfo);
  }
}

/// Enhanced responsive container with better constraints
class EnhancedResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double? maxWidth;
  final EdgeInsets? padding;
  final AlignmentGeometry? alignment;
  final bool centerContent;

  const EnhancedResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth,
    this.padding,
    this.alignment,
    this.centerContent = true,
  });

  @override
  Widget build(BuildContext context) {
    final screenInfo = EnhancedResponsiveUtils.getScreenInfo(context);
    final responsiveMaxWidth = maxWidth ?? EnhancedResponsiveUtils.getResponsiveMaxWidth(context);
    final responsivePadding = padding ?? EnhancedResponsiveUtils.getResponsivePadding(context);
    
    Widget content = child;
    
    if (centerContent) {
      content = Center(child: content);
    }
    
    return Container(
      width: double.infinity,
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: responsiveMaxWidth),
        child: Padding(
          padding: responsivePadding,
          child: content,
        ),
      ),
    );
  }
}

/// Enhanced responsive grid with better adaptive behavior
class EnhancedResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final double? childAspectRatio;
  final double? crossAxisSpacing;
  final double? mainAxisSpacing;
  final int? mobileColumns;
  final int? tabletColumns;
  final int? desktopColumns;
  final int? largeDesktopColumns;

  const EnhancedResponsiveGrid({
    super.key,
    required this.children,
    this.childAspectRatio,
    this.crossAxisSpacing,
    this.mainAxisSpacing,
    this.mobileColumns,
    this.tabletColumns,
    this.desktopColumns,
    this.largeDesktopColumns,
  });

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = EnhancedResponsiveUtils.getResponsiveColumns(
      context,
      mobile: mobileColumns ?? 1,
      tablet: tabletColumns ?? 2,
      desktop: desktopColumns ?? 3,
      largeDesktop: largeDesktopColumns ?? 4,
    );
    
    final responsiveSpacing = EnhancedResponsiveUtils.getResponsiveSpacing(context);
    
    // Adaptive child aspect ratio
    final adaptiveChildAspectRatio = childAspectRatio != null ? childAspectRatio! : 
        EnhancedResponsiveUtils.responsive(
          context,
          mobile: 1.1,
          tablet: 1.2,
          desktop: 1.3,
          largeDesktop: 1.4,
        );

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: crossAxisCount,
      crossAxisSpacing: crossAxisSpacing ?? responsiveSpacing,
      mainAxisSpacing: mainAxisSpacing ?? responsiveSpacing,
      childAspectRatio: adaptiveChildAspectRatio,
      children: children,
    );
  }
}

/// Responsive list view with adaptive layouts
class EnhancedResponsiveListView extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsets? padding;
  final double? spacing;
  final ScrollPhysics? physics;

  const EnhancedResponsiveListView({
    super.key,
    required this.children,
    this.padding,
    this.spacing,
    this.physics,
  });

  @override
  Widget build(BuildContext context) {
    final responsivePadding = padding ?? EnhancedResponsiveUtils.getResponsivePadding(context);
    final responsiveSpacing = spacing ?? EnhancedResponsiveUtils.getResponsiveSpacing(context);
    
    return ListView.separated(
      padding: responsivePadding,
      physics: physics ?? const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: children.length,
      separatorBuilder: (context, index) => SizedBox(height: responsiveSpacing),
      itemBuilder: (context, index) => children[index],
    );
  }
}

/// Responsive dialog with adaptive sizing
class EnhancedResponsiveDialog extends StatelessWidget {
  final Widget child;
  final String? title;
  final List<Widget>? actions;
  final bool barrierDismissible;
  final Color? backgroundColor;

  const EnhancedResponsiveDialog({
    super.key,
    required this.child,
    this.title,
    this.actions,
    this.barrierDismissible = true,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsiveDialogWidth = EnhancedResponsiveUtils.getResponsiveDialogWidth(context);
    final responsiveBorderRadius = EnhancedResponsiveUtils.getResponsiveBorderRadius(context);
    
    return Dialog(
      backgroundColor: backgroundColor ?? theme.dialogBackgroundColor,
      shape: RoundedRectangleBorder(borderRadius: responsiveBorderRadius),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: responsiveDialogWidth,
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null) ...[
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  title!,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Divider(height: 1),
            ],
            Flexible(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: child,
                ),
              ),
            ),
            if (actions != null && actions!.isNotEmpty) ...[
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: actions!,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Responsive bottom sheet with adaptive sizing
class EnhancedResponsiveBottomSheet extends StatelessWidget {
  final Widget child;
  final String? title;
  final bool isScrollControlled;
  final bool showDragHandle;

  const EnhancedResponsiveBottomSheet({
    super.key,
    required this.child,
    this.title,
    this.isScrollControlled = true,
    this.showDragHandle = true,
  });

  @override
  Widget build(BuildContext context) {
    final screenInfo = EnhancedResponsiveUtils.getScreenInfo(context);
    final responsivePadding = EnhancedResponsiveUtils.getResponsivePadding(context);
    
    return Container(
      constraints: BoxConstraints(
        maxHeight: screenInfo.height * (screenInfo.isLandscape ? 0.9 : 0.8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDragHandle)
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          if (title != null)
            Padding(
              padding: responsivePadding,
              child: Text(
                title!,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          Flexible(
            child: SingleChildScrollView(
              child: Padding(
                padding: responsivePadding,
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Responsive navigation rail for desktop layouts
class EnhancedResponsiveNavigationRail extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int>? onDestinationSelected;
  final List<NavigationRailDestination> destinations;
  final Widget? leading;
  final Widget? trailing;

  const EnhancedResponsiveNavigationRail({
    super.key,
    required this.selectedIndex,
    this.onDestinationSelected,
    required this.destinations,
    this.leading,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final screenInfo = EnhancedResponsiveUtils.getScreenInfo(context);
    final responsiveDrawerWidth = EnhancedResponsiveUtils.getResponsiveDrawerWidth(context);
    
    if (!screenInfo.isLandscape && !EnhancedResponsiveUtils.isDesktop(context)) {
      return const SizedBox.shrink();
    }
    
    return SizedBox(
      width: responsiveDrawerWidth,
      child: NavigationRail(
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        destinations: destinations,
        leading: leading,
        trailing: trailing,
        labelType: screenInfo.width > 1200 
            ? NavigationRailLabelType.all 
            : NavigationRailLabelType.selected,
      ),
    );
  }
}
