import 'package:flutter/material.dart';

/// Simple user model for authentication
class User {
  final String id;
  final String email;
  final String? phone;
  final String displayName;
  final DateTime createdAt;

  User({
    required this.id,
    required this.email,
    this.phone,
    required this.displayName,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      displayName: json['displayName'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'phone': phone,
      'displayName': displayName,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

/// Authentication provider for managing login state
class AuthProvider with ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Simulate email/password login (replace with real backend)
  Future<bool> loginWithEmail(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 1500));

      // Validation
      if (email.isEmpty || password.isEmpty) {
        throw 'Email and password are required';
      }
      if (!email.contains('@')) {
        throw 'Please enter a valid email';
      }
      if (password.length < 6) {
        throw 'Password must be at least 6 characters';
      }

      // Simulate successful login
      _currentUser = User(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        email: email,
        displayName: email.split('@')[0],
        createdAt: DateTime.now(),
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Simulate phone-based login
  Future<bool> loginWithPhone(String phone, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 1500));

      if (phone.isEmpty || password.isEmpty) {
        throw 'Phone and password are required';
      }
      if (!phone.startsWith('+')) {
        throw 'Please enter phone with country code (e.g., +91...)';
      }

      _currentUser = User(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        email: '', // Optional for phone login
        phone: phone,
        displayName: 'User',
        createdAt: DateTime.now(),
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Simulate signup
  Future<bool> signup(String email, String password, String displayName) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 1500));

      if (email.isEmpty || password.isEmpty || displayName.isEmpty) {
        throw 'All fields are required';
      }
      if (!email.contains('@')) {
        throw 'Please enter a valid email';
      }
      if (password.length < 6) {
        throw 'Password must be at least 6 characters';
      }

      _currentUser = User(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        email: email,
        displayName: displayName,
        createdAt: DateTime.now(),
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Social login (Google, Apple, etc.) - placeholder
  Future<bool> loginWithGoogle() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // In production, use google_sign_in or firebase_auth
      await Future.delayed(const Duration(milliseconds: 1500));

      _currentUser = User(
        id: 'user_google_${DateTime.now().millisecondsSinceEpoch}',
        email: 'user@gmail.com',
        displayName: 'Google User',
        createdAt: DateTime.now(),
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Social login for Apple
  Future<bool> loginWithApple() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // In production, use sign_in_with_apple or firebase_auth
      await Future.delayed(const Duration(milliseconds: 1500));

      _currentUser = User(
        id: 'user_apple_${DateTime.now().millisecondsSinceEpoch}',
        email: 'user@icloud.com',
        displayName: 'Apple User',
        createdAt: DateTime.now(),
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Password reset request
  Future<bool> requestPasswordReset(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 1000));

      if (email.isEmpty) {
        throw 'Please enter your email';
      }
      if (!email.contains('@')) {
        throw 'Please enter a valid email';
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Logout
  void logout() {
    _currentUser = null;
    _error = null;
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
