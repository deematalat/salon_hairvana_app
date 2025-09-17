import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_shadows.dart';

/// Modern button component with consistent styling
class ModernButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isEnabled;
  final IconData? icon;
  final ModernButtonType type;
  final ModernButtonSize size;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? width;
  final String? errorText;

  const ModernButton({
    Key? key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.icon,
    this.type = ModernButtonType.primary,
    this.size = ModernButtonSize.medium,
    this.backgroundColor,
    this.foregroundColor,
    this.width,
    this.errorText,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final buttonStyle = _getButtonStyle(context, isDark);
    final buttonSize = _getButtonSize();
    
    Widget button = _buildButton(context, buttonStyle, buttonSize);
    
    if (width != null) {
      button = SizedBox(
        width: width,
        child: button,
      );
    }
    
    return button;
  }

  ButtonStyle _getButtonStyle(BuildContext context, bool isDark) {
    final theme = Theme.of(context);
    
    switch (type) {
      case ModernButtonType.primary:
        return ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? AppColors.primary,
          foregroundColor: foregroundColor ?? Colors.white,
          elevation: 0,
          shadowColor: AppColors.shadowLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
          padding: _getButtonPadding(),
        );
        
      case ModernButtonType.secondary:
        return OutlinedButton.styleFrom(
          foregroundColor: foregroundColor ?? AppColors.primary,
          side: BorderSide(color: AppColors.primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
          padding: _getButtonPadding(),
        );
        
      case ModernButtonType.text:
        return TextButton.styleFrom(
          foregroundColor: foregroundColor ?? AppColors.primary,
          padding: _getButtonPadding(),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
        );
        
      case ModernButtonType.success:
        return ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? AppColors.success,
          foregroundColor: foregroundColor ?? Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
          padding: _getButtonPadding(),
        );
        
      case ModernButtonType.danger:
        return ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? AppColors.error,
          foregroundColor: foregroundColor ?? Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
          padding: _getButtonPadding(),
        );
    }
  }

  EdgeInsetsGeometry _getButtonPadding() {
    switch (size) {
      case ModernButtonSize.small:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        );
      case ModernButtonSize.medium:
        return AppSpacing.buttonPadding;
      case ModernButtonSize.large:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacing.xxl,
          vertical: AppSpacing.lg,
        );
    }
  }

  TextStyle _getButtonSize() {
    switch (size) {
      case ModernButtonSize.small:
        return const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        );
      case ModernButtonSize.medium:
        return const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        );
      case ModernButtonSize.large:
        return const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        );
    }
  }

  Widget _buildButton(BuildContext context, ButtonStyle style, TextStyle textStyle) {
    final isDisabled = !isEnabled || isLoading || onPressed == null;
    
    switch (type) {
      case ModernButtonType.primary:
      case ModernButtonType.success:
      case ModernButtonType.danger:
        return ElevatedButton(
          onPressed: isDisabled ? null : onPressed,
          style: style,
          child: _buildButtonContent(textStyle),
        );
        
      case ModernButtonType.secondary:
        return OutlinedButton(
          onPressed: isDisabled ? null : onPressed,
          style: style,
          child: _buildButtonContent(textStyle),
        );
        
      case ModernButtonType.text:
        return TextButton(
          onPressed: isDisabled ? null : onPressed,
          style: style,
          child: _buildButtonContent(textStyle),
        );
    }
  }

  Widget _buildButtonContent(TextStyle textStyle) {
    if (isLoading) {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(
            foregroundColor ?? Colors.white,
          ),
        ),
      );
    }

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: textStyle.fontSize,
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            text,
            style: textStyle,
          ),
        ],
      );
    }

    return Text(
      text,
      style: textStyle,
    );
  }
}

/// Button types
enum ModernButtonType {
  primary,
  secondary,
  text,
  success,
  danger,
}

/// Button sizes
enum ModernButtonSize {
  small,
  medium,
  large,
}

/// Icon button with modern styling
class ModernIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final String? tooltip;
  final ModernButtonSize size;

  const ModernIconButton({
    Key? key,
    required this.icon,
    this.onPressed,
    this.backgroundColor,
    this.foregroundColor,
    this.tooltip,
    this.size = ModernButtonSize.medium,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final iconSize = _getIconSize();
    final buttonSize = _getButtonSize();
    
    Widget button = Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        boxShadow: AppShadows.getButtonShadow(isDark),
      ),
      child: IconButton(
        icon: Icon(
          icon,
          size: iconSize,
          color: foregroundColor ?? theme.colorScheme.onSurfaceVariant,
        ),
        onPressed: onPressed,
        constraints: BoxConstraints(
          minWidth: buttonSize,
          minHeight: buttonSize,
        ),
      ),
    );
    
    if (tooltip != null) {
      button = Tooltip(
        message: tooltip!,
        child: button,
      );
    }
    
    return button;
  }

  double _getIconSize() {
    switch (size) {
      case ModernButtonSize.small:
        return 16;
      case ModernButtonSize.medium:
        return 20;
      case ModernButtonSize.large:
        return 24;
    }
  }

  double _getButtonSize() {
    switch (size) {
      case ModernButtonSize.small:
        return 32;
      case ModernButtonSize.medium:
        return 40;
      case ModernButtonSize.large:
        return 48;
    }
  }
}
