import 'package:equatable/equatable.dart';

abstract class AppException extends Equatable implements Exception {
  final String message;
  final String? code;

  const AppException(this.message, {this.code});

  @override
  List<Object?> get props => [message, code];
}

class AuthException extends AppException {
  const AuthException(super.message, {super.code});

  factory AuthException.fromFirebase(String code) {
    switch (code) {
      case 'user-not-found':
        return const AuthException('No account found with this email.', code: 'user-not-found');
      case 'wrong-password':
        return const AuthException('Incorrect password. Please try again.', code: 'wrong-password');
      case 'email-already-in-use':
        return const AuthException('An account already exists with this email.', code: 'email-already-in-use');
      case 'invalid-email':
        return const AuthException('Please enter a valid email address.', code: 'invalid-email');
      case 'weak-password':
        return const AuthException('Password is too weak. Use at least 6 characters.', code: 'weak-password');
      case 'user-disabled':
        return const AuthException('This account has been disabled.', code: 'user-disabled');
      case 'too-many-requests':
        return const AuthException('Too many attempts. Please try again later.', code: 'too-many-requests');
      case 'network-request-failed':
        return const AuthException('Network error. Check your connection.', code: 'network-request-failed');
      case 'invalid-credential':
        return const AuthException('Invalid email or password.', code: 'invalid-credential');
      default:
        return const AuthException('An authentication error occurred.', code: 'unknown');
    }
  }
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'Network connection failed.']);
}

class ServerException extends AppException {
  const ServerException([super.message = 'Server error occurred.']);
}

class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Resource not found.']);
}

class PermissionException extends AppException {
  const PermissionException([super.message = 'You do not have permission for this action.']);
}

class ValidationException extends AppException {
  final Map<String, String>? errors;

  const ValidationException(super.message, {this.errors});
}