// lib/features/authentication/provider/auth_provider.dart

import 'dart:io'; 
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart'; // ⭐ NEW: Import path_provider
import 'package:school_management_app/core/database/database_helper.dart';
import 'package:school_management_app/core/models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isAuthenticated = false;
  // State for tracking ongoing profile update operations
  bool _isLoading = false; 

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _isAuthenticated;
  String? get userRole => _currentUser?.role;
  // Getter for the loading state
  bool get isLoading => _isLoading; 

  // Private helper to set loading state and notify listeners
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // --- Login Logic (Unchanged) ---
  Future<bool> login(String email, String password) async {
    // NOTE: In a real app, you must hash the password here (e.g., using 'crypto' package)
    String passwordHash = password; // In production, this would be a secure hash

    final userMap = await DatabaseHelper.instance.loginUser(email, passwordHash);

    if (userMap != null) {
      _currentUser = UserModel.fromMap(userMap);
      _isAuthenticated = true;
      notifyListeners();
      return true;
    } else {
      _currentUser = null;
      _isAuthenticated = false;
      notifyListeners();
      return false;
    }
  }

  // --- Logout Logic (Unchanged) ---
  void logout() {
    _currentUser = null;
    _isAuthenticated = false;
    notifyListeners();
  }

  // --- Profile Update Logic (Name, Email, Image) ---

  /// Updates the user's name, email, and optionally the profile picture.
  Future<bool> updateUserNameAndEmail({
    required String newName,
    required String newEmail,
    File? profilePicFile,
  }) async {
    if (_currentUser == null || _currentUser!.id == null) return false;

    _setLoading(true);
    String? newProfilePicUrl = _currentUser!.profilePicUrl; // Start with current URL

    try {
      // ⭐ CORE FIX: Save the local file to a persistent path
      if (profilePicFile != null) {
        final appDir = await getApplicationDocumentsDirectory();
        // Use user ID and timestamp to create a unique file name
        final fileName = 'profile_${_currentUser!.id!}_${DateTime.now().millisecondsSinceEpoch}.png'; 
        final savedFile = await profilePicFile.copy('${appDir.path}/$fileName');
        
        // Store the *local path* in the database and state
        newProfilePicUrl = savedFile.path; 
        debugPrint('New Profile Image saved to local path: $newProfilePicUrl');
      }

      // 1. Prepare data for the database transaction
      final updatedData = {
        'name': newName,
        'email': newEmail,
        'profile_pic_url': newProfilePicUrl, // Now stores the local file path
      };

      // Prepare the new immutable UserModel instance
      final updatedUser = _currentUser!.copyWith(
        name: newName,
        email: newEmail,
        profilePicUrl: newProfilePicUrl,
      );

      // 2. Update the database entry
      final success = await DatabaseHelper.instance.updateUser(
        _currentUser!.id!,
        updatedData,
      );

      if (success > 0) {
        // 3. If the database update is successful, update the local state
        _currentUser = updatedUser;
        
        notifyListeners(); 
        _setLoading(false);
        return true;
      } else {
        _setLoading(false);
        return false;
      }
    } catch (e) {
      debugPrint('Error updating profile: $e');
      _setLoading(false);
      return false;
    }
  }

  // ⭐ NEW: Change Password Logic (Unchanged)
  
  /// Updates the user's password after verifying the old password.
  /// Returns null on success, or an error message string on failure.
  Future<String?> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    if (_currentUser == null || _currentUser!.id == null) {
      return 'User not logged in.';
    }

    _setLoading(true);

    try {
      // 1. Verify the old password
      if (_currentUser!.passwordHash != oldPassword) {
        _setLoading(false);
        return 'The current password you entered is incorrect.';
      }

      // 2. Prepare the new password hash (using the plain password for this demo)
      String newPasswordHash = newPassword; 
      
      // 3. Update the database using the specialized updatePassword method
      final success = await DatabaseHelper.instance.updatePassword(
        _currentUser!.id!,
        newPasswordHash, 
      );

      if (success > 0) {
        // 4. Update the local user model with the new password hash
        _currentUser = _currentUser!.copyWith(
          passwordHash: newPasswordHash,
        );
        notifyListeners();
        _setLoading(false);
        return null; // Success
      } else {
        _setLoading(false);
        return 'Failed to update password in database.';
      }
    } catch (e) {
      debugPrint('Error changing password: $e');
      _setLoading(false);
      return 'An unexpected error occurred.';
    }
  }
}