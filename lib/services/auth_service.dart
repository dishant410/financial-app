import '../models/user_model.dart';
import 'local_auth_service.dart';

/// Authentication Service
/// Currently using local storage for demo
/// Can be easily switched to Firebase when deployed
class AuthService {
  final LocalAuthService _localAuth = LocalAuthService();
  bool _initialized = false;

  // Initialize the service
  Future<void> initialize() async {
    if (!_initialized) {
      await _localAuth.initialize();
      _initialized = true;
    }
  }

  // Get current user
  UserModel? get currentUser => _localAuth.currentUser;

  // Auth state changes stream (simplified for local auth)
  Stream<UserModel?> get authStateChanges async* {
    await initialize();
    yield _localAuth.currentUser;
  }

  // Sign in with email and password
  Future<UserModel?> signInWithEmailPassword(String email, String password) async {
    await initialize();
    
    try {
      return await _localAuth.signInWithEmailPassword(email, password);
    } catch (e) {
      throw _handleAuthError(e.toString());
    }
  }

  // Register with email and password
  Future<UserModel?> registerWithEmailPassword({
    required String email,
    required String password,
    required String fullName,
    String? phoneNumber,
    DateTime? dateOfBirth,
  }) async {
    await initialize();
    
    try {
      return await _localAuth.registerWithEmailPassword(
        email: email,
        password: password,
        fullName: fullName,
        phoneNumber: phoneNumber,
        dateOfBirth: dateOfBirth,
      );
    } catch (e) {
      throw _handleAuthError(e.toString());
    }
  }

  // Get user data from storage
  Future<UserModel?> getUserData(String uid) async {
    await initialize();
    
    try {
      return await _localAuth.getUserData(uid);
    } catch (e) {
      throw 'Failed to fetch user data.';
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    await initialize();
    
    try {
      await _localAuth.resetPassword(email);
    } catch (e) {
      throw _handleAuthError(e.toString());
    }
  }

  // Sign out
  Future<void> signOut() async {
    await initialize();
    
    try {
      await _localAuth.signOut();
    } catch (e) {
      throw 'Failed to sign out.';
    }
  }

  // Update user profile
  Future<void> updateUserProfile(String uid, Map<String, dynamic> updates) async {
    await initialize();
    
    try {
      await _localAuth.updateUserProfile(uid, updates);
    } catch (e) {
      throw 'Failed to update profile.';
    }
  }

  // Handle auth errors
  String _handleAuthError(String error) {
    if (error.contains('already exists')) {
      return 'An account already exists with this email.';
    } else if (error.contains('No user found')) {
      return 'No user found with this email.';
    } else if (error.contains('weak')) {
      return 'The password is too weak.';
    } else if (error.contains('invalid')) {
      return 'Invalid email address.';
    }
    return error;
  }
}
