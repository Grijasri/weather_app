import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:weather_app/features/auth/data/auth_repository.dart';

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
  Future<bool> createAccountWithUsername(
      String username,
      String email,
      String password,
      ) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      await _authRepository.createAccountWithUsername(
        username,
        email,
        password,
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
  Future<void> signOut() async {
    await _authRepository.signOut();
    notifyListeners();
  }
}

