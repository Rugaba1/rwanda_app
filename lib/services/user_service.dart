import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProfile {
  final String firstName;
  final String lastName;
  final String phoneNumber;
  
  UserProfile({
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
  });
  
  String get fullName => '$firstName $lastName';
  
  Map<String, String> toMap() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'phoneNumber': phoneNumber,
    };
  }
  
  static UserProfile fromMap(Map<String, String> map) {
    return UserProfile(
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
    );
  }
}

class UserService extends ChangeNotifier {
  UserProfile? _userProfile;
  bool _isLoggedIn = false;
  
  UserProfile? get userProfile => _userProfile;
  bool get isLoggedIn => _isLoggedIn;
  
  Future<void> loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final firstName = prefs.getString('firstName') ?? '';
      final lastName = prefs.getString('lastName') ?? '';
      final phoneNumber = prefs.getString('phoneNumber') ?? '';
      
      if (firstName.isNotEmpty && lastName.isNotEmpty && phoneNumber.isNotEmpty) {
        _userProfile = UserProfile(
          firstName: firstName,
          lastName: lastName,
          phoneNumber: phoneNumber,
        );
        _isLoggedIn = true;
      }
      notifyListeners();
    } catch (e) {
      print('Error loading user data: $e');
    }
  }
  
  Future<bool> saveUserProfile(UserProfile profile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('firstName', profile.firstName);
      await prefs.setString('lastName', profile.lastName);
      await prefs.setString('phoneNumber', profile.phoneNumber);
      
      _userProfile = profile;
      _isLoggedIn = true;
      notifyListeners();
      return true;
    } catch (e) {
      print('Error saving user profile: $e');
      return false;
    }
  }
  
  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('firstName');
      await prefs.remove('lastName');
      await prefs.remove('phoneNumber');
      
      _userProfile = null;
      _isLoggedIn = false;
      notifyListeners();
    } catch (e) {
      print('Error during logout: $e');
    }
  }
  
  bool validatePhoneNumber(String phone) {
    // Rwanda phone number validation (simple)
    final rwandaPhoneRegex = RegExp(r'^(07[2389]|25[0-9])\d{7}$');
    return rwandaPhoneRegex.hasMatch(phone.replaceAll(' ', ''));
  }
}