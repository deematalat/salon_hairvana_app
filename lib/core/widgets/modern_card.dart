import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_shadows.dart';

/// Modern card component with consistent styling
class ModernCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final double? elevation;
  final BorderRadius? borderRadius;
  final bool enableShadow;
  final bool isHoverable;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Border? border;

  const ModernCard({
    Key? key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.elevation,
    this.borderRadius,
    this.enableShadow = true,
    this.isHoverable = false,
    this.onTap,
    this.gradient,
    this.border,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    Widget cardContent = Container(
      padding: padding ?? AppSpacing.cardPadding,
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.cardColor,
        gradient: gradient,
        borderRadius: borderRadius ?? AppSpacing.cardRadius,
        border: border,
        boxShadow: enableShadow 
          ? (elevation != null 
              ? [BoxShadow(
                  color: isDark ? AppColors.shadowDarkMode : AppColors.shadowLight,
                  blurRadius: elevation!,
                  offset: Offset(0, elevation! / 4),
                )]
              : AppShadows.getCardShadow(isDark))
          : null,
      ),
      child: child,
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius ?? AppSpacing.cardRadius,
          child: cardContent,
        ),
      );
    }

    return cardContent;
  }
}

/// Gradient card with modern styling
class GradientCard extends StatelessWidget {
  final Widget child;
  final List<Color> gradientColors;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final bool enableShadow;

  const GradientCard({
    Key? key,
    required this.child,
    required this.gradientColors,
    this.padding,
    this.margin,
    this.borderRadius,
    this.enableShadow = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      padding: padding ?? AppSpacing.cardPadding,
      margin: margin,
      borderRadius: borderRadius ?? AppSpacing.cardRadius,
      enableShadow: enableShadow,
      gradient: LinearGradient(
        colors: gradientColors,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: child,
    );
  }
}

/// Elevated card with more prominent shadow
class ElevatedCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;

  const ElevatedCard({
    Key? key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.borderRadius,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return ModernCard(
      padding: padding ?? AppSpacing.cardPadding,
      margin: margin,
      backgroundColor: backgroundColor ?? theme.cardColor,
      borderRadius: borderRadius ?? AppSpacing.cardRadius,
      elevation: AppSpacing.elevationLg,
      enableShadow: true,
      onTap: onTap,
      child: child,
    );
  }
}
