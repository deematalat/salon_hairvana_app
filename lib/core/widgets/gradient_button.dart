import 'package:flutter/material.dart';
import '../utils/responsive_utils.dart';

class GradientButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isEnabled;
  final IconData? icon;
  final Color? gradientStartColor;
  final Color? gradientEndColor;
  final double? width;
  final String? errorText;

  const GradientButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.icon,
    this.gradientStartColor,
    this.gradientEndColor,
    this.width,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final responsiveButtonHeight = ResponsiveUtils.getResponsiveButtonHeight(context);
    final responsiveFontSize = ResponsiveUtils.getResponsiveFontSize(
      context,
      mobile: 16,
      tablet: 18,
      desktop: 20,
    );
    final responsiveBorderRadius = ResponsiveUtils.getResponsiveBorderRadius(context);
    final responsivePadding = ResponsiveUtils.getResponsiveHorizontalPadding(context);

    // Default gradient colors
    final startColor = gradientStartColor ?? theme.colorScheme.primary;
    final endColor = gradientEndColor ?? theme.colorScheme.secondary;

    return Column(
      children: [
        Container(
          width: width ?? double.infinity,
          height: responsiveButtonHeight,
          decoration: BoxDecoration(
            borderRadius: responsiveBorderRadius,
            gradient: isEnabled && !isLoading
                ? LinearGradient(
                    colors: [startColor, endColor],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  )
                : null,
            color: !isEnabled || isLoading
                ? isDarkMode ? Colors.grey[700] : Colors.grey[400]
                : null,
            boxShadow: isEnabled && !isLoading
                ? [
                    BoxShadow(
                      color: startColor.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: responsiveBorderRadius,
              onTap: (isEnabled && !isLoading) ? onPressed : null,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: responsivePadding.horizontal,
                  vertical: ResponsiveUtils.getResponsiveSpacing(context, mobile: 12, tablet: 16, desktop: 20),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isLoading) ...[
                      SizedBox(
                        width: ResponsiveUtils.getResponsiveIconSize(context) * 0.8,
                        height: ResponsiveUtils.getResponsiveIconSize(context) * 0.8,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isDarkMode ? Colors.white : Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, mobile: 12, tablet: 16, desktop: 20)),
                    ] else if (icon != null) ...[
                      Icon(
                        icon,
                        color: isDarkMode ? Colors.white : Colors.white,
                        size: ResponsiveUtils.getResponsiveIconSize(context) * 0.8,
                      ),
                      SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, mobile: 8, tablet: 12, desktop: 16)),
                    ],
                    Text(
                      text,
                      style: TextStyle(
                        fontSize: responsiveFontSize,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        
        // Error message below button
        if (errorText != null) ...[
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 8, tablet: 10, desktop: 12)),
          Container(
            padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context, mobile: 8, tablet: 10, desktop: 12)),
            decoration: BoxDecoration(
              color: theme.colorScheme.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: theme.colorScheme.error.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.error_outline,
                  color: theme.colorScheme.error,
                  size: ResponsiveUtils.getResponsiveIconSize(context) * 0.7,
                ),
                SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, mobile: 8, tablet: 10, desktop: 12)),
                Expanded(
                  child: Text(
                    errorText!,
                    style: TextStyle(
                      fontSize: ResponsiveUtils.getResponsiveFontSize(context, mobile: 12, tablet: 13, desktop: 14),
                      color: theme.colorScheme.error,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
} 