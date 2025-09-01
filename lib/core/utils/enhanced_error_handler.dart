import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import '../exceptions/auth_exceptions.dart';
import 'logger.dart';

class EnhancedErrorHandler {
  static final EnhancedErrorHandler _instance = EnhancedErrorHandler._internal();
  factory EnhancedErrorHandler() => _instance;
  EnhancedErrorHandler._internal();

  /// Enhanced error parsing with better categorization
  static AuthException parseAuthError(dynamic error, int? statusCode, {String? context}) {
    Logger.error('Error parsing: $error', error, null);
    
    // Handle network errors
    if (error is SocketException) {
      Logger.warning('Network error detected: ${error.message}');
      return NetworkException('Connection failed: ${error.message}');
    }

    // Handle HTTP errors
    if (error is HttpException) {
      Logger.warning('HTTP error detected: ${error.message}');
      return ServerException('Server error: ${error.message}');
    }

    // Handle timeout errors
    if (error is TimeoutException) {
      Logger.warning('Timeout error detected');
      return NetworkException('Request timed out. Please check your connection.');
    }

    // Handle string errors
    if (error is String) {
      return _parseErrorMessage(error, statusCode, context);
    }

    // Handle map errors (JSON response)
    if (error is Map<String, dynamic>) {
      return _parseErrorMap(error, statusCode, context);
    }

    // Handle other exceptions
    if (error is AuthException) {
      return error;
    }

    // Default to unknown error
    Logger.error('Unknown error type: ${error.runtimeType}', error, null);
    return UnknownAuthException(error.toString());
  }

  /// Enhanced error message parsing
  static AuthException _parseErrorMessage(String message, int? statusCode, String? context) {
    final lowerMessage = message.toLowerCase();
    Logger.info('Parsing error message: $message');

    // Check for specific error patterns with better categorization
    if (_containsAny(lowerMessage, [
      'invalid credentials',
      'wrong password',
      'incorrect password',
      'invalid email or password',
      'invalid credentials.',
      'authentication failed'
    ])) {
      return InvalidCredentialsException(message);
    }

    if (_containsAny(lowerMessage, [
      'user not found',
      'email not found',
      'account not found',
      'no user found'
    ])) {
      return UserNotFoundException(message);
    }

    if (_containsAny(lowerMessage, [
      'not verified',
      'email not verified',
      'account not verified',
      'verification required'
    ])) {
      return AccountNotVerifiedException(message);
    }

    if (_containsAny(lowerMessage, [
      'suspended',
      'blocked',
      'disabled',
      'account suspended'
    ])) {
      return AccountSuspendedException(message);
    }

    if (_containsAny(lowerMessage, [
      'pending approval',
      'account is pending',
      'wait for admin approval',
      'under review'
    ])) {
      return AccountPendingApprovalException(message);
    }

    if (_containsAny(lowerMessage, [
      'rate limit',
      'too many attempts',
      'try again later',
      'throttled'
    ])) {
      return RateLimitException(message);
    }

    if (_containsAny(lowerMessage, [
      'token expired',
      'session expired',
      'jwt expired'
    ])) {
      return TokenExpiredException(message);
    }

    if (_containsAny(lowerMessage, [
      'unauthorized',
      'access denied',
      'forbidden'
    ])) {
      return UnauthorizedException(message);
    }

    if (_containsAny(lowerMessage, [
      'email already exists',
      'email taken',
      'user already exists'
    ])) {
      return EmailAlreadyExistsException(message);
    }

    if (_containsAny(lowerMessage, [
      'weak password',
      'password too weak',
      'password requirements'
    ])) {
      return WeakPasswordException(message);
    }

    if (_containsAny(lowerMessage, [
      'passwords do not match',
      'password confirmation',
      'password mismatch'
    ])) {
      return PasswordMismatchException(message);
    }

    if (_containsAny(lowerMessage, [
      'invalid email',
      'email format',
      'malformed email'
    ])) {
      return InvalidEmailException(message);
    }

    if (_containsAny(lowerMessage, [
      'verification required',
      'upload documents',
      'documentation required'
    ])) {
      return SalonVerificationRequiredException(message);
    }

    if (_containsAny(lowerMessage, [
      'upload failed',
      'document upload',
      'file upload error'
    ])) {
      return DocumentUploadException(message);
    }

    // Check status codes for common errors
    return _parseStatusCodeError(statusCode, message);
  }

