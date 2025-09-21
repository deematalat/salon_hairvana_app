import 'package:flutter/material.dart';
import '../utils/enhanced_responsive_utils.dart';

/// Adaptive form field that changes layout based on screen size
class AdaptiveFormField extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final int? maxLines;
  final int? maxLength;
  final bool enabled;
  final bool readOnly;
  final VoidCallback? onTap;

  const AdaptiveFormField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.validator,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.prefixIcon,
    this.maxLines,
    this.maxLength,
    this.enabled = true,
    this.readOnly = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final screenInfo = EnhancedResponsiveUtils.getScreenInfo(context);
    final responsivePadding = EnhancedResponsiveUtils.getResponsivePadding(
      context,
      mobile: 8.0,
      tablet: 12.0,
      desktop: 16.0,
      largeDesktop: 20.0,
    );
    
    // On mobile, use full width
    if (screenInfo.size == ScreenSize.mobile) {
      return Padding(
        padding: responsivePadding,
        child: TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          obscureText: obscureText,
          maxLines: maxLines,
          maxLength: maxLength,
          enabled: enabled,
          readOnly: readOnly,
          onTap: onTap,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            border: OutlineInputBorder(
              borderRadius: EnhancedResponsiveUtils.getResponsiveBorderRadius(context),
            ),
          ),
        ),
      );
    }
    
    // On larger screens, use row layout with label
    return Padding(
      padding: responsivePadding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: screenInfo.width * 0.2,
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          SizedBox(width: EnhancedResponsiveUtils.getResponsiveSpacing(context)),
          Expanded(
            child: TextFormField(
              controller: controller,
              validator: validator,
              keyboardType: keyboardType,
              obscureText: obscureText,
              maxLines: maxLines,
              maxLength: maxLength,
              enabled: enabled,
              readOnly: readOnly,
              onTap: onTap,
              decoration: InputDecoration(
                hintText: hint,
                prefixIcon: prefixIcon,
                suffixIcon: suffixIcon,
                border: OutlineInputBorder(
                  borderRadius: EnhancedResponsiveUtils.getResponsiveBorderRadius(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Adaptive button that changes size and layout based on screen size
class AdaptiveButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final ButtonStyle? style;
  final bool fullWidth;

  const AdaptiveButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.style,
    this.fullWidth = true,
  });

  @override
  Widget build(BuildContext context) {
    final screenInfo = EnhancedResponsiveUtils.getScreenInfo(context);
    final responsiveHeight = EnhancedResponsiveUtils.getResponsiveButtonHeight(context);
    final responsivePadding = EnhancedResponsiveUtils.getResponsivePadding(
      context,
      mobile: 8.0,
      tablet: 12.0,
      desktop: 16.0,
      largeDesktop: 20.0,
    );
    
    Widget button = ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: style ?? ElevatedButton.styleFrom(
        minimumSize: Size(
          fullWidth ? double.infinity : 0,
          responsiveHeight,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: EnhancedResponsiveUtils.getResponsiveBorderRadius(context),
        ),
      ),
      child: isLoading
          ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon),
                  SizedBox(width: EnhancedResponsiveUtils.getResponsiveSpacing(context, mobile: 4, tablet: 6, desktop: 8)),
                ],
                Text(
                  text,
                  style: TextStyle(
                    fontSize: EnhancedResponsiveUtils.getResponsiveFontSize(
                      context,
                      mobile: 14,
                      tablet: 16,
                      desktop: 18,
                      largeDesktop: 20,
                    ),
                  ),
                ),
              ],
            ),
    );
    
    if (fullWidth) {
      return Padding(
        padding: responsivePadding,
        child: button,
      );
    }
    
    return Padding(
      padding: responsivePadding,
      child: button,
    );
  }
}

