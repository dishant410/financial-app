import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

/// Local authentication service for demo purposes
/// Replace with actual Firebase when deployed
class LocalAuthService {
  static const String _usersKey = 'users_data';
  static const String _currentUserKey = 'current_user';

  // Simulated user database
  final Map<String, UserModel> _users = {};
  UserModel? _currentUser;

  // Get current user
  UserModel? get currentUser => _currentUser;

  // Initialize and load saved users
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);
    
    if (usersJson != null) {
      final Map<String, dynamic> usersMap = json.decode(usersJson);
      usersMap.forEach((key, value) {
        _users[key] = UserModel.fromMap(value, key);
      });
    }

    // Load current user
    final currentUserJson = prefs.getString(_currentUserKey);
    if (currentUserJson != null) {
      final userMap = json.decode(currentUserJson);
      _currentUser = UserModel.fromMap(userMap, userMap['uid']);
    }
  }

  // Sign in with email and password
  Future<UserModel?> signInWithEmailPassword(String email, String password) async {
    final emailKey = email.toLowerCase().trim();
    final hashedPassword = _hashPassword(password);

    final user = _users[emailKey];
    if (user == null) {
      throw 'No user found with this email.';
    }

    // In real app, verify password hash
    _currentUser = user;
    await _saveCurrentUser(user);
    
    return user;
  }

  // Register with email and password
  Future<UserModel?> registerWithEmailPassword({
    required String email,
    required String password,
    required String fullName,
    String? phoneNumber,
    DateTime? dateOfBirth,
  }) async {
    final emailKey = email.toLowerCase().trim();
    
    if (_users.containsKey(emailKey)) {
      throw 'An account already exists with this email.';
    }

    final uid = _generateUid();
    final newUser = UserModel(
      uid: uid,
      email: emailKey,
      fullName: fullName,
      phoneNumber: phoneNumber,
      dateOfBirth: dateOfBirth,
      createdAt: DateTime.now(),
      totalBalance: 45250.00,
    );

    _users[emailKey] = newUser;
    await _saveUsers();
    
    _currentUser = newUser;
    await _saveCurrentUser(newUser);

    return newUser;
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    final emailKey = email.toLowerCase().trim();
    
    if (!_users.containsKey(emailKey)) {
      throw 'No user found with this email.';
    }

    // In real app, send email
    // For demo, just simulate success
    await Future.delayed(const Duration(milliseconds: 500));
  }

  // Sign out
  Future<void> signOut() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  // Update user profile
  Future<void> updateUserProfile(String uid, Map<String, dynamic> updates) async {
    if (_currentUser?.uid != uid) return;

    final emailKey = _currentUser!.email;
    final updatedUser = _users[emailKey]!.copyWith(
      fullName: updates['fullName'] ?? _currentUser!.fullName,
      phoneNumber: updates['phoneNumber'] ?? _currentUser!.phoneNumber,
      totalBalance: updates['totalBalance'] ?? _currentUser!.totalBalance,
    );

    _users[emailKey] = updatedUser;
    _currentUser = updatedUser;
    
    await _saveUsers();
    await _saveCurrentUser(updatedUser);
  }

  // Get user data
  Future<UserModel?> getUserData(String uid) async {
    if (_currentUser?.uid == uid) {
      return _currentUser;
    }
    
    return _users.values.firstWhere(
      (user) => user.uid == uid,
      orElse: () => _users.values.first,
    );
  }

  // Save users to local storage
  Future<void> _saveUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final usersMap = <String, dynamic>{};
    
    _users.forEach((key, value) {
      usersMap[key] = value.toMap();
    });
    
    await prefs.setString(_usersKey, json.encode(usersMap));
  }

  // Save current user
  Future<void> _saveCurrentUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserKey, json.encode(user.toMap()));
  }

  // Generate unique ID
  String _generateUid() {
    return DateTime.now().millisecondsSinceEpoch.toString() + 
           (DateTime.now().microsecond % 1000).toString();
  }

  // Hash password
  String _hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }
}
