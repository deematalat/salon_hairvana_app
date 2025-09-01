import 'package:flutter/material.dart';
import '../exceptions/auth_exceptions.dart';
import '../utils/error_handler.dart';
import '../utils/enhanced_error_handler.dart';
import '../utils/responsive_utils.dart';

class ErrorDisplay extends StatelessWidget {
  final AuthException error;
  final VoidCallback? onRetry;
  final VoidCallback? onDismiss;
  final bool showRetryButton;
  final bool showDismissButton;
  final String? customTitle;
  final String? customMessage;

  const ErrorDisplay({
    super.key,
    required this.error,
    this.onRetry,
    this.onDismiss,
    this.showRetryButton = true,
    this.showDismissButton = true,
    this.customTitle,
    this.customMessage,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final responsivePadding = ResponsiveUtils.getResponsivePadding(context);
    final responsiveBorderRadius = ResponsiveUtils.getResponsiveBorderRadius(context);
    final responsiveFontSize = ResponsiveUtils.getResponsiveFontSize(
      context,
      mobile: 14,
      tablet: 16,
      desktop: 18,
    );
    final responsiveIconSize = ResponsiveUtils.getResponsiveIconSize(context);
    
    final errorIcon = ErrorHandler.getErrorIcon(error);
    final userFriendlyMessage = customMessage ?? 
        EnhancedErrorHandler.getEnhancedUserFriendlyMessage(error, context: 'ErrorDisplay');
    final errorColor = _getErrorColor(error, isDarkMode);
    final errorSeverity = EnhancedErrorHandler.getErrorSeverity(error);
    final recoverySuggestion = EnhancedErrorHandler.getErrorRecoverySuggestion(error);

    // Log the error with context
    EnhancedErrorHandler.logError(error, context: 'ErrorDisplay');

    return Container(
      margin: responsivePadding,
      padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context, mobile: 16, tablet: 20, desktop: 24)),
      decoration: BoxDecoration(
        color: errorColor.withOpacity(0.1),
        borderRadius: responsiveBorderRadius,
        border: Border.all(
          color: errorColor.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: errorColor.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Error Icon and Title
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context, mobile: 10, tablet: 12, desktop: 14)),
                decoration: BoxDecoration(
                  color: errorColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  errorIcon,
                  style: TextStyle(fontSize: responsiveIconSize),
                ),
              ),
              SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, mobile: 12, tablet: 16, desktop: 20)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customTitle ?? _getErrorTitle(error),
                      style: TextStyle(
                        fontSize: ResponsiveUtils.getResponsiveFontSize(context, mobile: 16, tablet: 18, desktop: 20),
                        fontWeight: FontWeight.bold,
                        color: errorColor,
                      ),
                    ),
                    SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 2, tablet: 4, desktop: 6)),
                    Text(
                      _getErrorSubtitle(error),
                      style: TextStyle(
                        fontSize: responsiveFontSize,
                        color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                    // Severity indicator
                    SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 4, tablet: 6, desktop: 8)),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: ResponsiveUtils.getResponsiveSpacing(context, mobile: 6, tablet: 8, desktop: 10),
                        vertical: ResponsiveUtils.getResponsiveSpacing(context, mobile: 2, tablet: 4, desktop: 6),
                      ),
                      decoration: BoxDecoration(
                        color: _getSeverityColor(errorSeverity, isDarkMode).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: _getSeverityColor(errorSeverity, isDarkMode).withOpacity(0.5),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        _getSeverityText(errorSeverity),
                        style: TextStyle(
                          fontSize: ResponsiveUtils.getResponsiveFontSize(context, mobile: 10, tablet: 11, desktop: 12),
                          fontWeight: FontWeight.w600,
                          color: _getSeverityColor(errorSeverity, isDarkMode),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (showDismissButton && onDismiss != null)
                IconButton(
                  onPressed: onDismiss,
                  icon: Icon(
                    Icons.close,
                    color: errorColor,
                    size: responsiveIconSize * 0.8,
                  ),
                ),
            ],
          ),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 12, tablet: 16, desktop: 20)),
          
          // Error Message
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context, mobile: 12, tablet: 16, desktop: 20)),
            decoration: BoxDecoration(
              color: isDarkMode ? Colors.grey[800] : Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: errorColor.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Text(
              userFriendlyMessage,
              style: TextStyle(
                fontSize: responsiveFontSize,
                color: isDarkMode ? Colors.grey[200] : Colors.grey[800],
                height: 1.5,
              ),
            ),
          ),
          
          // Recovery Suggestion
          if (recoverySuggestion.isNotEmpty) ...[
            SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 12, tablet: 16, desktop: 20)),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context, mobile: 12, tablet: 16, desktop: 20)),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.blue.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    color: Colors.blue,
                    size: responsiveIconSize * 0.7,
                  ),
                  SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, mobile: 8, tablet: 12, desktop: 16)),
                  Expanded(
                    child: Text(
                      recoverySuggestion,
                      style: TextStyle(
                        fontSize: responsiveFontSize,
                        color: isDarkMode ? Colors.blue[200] : Colors.blue[700],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          
          // Action Buttons
          if (showRetryButton && onRetry != null) ...[
            SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 16, tablet: 20, desktop: 24)),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onRetry,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: errorColor,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        vertical: ResponsiveUtils.getResponsiveSpacing(context, mobile: 12, tablet: 16, desktop: 20),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: responsiveBorderRadius,
                      ),
                      elevation: 0,
                    ),
                    icon: Icon(
                      Icons.refresh, 
                      size: responsiveIconSize * 0.7,
                    ),
                    label: Text(
                      _getRetryButtonText(error),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: responsiveFontSize,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
          
          // Additional Help Text
          if (_shouldShowHelpText(error)) ...[
            SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 12, tablet: 16, desktop: 20)),
            Text(
              _getHelpText(error),
              style: TextStyle(
                fontSize: ResponsiveUtils.getResponsiveFontSize(context, mobile: 11, tablet: 12, desktop: 13),
                color: isDarkMode ? Colors.grey[500] : Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Color _getErrorColor(AuthException error, bool isDarkMode) {
    switch (error.runtimeType) {
      case InvalidCredentialsException:
      case UserNotFoundException:
        return Colors.orange;
      
      case AccountNotVerifiedException:
        return Colors.blue;
      
      case AccountSuspendedException:
      case UnauthorizedException:
        return Colors.red;
      
      case NetworkException:
        return Colors.purple;
      
      case ServerException:
        return Colors.red;
      
      case ValidationException:
        return Colors.orange;
      
      case RateLimitException:
        return Colors.orange;
      
      case TokenExpiredException:
        return Colors.blue;
      
      case EmailAlreadyExistsException:
        return Colors.orange;
      
      case WeakPasswordException:
      case PasswordMismatchException:
        return Colors.orange;
      
      case InvalidEmailException:
        return Colors.orange;
      
      case MissingFieldsException:
        return Colors.orange;
      
      case SalonVerificationRequiredException:
      case DocumentUploadException:
        return Colors.blue;
      
      default:
        return isDarkMode ? Colors.red[400]! : Colors.red[600]!;
    }
  }

  Color _getSeverityColor(ErrorSeverity severity, bool isDarkMode) {
    switch (severity) {
      case ErrorSeverity.critical:
        return Colors.red;
      case ErrorSeverity.error:
        return Colors.orange;
      case ErrorSeverity.warning:
        return Colors.yellow[700]!;
      case ErrorSeverity.info:
        return Colors.blue;
    }
  }

  String _getSeverityText(ErrorSeverity severity) {
    switch (severity) {
      case ErrorSeverity.critical:
        return 'CRITICAL';
      case ErrorSeverity.error:
        return 'ERROR';
      case ErrorSeverity.warning:
        return 'WARNING';
      case ErrorSeverity.info:
        return 'INFO';
    }
  }

  String _getErrorTitle(AuthException error) {
    switch (error.runtimeType) {
      case InvalidCredentialsException:
        return 'Login Failed';
      
      case UserNotFoundException:
        return 'Account Not Found';
      
      case AccountNotVerifiedException:
        return 'Account Not Verified';
      
      case AccountSuspendedException:
        return 'Account Suspended';
      
      case NetworkException:
        return 'Connection Error';
      
      case ServerException:
        return 'Server Error';
      
      case ValidationException:
        return 'Validation Error';
      
      case RateLimitException:
        return 'Too Many Attempts';
      
      case TokenExpiredException:
        return 'Session Expired';
      
      case UnauthorizedException:
        return 'Access Denied';
      
      case EmailAlreadyExistsException:
        return 'Email Already Exists';
      
      case WeakPasswordException:
        return 'Weak Password';
      
      case PasswordMismatchException:
        return 'Password Mismatch';
      
      case InvalidEmailException:
        return 'Invalid Email';
      
      case MissingFieldsException:
        return 'Missing Information';
      
      case SalonVerificationRequiredException:
        return 'Verification Required';
      
      case DocumentUploadException:
        return 'Upload Failed';
      
      default:
        return 'Error Occurred';
    }
  }

  String _getErrorSubtitle(AuthException error) {
    switch (error.runtimeType) {
      case InvalidCredentialsException:
        return 'Please check your credentials';
      
      case UserNotFoundException:
        return 'No account found with this email';
      
      case AccountNotVerifiedException:
        return 'Please verify your email address';
      
      case AccountSuspendedException:
        return 'Contact support for assistance';
      
      case NetworkException:
        return 'Check your internet connection';
      
      case ServerException:
        return 'We\'re experiencing technical difficulties';
      
      case ValidationException:
        return 'Please check your input';
      
      case RateLimitException:
        return 'Please wait before trying again';
      
      case TokenExpiredException:
        return 'Please log in again';
      
      case UnauthorizedException:
        return 'You don\'t have permission';
      
      case EmailAlreadyExistsException:
        return 'Try a different email or log in';
      
      case WeakPasswordException:
        return 'Choose a stronger password';
      
      case PasswordMismatchException:
        return 'Passwords do not match';
      
      case InvalidEmailException:
        return 'Enter a valid email address';
      
      case MissingFieldsException:
        return 'Fill in all required fields';
      
      case SalonVerificationRequiredException:
        return 'Upload your salon documents';
      
      case DocumentUploadException:
        return 'Try again or contact support';
      
      default:
        return 'Please try again';
    }
  }

  String _getRetryButtonText(AuthException error) {
    switch (error.runtimeType) {
      case InvalidCredentialsException:
      case UserNotFoundException:
        return 'Try Again';
      
      case NetworkException:
        return 'Retry Connection';
      
      case ServerException:
        return 'Try Again';
      
      case RateLimitException:
        return 'Wait & Retry';
      
      case TokenExpiredException:
        return 'Login Again';
      
      case DocumentUploadException:
        return 'Retry Upload';
      
      default:
        return 'Try Again';
    }
  }

  bool _shouldShowHelpText(AuthException error) {
    switch (error.runtimeType) {
      case AccountNotVerifiedException:
      case AccountSuspendedException:
      case SalonVerificationRequiredException:
        return true;
      
      default:
        return false;
    }
  }

  String _getHelpText(AuthException error) {
    switch (error.runtimeType) {
      case AccountNotVerifiedException:
        return 'Check your email inbox and spam folder for the verification link';
      
      case AccountSuspendedException:
        return 'Contact our support team at support@hairvana.com for assistance';
      
      case SalonVerificationRequiredException:
        return 'You need to upload your commercial registration and certificate documents to complete your salon verification';
      
      default:
        return '';
    }
  }
} 