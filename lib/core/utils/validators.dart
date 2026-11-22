import 'extensions.dart';

class Validators {
  static String? required(String? value, [String field = 'This field']) {
    if (value == null || value.trim().isEmpty) {
      return '$field is required';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    if (!value.isValidEmail) {
      return 'Please enter a valid email';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != password) {
      return 'Passwords do not match';
    }
    return null;
  }

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  static String? accessCode(String? value, String expectedCode) {
    if (expectedCode.isEmpty) {
      return 'Manager sign-up is not enabled in this build';
    }
    if (value == null || value.trim().isEmpty) {
      return 'Access code is required';
    }
    if (value.trim() != expectedCode) {
      return 'Invalid access code';
    }
    return null;
  }

  static String? isbn(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // ISBN is optional
    }
    // Basic ISBN-10 or ISBN-13 validation
    final clean = value.replaceAll(RegExp(r'[\s-]'), '');
    if (clean.length != 10 && clean.length != 13) {
      return 'ISBN must be 10 or 13 digits';
    }
    return null;
  }
}