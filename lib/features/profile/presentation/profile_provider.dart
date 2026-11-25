
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/profile_repository.dart';
import '../data/models/user_profile.dart';

class ProfileProvider extends ChangeNotifier {
  final ProfileRepository _repository = ProfileRepository();

  UserProfile? userProfile;
  bool isLoading = false;
  String? errorMessage;

  // Fetch profile of currently logged-in user
  Future<void> fetchProfile() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('No user is logged in');
      }

      userProfile = await _repository.getUserProfile(user.uid);

      if (userProfile == null) {
        throw Exception('Profile not found');
      }
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Update profile
  Future<bool> updateProfile(UserProfile profile) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('No user is logged in');
      }

      await _repository.updateUserProfile(user.uid, profile);

      userProfile = profile;
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Delete profile document
  Future<bool> deleteProfile() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('No user is logged in');
      }

      await _repository.deleteUserProfile(user.uid);

      userProfile = null;
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
