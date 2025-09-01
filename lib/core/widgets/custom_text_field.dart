import 'package:flutter/material.dart';
import '../utils/responsive_utils.dart';

class CustomTextField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final String? errorText;
  final bool isRequired;
  final VoidCallback? onTap;
  final bool readOnly;
  final int? maxLines;
  final int? maxLength;
  final TextInputAction? textInputAction;
  final VoidCallback? onSubmitted;
  final FocusNode? focusNode;

  const CustomTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.obscureText = false,
    this.suffixIcon,
    this.keyboardType,
    this.errorText,
    this.isRequired = false,
    this.onTap,
    this.readOnly = false,
    this.maxLines = 1,
    this.maxLength,
    this.textInputAction,
    this.onSubmitted,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final responsivePadding = ResponsiveUtils.getResponsiveHorizontalPadding(context);
    final responsiveBorderRadius = ResponsiveUtils.getResponsiveBorderRadius(context);
    final responsiveTextFieldHeight = ResponsiveUtils.getResponsiveTextFieldHeight(context);
    final responsiveFontSize = ResponsiveUtils.getResponsiveFontSize(
      context,
      mobile: 14,
      tablet: 16,
      desktop: 18,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label with required indicator
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: responsiveFontSize,
                fontWeight: FontWeight.w500,
                color: theme.textTheme.bodyMedium?.color,
              ),
            ),
            if (isRequired) ...[
              const SizedBox(width: 4),
              Text(
                '*',
                style: TextStyle(
                  fontSize: responsiveFontSize,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 4, tablet: 6, desktop: 8)),
        
        // Text Field
        Container(
          height: maxLines == 1 ? responsiveTextFieldHeight : null,
          decoration: BoxDecoration(
            borderRadius: responsiveBorderRadius,
            border: errorText != null
                ? Border.all(color: theme.colorScheme.error, width: 2)
                : null,
            boxShadow: errorText != null
                ? [
                    BoxShadow(
                      color: theme.colorScheme.error.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            readOnly: readOnly,
            maxLines: maxLines,
            maxLength: maxLength,
            textInputAction: textInputAction,
            focusNode: focusNode,
            onTap: onTap,
            onSubmitted: (_) => onSubmitted?.call(),
            style: TextStyle(
              fontSize: responsiveFontSize,
              color: theme.textTheme.bodyMedium?.color,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                fontSize: responsiveFontSize,
                color: theme.textTheme.bodyMedium?.color?.withOpacity(0.5),
              ),
              border: OutlineInputBorder(
                borderRadius: responsiveBorderRadius,
                borderSide: BorderSide(
                  color: isDarkMode ? Colors.grey[600]! : Colors.grey[300]!,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: responsiveBorderRadius,
                borderSide: BorderSide(
                  color: isDarkMode ? Colors.grey[600]! : Colors.grey[300]!,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: responsiveBorderRadius,
                borderSide: BorderSide(
                  color: theme.colorScheme.primary,
                  width: 2,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: responsiveBorderRadius,
                borderSide: BorderSide(
                  color: theme.colorScheme.error,
                  width: 2,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: responsiveBorderRadius,
                borderSide: BorderSide(
                  color: theme.colorScheme.error,
                  width: 2,
                ),
              ),
              filled: true,
              fillColor: isDarkMode 
                  ? Colors.grey[800]!.withOpacity(0.5)
                  : Colors.grey[50]!,
              suffixIcon: suffixIcon,
              contentPadding: EdgeInsets.symmetric(
                horizontal: ResponsiveUtils.getResponsiveSpacing(context, mobile: 16, tablet: 20, desktop: 24),
                vertical: ResponsiveUtils.getResponsiveSpacing(context, mobile: 12, tablet: 16, desktop: 20),
              ),
              errorText: errorText,
              errorStyle: TextStyle(
                fontSize: ResponsiveUtils.getResponsiveFontSize(context, mobile: 12, tablet: 13, desktop: 14),
                color: theme.colorScheme.error,
              ),
            ),
          ),
        ),
        
        // Error message with better styling
        if (errorText != null) ...[
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 4, tablet: 6, desktop: 8)),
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
                  size: ResponsiveUtils.getResponsiveIconSize(context) * 0.8,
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