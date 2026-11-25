import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:weather_app/features/auth/data/auth_repository.dart';
import 'package:weather_app/features/profile/data/models/user_profile.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();

  bool isLoading = false;
  String? errorMessage;

  User? get currentUser => _authRepository.currentUser;

  Future<void> initialize() async {
    await _authRepository.initializeGoogleSignIn();
  }

  Future<bool> signInWithGoogle() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      await _authRepository.signInWithGoogle();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createAccountWithUsername(
      String username,
      String email,
      String password, {
        required UserProfile profile,
      }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      await _authRepository.createAccountWithUsername(
        username,
        email,
        password,
        profile: profile,
      );

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Create account using email and password
  Future<bool> createAccount(String email, String password) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      await _authRepository.createAccount(email, password);
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Login using email and password
  Future<bool> loginWithEmail(String email, String password) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      await _authRepository.loginWithEmail(email, password);
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Login using username and password
  Future<bool> loginWithUsername(
      String username,
      String password,
      ) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      await _authRepository.loginWithUsername(username, password);
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Send password reset email
  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      await _authRepository.sendPasswordResetEmail(email);
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Delete complete account

  Future<bool> deleteAccount({String? password}) async {
    try {
      isLoading = true;
      errorMessage = null;

      await _authRepository.deleteAccount(password: password);
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
    }
  }

  // Logout
  Future<void> signOut() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      await _authRepository.signOut();
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}