/// Adaptive card that changes layout based on screen size
class AdaptiveCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final Color? color;
  final double? elevation;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;

  const AdaptiveCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.color,
    this.elevation,
    this.borderRadius,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final screenInfo = EnhancedResponsiveUtils.getScreenInfo(context);
    final responsivePadding = padding ?? EnhancedResponsiveUtils.getResponsivePadding(
      context,
      mobile: 12.0,
      tablet: 16.0,
      desktop: 20.0,
      largeDesktop: 24.0,
    );
    final responsiveMargin = margin ?? EnhancedResponsiveUtils.getResponsivePadding(
      context,
      mobile: 4.0,
      tablet: 6.0,
      desktop: 8.0,
      largeDesktop: 10.0,
    );
    
    Widget card = Card(
      color: color,
      elevation: elevation ?? (screenInfo.size == ScreenSize.mobile ? 2 : 4),
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius ?? EnhancedResponsiveUtils.getResponsiveBorderRadius(context),
      ),
      child: Padding(
        padding: responsivePadding,
        child: child,
      ),
    );
    
    if (margin != null || responsiveMargin != EdgeInsets.zero) {
      card = Padding(
        padding: responsiveMargin,
        child: card,
      );
    }
    
    if (onTap != null) {
      card = InkWell(
        onTap: onTap,
        borderRadius: borderRadius ?? EnhancedResponsiveUtils.getResponsiveBorderRadius(context),
        child: card,
      );
    }
    
    return card;
  }
}

/// Adaptive list tile with responsive sizing
class AdaptiveListTile extends StatelessWidget {
  final Widget? leading;
  final Widget? title;
  final Widget? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool dense;
  final EdgeInsets? contentPadding;

  const AdaptiveListTile({
    super.key,
    this.leading,
    this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.dense = false,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    final screenInfo = EnhancedResponsiveUtils.getScreenInfo(context);
    final responsiveHeight = EnhancedResponsiveUtils.getResponsiveListTileHeight(context);
    final responsivePadding = contentPadding ?? EdgeInsets.symmetric(
      horizontal: EnhancedResponsiveUtils.getResponsiveSpacing(context, mobile: 16, tablet: 20, desktop: 24),
      vertical: EnhancedResponsiveUtils.getResponsiveSpacing(context, mobile: 8, tablet: 12, desktop: 16),
    );
    
    return Container(
      height: responsiveHeight,
      padding: responsivePadding,
      child: InkWell(
        onTap: onTap,
        borderRadius: EnhancedResponsiveUtils.getResponsiveBorderRadius(context),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              SizedBox(width: EnhancedResponsiveUtils.getResponsiveSpacing(context)),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (title != null) title!,
                  if (subtitle != null) ...[
                    SizedBox(height: EnhancedResponsiveUtils.getResponsiveSpacing(context, mobile: 2, tablet: 4, desktop: 6)),
                    subtitle!,
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              SizedBox(width: EnhancedResponsiveUtils.getResponsiveSpacing(context)),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Adaptive app bar with responsive sizing
class AdaptiveAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? leading;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? elevation;
  final Widget? flexibleSpace;

  const AdaptiveAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions,
    this.automaticallyImplyLeading = true,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation,
    this.flexibleSpace,
  });

  @override
  Widget build(BuildContext context) {
    final screenInfo = EnhancedResponsiveUtils.getScreenInfo(context);
    final responsiveHeight = EnhancedResponsiveUtils.getResponsiveAppBarHeight(context);
    
    return AppBar(
      title: title != null ? Text(title!) : null,
      leading: leading,
      actions: actions,
      automaticallyImplyLeading: automaticallyImplyLeading,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      elevation: elevation,
      flexibleSpace: flexibleSpace,
      toolbarHeight: responsiveHeight,
      centerTitle: screenInfo.size == ScreenSize.mobile,
    );
  }

  @override
  Size get preferredSize {
    // Default to mobile height since we can't access context in preferredSize
    return const Size.fromHeight(56.0);
  }
}
