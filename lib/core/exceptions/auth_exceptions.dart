/// Base class for authentication exceptions
abstract class AuthException implements Exception {
  final String message;
  final String? code;
  final int? statusCode;

  AuthException(this.message, {this.code, this.statusCode});

  @override
  String toString() => message;
}

/// Exception for invalid credentials (wrong email/password)
class InvalidCredentialsException extends AuthException {
  InvalidCredentialsException([String message = 'Invalid email or password'])
      : super(message, code: 'INVALID_CREDENTIALS');
}

/// Exception for user not found
class UserNotFoundException extends AuthException {
  UserNotFoundException([String message = 'User not found'])
      : super(message, code: 'USER_NOT_FOUND');
}

/// Exception for account not verified
class AccountNotVerifiedException extends AuthException {
  AccountNotVerifiedException([String message = 'Account not verified. Please check your email and verify your account.'])
      : super(message, code: 'ACCOUNT_NOT_VERIFIED');
}

/// Exception for account suspended/blocked
class AccountSuspendedException extends AuthException {
  AccountSuspendedException([String message = 'Account has been suspended. Please contact support.'])
      : super(message, code: 'ACCOUNT_SUSPENDED');
}

/// Exception for account pending approval
class AccountPendingApprovalException extends AuthException {
  AccountPendingApprovalException([String message = 'Account is pending approval. Please upload required documents or wait for admin approval.'])
      : super(message, code: 'ACCOUNT_PENDING_APPROVAL');
}

/// Exception for network/connection issues
class NetworkException extends AuthException {
  NetworkException([String message = 'Network error. Please check your internet connection.'])
      : super(message, code: 'NETWORK_ERROR');
}

/// Exception for server errors
class ServerException extends AuthException {
  ServerException([String message = 'Server error. Please try again later.'])
      : super(message, code: 'SERVER_ERROR');
}

/// Exception for validation errors
class ValidationException extends AuthException {
  final Map<String, List<String>> errors;

  ValidationException(this.errors, [String message = 'Validation failed'])
      : super(message, code: 'VALIDATION_ERROR');
}

/// Exception for rate limiting
class RateLimitException extends AuthException {
  RateLimitException([String message = 'Too many attempts. Please try again later.'])
      : super(message, code: 'RATE_LIMIT');
}

/// Exception for expired token
class TokenExpiredException extends AuthException {
  TokenExpiredException([String message = 'Session expired. Please login again.'])
      : super(message, code: 'TOKEN_EXPIRED');
}

/// Exception for unauthorized access
class UnauthorizedException extends AuthException {
  UnauthorizedException([String message = 'Unauthorized access'])
      : super(message, code: 'UNAUTHORIZED');
}

/// Exception for email already exists during registration
class EmailAlreadyExistsException extends AuthException {
  EmailAlreadyExistsException([String message = 'Email already exists. Please use a different email or try logging in.'])
      : super(message, code: 'EMAIL_EXISTS');
}

/// Exception for weak password
class WeakPasswordException extends AuthException {
  WeakPasswordException([String message = 'Password is too weak. Please choose a stronger password.'])
      : super(message, code: 'WEAK_PASSWORD');
}

/// Exception for password mismatch during registration
class PasswordMismatchException extends AuthException {
  PasswordMismatchException([String message = 'Passwords do not match'])
      : super(message, code: 'PASSWORD_MISMATCH');
}

/// Exception for invalid email format
class InvalidEmailException extends AuthException {
  InvalidEmailException([String message = 'Invalid email format'])
      : super(message, code: 'INVALID_EMAIL');
}

/// Exception for missing required fields
class MissingFieldsException extends AuthException {
  final List<String> missingFields;

  MissingFieldsException(this.missingFields, [String message = 'Missing required fields'])
      : super(message, code: 'MISSING_FIELDS');
}

/// Exception for salon verification required
class SalonVerificationRequiredException extends AuthException {
  SalonVerificationRequiredException([String message = 'Salon verification required. Please upload your documents.'])
      : super(message, code: 'SALON_VERIFICATION_REQUIRED');
}

/// Exception for document upload errors
class DocumentUploadException extends AuthException {
  DocumentUploadException([String message = 'Failed to upload documents. Please try again.'])
      : super(message, code: 'DOCUMENT_UPLOAD_ERROR');
}

/// Exception for unknown errors
class UnknownAuthException extends AuthException {
  UnknownAuthException([String message = 'An unexpected error occurred. Please try again.'])
      : super(message, code: 'UNKNOWN_ERROR');
} 