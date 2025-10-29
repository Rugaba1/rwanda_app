// auth_service.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import '../config.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal() {
    // Initialize config if using the advanced approach
    // Config.initialize();
  }

  bool _isLoggedIn = false;
  UserProfile? _currentUser;
  bool _isLoading = false;

  // Getters
  bool get isLoggedIn => _isLoggedIn;
  UserProfile? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  // Initialize auth service
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString('current_user');
      final isLoggedIn = prefs.getBool('is_logged_in') ?? false;

      if (isLoggedIn && userData != null) {
        final userMap = jsonDecode(userData);
        _currentUser = UserProfile.fromJson(userMap);
        _isLoggedIn = true;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Auth initialization error: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Register new user with server API
  Future<AuthResult> register({
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber,
    required String dob,
    required String roleId,
    required String languageId,
    required String password,
    required String confirmPassword,
    String? nationalId,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Validate inputs
      final validation = _validateRegistrationInputs(
        firstName: firstName,
        lastName: lastName,
        email: email,
        phoneNumber: phoneNumber,
        password: password,
        confirmPassword: confirmPassword,
        nationalId: nationalId,
      );

      if (!validation.isValid) {
        _isLoading = false;
        notifyListeners();
        return AuthResult(success: false, message: validation.message);
      }

      // Create request body
      final Map<String, dynamic> requestBody = {
        'firstName': firstName.trim(),
        'lastName': lastName.trim(),
        'email': email.trim(),
        'phoneNumber': phoneNumber.trim(),
        'dob': dob,
        'roleId': roleId,
        'languageId': languageId,
        'password': password,
        'confirmPassword': confirmPassword,
        if (nationalId != null && nationalId.isNotEmpty)
          'nationalId': nationalId.trim(),
      };

      if (Config.enableLogging) {
        if (kDebugMode) {
          print('Sending registration request to: ${Config.register}');
        }
      }

      // Send POST request to server
      final response = await http
          .post(
            Uri.parse(Config.register),
            headers: Config.headers,
            body: jsonEncode(requestBody),
          )
          .timeout(
            Config.defaultTimeout,
            onTimeout: () {
              throw TimeoutException('Registration request timed out');
            },
          );

      return await _handleRegistrationResponse(
        response,
        firstName,
        lastName,
        email,
        phoneNumber,
        nationalId,
      );
    } on TimeoutException {
      _isLoading = false;
      notifyListeners();
      return AuthResult(
        success: false,
        message:
            'Request timeout. Please check your internet connection and try again.',
      );
    } catch (e) {
      _isLoading = false;
      notifyListeners();

      String errorMessage = 'Registration failed: ${e.toString()}';

      // Handle specific network errors
      if (e is http.ClientException) {
        errorMessage = 'Network error: Please check your internet connection';
      } else if (e is FormatException) {
        errorMessage = 'Data format error: Invalid server response';
      }

      return AuthResult(success: false, message: errorMessage);
    }
  }

  // Login user with server API
  Future<AuthResult> login({
    required String emailOrPhone,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Create request body
      final Map<String, dynamic> requestBody = {
        'emailOrPhone': emailOrPhone.trim(),
        'password': password,
      };

      if (Config.enableLogging) {
        if (kDebugMode) {
          print('Sending login request to: ${Config.login}');
        }
      }

      // Send POST request to server
      final response = await http
          .post(
            Uri.parse(Config.login),
            headers: Config.headers,
            body: jsonEncode(requestBody),
          )
          .timeout(
            Config.defaultTimeout,
            onTimeout: () {
              throw TimeoutException('Login request timed out');
            },
          );

      return _handleLoginResponse(response);
    } on TimeoutException {
      _isLoading = false;
      notifyListeners();
      return AuthResult(
        success: false,
        message: 'Login timeout. Please check your internet connection.',
      );
    } catch (e) {
      _isLoading = false;
      notifyListeners();

      String errorMessage = 'Login failed: ${e.toString()}';

      if (e is http.ClientException) {
        errorMessage = 'Network error: Please check your internet connection';
      }

      return AuthResult(success: false, message: errorMessage);
    }
  }

  // Helper method to handle registration response
  Future<AuthResult> _handleRegistrationResponse(
    http.Response response,
    String firstName,
    String lastName,
    String email,
    String phoneNumber,
    String? nationalId,
  ) async {
    if (response.statusCode == 200 || response.statusCode == 201) {
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (responseData['success'] == true) {
        final userData = responseData['data'] ?? responseData['user'];

        final newUser = UserProfile(
          id:
              userData['id']?.toString() ??
              DateTime.now().millisecondsSinceEpoch.toString(),
          firstName: userData['firstName'] ?? firstName,
          lastName: userData['lastName'] ?? lastName,
          email: userData['email'] ?? email,
          phoneNumber: userData['phoneNumber'] ?? phoneNumber,
          nationalId: userData['nationalId'] ?? nationalId,
          registrationDate: userData['registrationDate'] != null
              ? DateTime.parse(userData['registrationDate'])
              : DateTime.now(),
          isVerified: userData['isVerified'] ?? false,
          examScores: [],
          coursesCompleted: [],
        );

        // Save user data locally
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('current_user', jsonEncode(newUser.toJson()));
        await prefs.setBool('is_logged_in', true);

        _currentUser = newUser;
        _isLoggedIn = true;

        _isLoading = false;
        notifyListeners();

        return AuthResult(
          success: true,
          message: responseData['message'] ?? 'Registration successful!',
          user: newUser,
        );
      } else {
        _isLoading = false;
        notifyListeners();
        return AuthResult(
          success: false,
          message: responseData['message'] ?? 'Registration failed',
        );
      }
    } else {
      _isLoading = false;
      notifyListeners();
      return _handleRegistrationError(response);
    }
  }

  // Helper method to handle login response
  AuthResult _handleLoginResponse(http.Response response) {
    if (response.statusCode == 200) {
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (responseData['success'] == true) {
        final userData = responseData['data'] ?? responseData['user'];

        final user = UserProfile.fromJson(userData);

        _currentUser = user;
        _isLoggedIn = true;

        return AuthResult(
          success: true,
          message: responseData['message'] ?? 'Login successful!',
          user: user,
        );
      } else {
        return AuthResult(
          success: false,
          message: responseData['message'] ?? 'Login failed',
        );
      }
    } else {
      return _handleLoginError(response);
    }
  }

  // Helper method to handle registration errors
  AuthResult _handleRegistrationError(http.Response response) {
    String errorMessage = 'Registration failed';

    switch (response.statusCode) {
      case 400:
        errorMessage = 'Invalid input data. Please check your information.';
        break;
      case 409:
        errorMessage = 'User with this email or phone number already exists.';
        break;
      case 422:
        errorMessage = 'Validation error. Please check your input data.';
        break;
      case 500:
        errorMessage = 'Server error. Please try again later.';
        break;
      case 503:
        errorMessage =
            'Service temporarily unavailable. Please try again later.';
        break;
      default:
        try {
          final errorData = jsonDecode(response.body);
          errorMessage =
              errorData['message'] ??
              'Registration failed with status code ${response.statusCode}';
        } catch (e) {
          errorMessage =
              'Registration failed with status code ${response.statusCode}';
        }
    }

    return AuthResult(success: false, message: errorMessage);
  }

  // Helper method to handle login errors
  AuthResult _handleLoginError(http.Response response) {
    String errorMessage = 'Login failed';

    switch (response.statusCode) {
      case 401:
        errorMessage = 'Invalid email/phone or password.';
        break;
      case 404:
        errorMessage = 'User not found. Please check your credentials.';
        break;
      case 500:
        errorMessage = 'Server error. Please try again later.';
        break;
      default:
        try {
          final errorData = jsonDecode(response.body);
          errorMessage =
              errorData['message'] ??
              'Login failed with status code ${response.statusCode}';
        } catch (e) {
          errorMessage = 'Login failed with status code ${response.statusCode}';
        }
    }

    return AuthResult(success: false, message: errorMessage);
  }

  // Logout user
  Future<void> logout() async {
    try {
      // Clear local data
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('current_user');
      await prefs.setBool('is_logged_in', false);

      _currentUser = null;
      _isLoggedIn = false;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Logout error: $e');
      }
    }
  }

  // Update user profile
  Future<AuthResult> updateProfile({
    required String firstName,
    required String lastName,
    required String phoneNumber,
    String? nationalId,
  }) async {
    if (_currentUser == null) {
      return AuthResult(success: false, message: 'No user logged in');
    }

    try {
      final validation = _validateProfileUpdate(
        firstName: firstName,
        lastName: lastName,
        phoneNumber: phoneNumber,
      );

      if (!validation.isValid) {
        return AuthResult(success: false, message: validation.message);
      }

      _currentUser = _currentUser!.copyWith(
        firstName: firstName,
        lastName: lastName,
        phoneNumber: phoneNumber,
        nationalId: nationalId,
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('current_user', jsonEncode(_currentUser!.toJson()));

      // Update in registered users list
      final registeredUsers = prefs.getStringList('registered_users') ?? [];
      final updatedUsers = <String>[];

      for (String userData in registeredUsers) {
        final user = UserProfile.fromJson(jsonDecode(userData));
        if (user.id == _currentUser!.id) {
          updatedUsers.add(jsonEncode(_currentUser!.toJson()));
        } else {
          updatedUsers.add(userData);
        }
      }

      await prefs.setStringList('registered_users', updatedUsers);
      notifyListeners();

      return AuthResult(
        success: true,
        message: 'Profile updated successfully!',
      );
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Update failed: ${e.toString()}',
      );
    }
  }

  // Add exam score
  Future<void> addExamScore(int score) async {
    if (_currentUser != null) {
      final examResult = ExamResult(
        score: score,
        dateTaken: DateTime.now(),
        passed: score >= 80,
      );

      _currentUser = _currentUser!.copyWith(
        examScores: [..._currentUser!.examScores, examResult],
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('current_user', jsonEncode(_currentUser!.toJson()));
      notifyListeners();
    }
  }

  // Helper methods
  String _hashPassword(String password) {
    final bytes = utf8.encode('${password}rwanda_traffic_salt');
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  ValidationResult _validateRegistrationInputs({
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber,
    required String password,
    required String confirmPassword,
    String? nationalId,
  }) {
    if (firstName.trim().isEmpty) {
      return ValidationResult(false, 'First name is required');
    }
    if (lastName.trim().isEmpty) {
      return ValidationResult(false, 'Last name is required');
    }
    if (email.trim().isEmpty) {
      return ValidationResult(false, 'Email is required');
    }
    if (!_isValidEmail(email)) {
      return ValidationResult(false, 'Please enter a valid email address');
    }
    if (phoneNumber.trim().isEmpty) {
      return ValidationResult(false, 'Phone number is required');
    }
    if (!_isValidPhoneNumber(phoneNumber)) {
      return ValidationResult(
        false,
        'Please enter a valid Rwandan phone number (+250xxxxxxxxx)',
      );
    }
    if (password.isEmpty) {
      return ValidationResult(false, 'Password is required');
    }
    if (password.length < 6) {
      return ValidationResult(
        false,
        'Password must be at least 6 characters long',
      );
    }
    if (password != confirmPassword) {
      return ValidationResult(false, 'Passwords do not match');
    }
    if (nationalId != null &&
        nationalId.isNotEmpty &&
        !_isValidNationalId(nationalId)) {
      return ValidationResult(
        false,
        'Please enter a valid National ID (16 digits)',
      );
    }

    return ValidationResult(true, 'Valid');
  }

  ValidationResult _validateProfileUpdate({
    required String firstName,
    required String lastName,
    required String phoneNumber,
  }) {
    if (firstName.trim().isEmpty) {
      return ValidationResult(false, 'First name is required');
    }
    if (lastName.trim().isEmpty) {
      return ValidationResult(false, 'Last name is required');
    }
    if (phoneNumber.trim().isEmpty) {
      return ValidationResult(false, 'Phone number is required');
    }
    if (!_isValidPhoneNumber(phoneNumber)) {
      return ValidationResult(
        false,
        'Please enter a valid Rwandan phone number',
      );
    }

    return ValidationResult(true, 'Valid');
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  bool _isValidPhoneNumber(String phone) {
    // Rwanda phone number format: +250xxxxxxxxx or 07xxxxxxxx or 78xxxxxxxx or 79xxxxxxxx
    return RegExp(r'^(\+250|0)?[78]\d{8}$').hasMatch(phone.replaceAll(' ', ''));
  }

  bool _isValidNationalId(String nationalId) {
    // Rwanda National ID is 16 digits
    return RegExp(r'^\d{16}$').hasMatch(nationalId);
  }
}

// Data models
class UserProfile {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;
  final String? nationalId;
  final DateTime registrationDate;
  final bool isVerified;
  final List<ExamResult> examScores;
  final List<String> coursesCompleted;

  UserProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    this.nationalId,
    required this.registrationDate,
    required this.isVerified,
    required this.examScores,
    required this.coursesCompleted,
  });

  String get fullName => '$firstName $lastName';

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      email: json['email'],
      phoneNumber: json['phoneNumber'],
      nationalId: json['nationalId'],
      registrationDate: DateTime.parse(json['registrationDate']),
      isVerified: json['isVerified'] ?? false,
      examScores:
          (json['examScores'] as List<dynamic>?)
              ?.map((e) => ExamResult.fromJson(e))
              .toList() ??
          [],
      coursesCompleted: List<String>.from(json['coursesCompleted'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phoneNumber': phoneNumber,
      'nationalId': nationalId,
      'registrationDate': registrationDate.toIso8601String(),
      'isVerified': isVerified,
      'examScores': examScores.map((e) => e.toJson()).toList(),
      'coursesCompleted': coursesCompleted,
    };
  }

  UserProfile copyWith({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? nationalId,
    bool? isVerified,
    List<ExamResult>? examScores,
    List<String>? coursesCompleted,
  }) {
    return UserProfile(
      id: id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      nationalId: nationalId ?? this.nationalId,
      registrationDate: registrationDate,
      isVerified: isVerified ?? this.isVerified,
      examScores: examScores ?? this.examScores,
      coursesCompleted: coursesCompleted ?? this.coursesCompleted,
    );
  }
}

class ExamResult {
  final int score;
  final DateTime dateTaken;
  final bool passed;

  ExamResult({
    required this.score,
    required this.dateTaken,
    required this.passed,
  });

  factory ExamResult.fromJson(Map<String, dynamic> json) {
    return ExamResult(
      score: json['score'],
      dateTaken: DateTime.parse(json['dateTaken']),
      passed: json['passed'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'score': score,
      'dateTaken': dateTaken.toIso8601String(),
      'passed': passed,
    };
  }
}

class AuthResult {
  final bool success;
  final String message;
  final UserProfile? user;

  AuthResult({required this.success, required this.message, this.user});
}

class ValidationResult {
  final bool isValid;
  final String message;

  ValidationResult(this.isValid, this.message);
}