  /// Enhanced error map parsing
  static AuthException _parseErrorMap(Map<String, dynamic> errorMap, int? statusCode, String? context) {
    Logger.info('Parsing error map: $errorMap');
    
    // Handle different response formats
    final message = errorMap['message']?.toString() ?? 
                   errorMap['error']?.toString() ?? 
                   errorMap['detail']?.toString() ??
                   'Unknown error';
    final errors = errorMap['errors'] as Map<String, dynamic>?;
    final code = errorMap['code']?.toString();
    final type = errorMap['type']?.toString();

    // Handle validation errors
    if (errors != null && errors.isNotEmpty) {
      final validationErrors = <String, List<String>>{};
      
      errors.forEach((key, value) {
        if (value is List) {
          validationErrors[key] = value.cast<String>();
        } else if (value is String) {
          validationErrors[key] = [value];
        }
      });

      if (validationErrors.isNotEmpty) {
        return ValidationException(validationErrors, message);
      }
    }

    // Handle specific error codes
    switch (code?.toUpperCase()) {
      case 'INVALID_CREDENTIALS':
      case 'AUTH_FAILED':
        return InvalidCredentialsException(message);
      case 'USER_NOT_FOUND':
      case 'ACCOUNT_NOT_FOUND':
        return UserNotFoundException(message);
      case 'ACCOUNT_NOT_VERIFIED':
      case 'EMAIL_NOT_VERIFIED':
        return AccountNotVerifiedException(message);
      case 'ACCOUNT_SUSPENDED':
      case 'ACCOUNT_BLOCKED':
        return AccountSuspendedException(message);
      case 'ACCOUNT_PENDING_APPROVAL':
      case 'PENDING_APPROVAL':
        return AccountPendingApprovalException(message);
      case 'RATE_LIMIT':
      case 'TOO_MANY_REQUESTS':
        return RateLimitException(message);
      case 'TOKEN_EXPIRED':
      case 'SESSION_EXPIRED':
        return TokenExpiredException(message);
      case 'UNAUTHORIZED':
      case 'FORBIDDEN':
        return UnauthorizedException(message);
      case 'EMAIL_EXISTS':
      case 'EMAIL_ALREADY_EXISTS':
        return EmailAlreadyExistsException(message);
      case 'WEAK_PASSWORD':
      case 'PASSWORD_TOO_WEAK':
        return WeakPasswordException(message);
      case 'PASSWORD_MISMATCH':
      case 'PASSWORDS_DONT_MATCH':
        return PasswordMismatchException(message);
      case 'INVALID_EMAIL':
      case 'EMAIL_FORMAT_ERROR':
        return InvalidEmailException(message);
      case 'SALON_VERIFICATION_REQUIRED':
      case 'VERIFICATION_REQUIRED':
        return SalonVerificationRequiredException(message);
      case 'DOCUMENT_UPLOAD_ERROR':
      case 'UPLOAD_FAILED':
        return DocumentUploadException(message);
      default:
        return _parseErrorMessage(message, statusCode, context);
    }
  }

  /// Parse status code errors
  static AuthException _parseStatusCodeError(int? statusCode, String message) {
    switch (statusCode) {
      case 400:
        return ValidationException({}, message);
      case 401:
        return InvalidCredentialsException(message);
      case 403:
        if (message.toLowerCase().contains('pending approval') ||
            message.toLowerCase().contains('account is pending') ||
            message.toLowerCase().contains('wait for admin approval')) {
          return AccountPendingApprovalException(message);
        }
        return UnauthorizedException(message);
      case 404:
        return UserNotFoundException(message);
      case 409:
        return EmailAlreadyExistsException(message);
      case 422:
        return ValidationException({}, message);
      case 429:
        return RateLimitException(message);
      case 500:
      case 502:
      case 503:
      case 504:
        return ServerException(message);
      default:
        return UnknownAuthException(message);
    }
  }

  /// Check if string contains any of the provided patterns
  static bool _containsAny(String text, List<String> patterns) {
    return patterns.any((pattern) => text.contains(pattern));
  }

