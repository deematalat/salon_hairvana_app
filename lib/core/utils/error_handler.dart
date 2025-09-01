import 'dart:io';
import '../exceptions/auth_exceptions.dart';

class ErrorHandler {
  /// Parse API error response and return appropriate exception
  static AuthException parseAuthError(dynamic error, int? statusCode) {
    // Handle network errors
    if (error is SocketException) {
      return NetworkException();
    }

    // Handle HTTP errors
    if (error is HttpException) {
      return ServerException();
    }

    // Handle string errors
    if (error is String) {
      return _parseErrorMessage(error, statusCode);
    }

    // Handle map errors (JSON response)
    if (error is Map<String, dynamic>) {
      return _parseErrorMap(error, statusCode);
    }

    // Handle other exceptions
    if (error is AuthException) {
      return error;
    }

    // Default to unknown error
    return UnknownAuthException(error.toString());
  }

  /// Parse error message string and return appropriate exception
  static AuthException _parseErrorMessage(String message, int? statusCode) {
    final lowerMessage = message.toLowerCase();

    // Check for specific error patterns
    if (lowerMessage.contains('invalid credentials') ||
        lowerMessage.contains('wrong password') ||
        lowerMessage.contains('incorrect password') ||
        lowerMessage.contains('invalid email or password') ||
        lowerMessage.contains('invalid credentials.')) {
      return InvalidCredentialsException();
    }

    if (lowerMessage.contains('user not found') ||
        lowerMessage.contains('email not found')) {
      return UserNotFoundException();
    }

    if (lowerMessage.contains('not verified') ||
        lowerMessage.contains('email not verified') ||
        lowerMessage.contains('account not verified')) {
      return AccountNotVerifiedException();
    }

    if (lowerMessage.contains('suspended') ||
        lowerMessage.contains('blocked') ||
        lowerMessage.contains('disabled')) {
      return AccountSuspendedException();
    }

    if (lowerMessage.contains('pending approval') ||
        lowerMessage.contains('account is pending') ||
        lowerMessage.contains('wait for admin approval')) {
      return AccountPendingApprovalException();
    }

    if (lowerMessage.contains('rate limit') ||
        lowerMessage.contains('too many attempts') ||
        lowerMessage.contains('try again later')) {
      return RateLimitException();
    }

    if (lowerMessage.contains('token expired') ||
        lowerMessage.contains('session expired')) {
      return TokenExpiredException();
    }

    if (lowerMessage.contains('unauthorized') ||
        lowerMessage.contains('access denied')) {
      return UnauthorizedException();
    }

    if (lowerMessage.contains('email already exists') ||
        lowerMessage.contains('email taken')) {
      return EmailAlreadyExistsException();
    }

    if (lowerMessage.contains('weak password') ||
        lowerMessage.contains('password too weak')) {
      return WeakPasswordException();
    }

    if (lowerMessage.contains('passwords do not match') ||
        lowerMessage.contains('password confirmation')) {
      return PasswordMismatchException();
    }

    if (lowerMessage.contains('invalid email') ||
        lowerMessage.contains('email format')) {
      return InvalidEmailException();
    }

    if (lowerMessage.contains('verification required') ||
        lowerMessage.contains('upload documents')) {
      return SalonVerificationRequiredException();
    }

    if (lowerMessage.contains('upload failed') ||
        lowerMessage.contains('document upload')) {
      return DocumentUploadException();
    }

    // Check status codes for common errors
    switch (statusCode) {
      case 400:
        return ValidationException({}, message);
      case 401:
        return InvalidCredentialsException();
      case 403:
        // Check if it's a pending approval error
        if (lowerMessage.contains('pending approval') ||
            lowerMessage.contains('account is pending') ||
            lowerMessage.contains('wait for admin approval')) {
          return AccountPendingApprovalException();
        }
        return UnauthorizedException();
      case 404:
        return UserNotFoundException();
      case 422:
        return ValidationException({}, message);
      case 429:
        return RateLimitException();
      case 500:
      case 502:
      case 503:
        return ServerException();
      default:
        return UnknownAuthException(message);
    }
  }

  /// Parse error map (JSON response) and return appropriate exception
  static AuthException _parseErrorMap(Map<String, dynamic> errorMap, int? statusCode) {
    // Handle different response formats
    final message = errorMap['message']?.toString() ?? 
                   errorMap['error']?.toString() ?? 
                   'Unknown error';
    final errors = errorMap['errors'] as Map<String, dynamic>?;
    final code = errorMap['code']?.toString();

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
    switch (code) {
      case 'INVALID_CREDENTIALS':
        return InvalidCredentialsException(message);
      case 'USER_NOT_FOUND':
        return UserNotFoundException(message);
      case 'ACCOUNT_NOT_VERIFIED':
        return AccountNotVerifiedException(message);
      case 'ACCOUNT_SUSPENDED':
        return AccountSuspendedException(message);
      case 'ACCOUNT_PENDING_APPROVAL':
        return AccountPendingApprovalException(message);
      case 'RATE_LIMIT':
        return RateLimitException(message);
      case 'TOKEN_EXPIRED':
        return TokenExpiredException(message);
      case 'UNAUTHORIZED':
        return UnauthorizedException(message);
      case 'EMAIL_EXISTS':
        return EmailAlreadyExistsException(message);
      case 'WEAK_PASSWORD':
        return WeakPasswordException(message);
      case 'PASSWORD_MISMATCH':
        return PasswordMismatchException(message);
      case 'INVALID_EMAIL':
        return InvalidEmailException(message);
      case 'SALON_VERIFICATION_REQUIRED':
        return SalonVerificationRequiredException(message);
      case 'DOCUMENT_UPLOAD_ERROR':
        return DocumentUploadException(message);
      default:
        return _parseErrorMessage(message, statusCode);
    }
  }

  /// Get user-friendly error message for display
  static String getUserFriendlyMessage(AuthException exception) {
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

  /// Get error icon for different types of errors
  static String getErrorIcon(AuthException exception) {
    switch (exception.runtimeType) {
      case InvalidCredentialsException:
      case UserNotFoundException:
        return '🔐';
      
      case AccountNotVerifiedException:
        return '📧';
      
      case AccountSuspendedException:
        return '🚫';
      
      case AccountPendingApprovalException:
        return '⏳';
      
      case NetworkException:
        return '📡';
      
      case ServerException:
        return '🔧';
      
      case ValidationException:
        return '⚠️';
      
      case RateLimitException:
        return '⏰';
      
      case TokenExpiredException:
        return '⏰';
      
      case UnauthorizedException:
        return '🚫';
      
      case EmailAlreadyExistsException:
        return '📧';
      
      case WeakPasswordException:
      case PasswordMismatchException:
        return '🔒';
      
      case InvalidEmailException:
        return '📧';
      
      case MissingFieldsException:
        return '📝';
      
      case SalonVerificationRequiredException:
      case DocumentUploadException:
        return '📄';
      
      default:
        return '❌';
    }
  }
} 