  /// Get enhanced user-friendly error message
  static String getEnhancedUserFriendlyMessage(AuthException exception, {String? context}) {
    Logger.info('Getting user-friendly message for: ${exception.runtimeType}');
    
    switch (exception.runtimeType) {
      case InvalidCredentialsException:
        return 'Incorrect email or password. Please check your credentials and try again.';
      
      case UserNotFoundException:
        return 'No account found with this email. Please check your email or create a new account.';
      
      case AccountNotVerifiedException:
        return 'Please verify your email address before logging in. Check your inbox for a verification link.';
      
      case AccountSuspendedException:
        return 'Your account has been suspended. Please contact our support team for assistance.';
      
      case AccountPendingApprovalException:
        return 'Your account is pending approval. Please upload required documents to complete verification.';
      
      case NetworkException:
        return 'Please check your internet connection and try again.';
      
      case ServerException:
        return 'We\'re experiencing technical difficulties. Please try again in a few minutes.';
      
      case ValidationException:
        return 'Please check your input and try again.';
      
      case RateLimitException:
        return 'Too many login attempts. Please wait a few minutes before trying again.';
      
      case TokenExpiredException:
        return 'Your session has expired. Please log in again.';
      
      case UnauthorizedException:
        return 'You don\'t have permission to access this resource.';
      
      case EmailAlreadyExistsException:
        return 'An account with this email already exists. Please use a different email or try logging in.';
      
      case WeakPasswordException:
        return 'Please choose a stronger password with at least 8 characters, including letters and numbers.';
      
      case PasswordMismatchException:
        return 'Passwords do not match. Please make sure both passwords are identical.';
      
      case InvalidEmailException:
        return 'Please enter a valid email address.';
      
      case MissingFieldsException:
        return 'Please fill in all required fields.';
      
      case SalonVerificationRequiredException:
        return 'Please upload your salon documents to complete verification.';
      
      case DocumentUploadException:
        return 'Failed to upload documents. Please try again or contact support if the problem persists.';
      
      default:
        return 'An unexpected error occurred. Please try again or contact support if the problem persists.';
    }
  }

  /// Get error severity level
  static ErrorSeverity getErrorSeverity(AuthException exception) {
    switch (exception.runtimeType) {
      case NetworkException:
      case ServerException:
        return ErrorSeverity.critical;
      
      case InvalidCredentialsException:
      case UserNotFoundException:
      case ValidationException:
      case RateLimitException:
        return ErrorSeverity.warning;
      
      case AccountSuspendedException:
      case UnauthorizedException:
        return ErrorSeverity.error;
      
      case AccountNotVerifiedException:
      case AccountPendingApprovalException:
      case TokenExpiredException:
      case EmailAlreadyExistsException:
      case WeakPasswordException:
      case PasswordMismatchException:
      case InvalidEmailException:
      case MissingFieldsException:
      case SalonVerificationRequiredException:
      case DocumentUploadException:
        return ErrorSeverity.info;
      
      default:
        return ErrorSeverity.error;
    }
  }

  /// Get error recovery suggestion
  static String getErrorRecoverySuggestion(AuthException exception) {
    switch (exception.runtimeType) {
      case NetworkException:
        return 'Check your internet connection and try again.';
      
      case ServerException:
        return 'Wait a few minutes and try again.';
      
      case InvalidCredentialsException:
        return 'Double-check your email and password.';
      
      case UserNotFoundException:
        return 'Create a new account or check your email address.';
      
      case AccountNotVerifiedException:
        return 'Check your email inbox and spam folder.';
      
      case RateLimitException:
        return 'Wait 5-10 minutes before trying again.';
      
      case TokenExpiredException:
        return 'Log in again to refresh your session.';
      
      case ValidationException:
        return 'Review your input and correct any errors.';
      
      case EmailAlreadyExistsException:
        return 'Try logging in instead or use a different email.';
      
      case WeakPasswordException:
        return 'Use a stronger password with mixed characters.';
      
      case PasswordMismatchException:
        return 'Make sure both password fields match exactly.';
      
      case InvalidEmailException:
        return 'Enter a valid email address format.';
      
      case MissingFieldsException:
        return 'Fill in all required fields marked with *.';
      
      case SalonVerificationRequiredException:
        return 'Upload your business documents to continue.';
      
      case DocumentUploadException:
        return 'Try uploading smaller files or check file format.';
      
      default:
        return 'Try again or contact support for help.';
    }
  }

  /// Log error with context
  static void logError(AuthException exception, {String? context, dynamic originalError}) {
    final severity = getErrorSeverity(exception);
    final message = getEnhancedUserFriendlyMessage(exception, context: context);
    
    switch (severity) {
      case ErrorSeverity.critical:
        Logger.error('Critical error: ${exception.runtimeType}', 
          originalError ?? exception, null);
        break;
      case ErrorSeverity.error:
        Logger.error('Error: ${exception.runtimeType}', 
          originalError ?? exception, null);
        break;
      case ErrorSeverity.warning:
        Logger.warning('Warning: ${exception.runtimeType}');
        break;
      case ErrorSeverity.info:
        Logger.info('Info: ${exception.runtimeType}');
        break;
    }
  }
}

enum ErrorSeverity {
  critical,
  error,
  warning,
  info,
} 