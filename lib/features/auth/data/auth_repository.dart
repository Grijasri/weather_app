import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthRepository {
  // Firebase Authentication instance
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // Google Sign-In instance
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  // Initialize Google Sign-In
  Future<void> initializeGoogleSignIn() async {
    await _googleSignIn.initialize();
  }

  // Create account using email and password
  Future<UserCredential> createAccount(
      String email,
      String password,
      ) async {
    return await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Login using email and password
  Future<UserCredential> loginWithEmail(
      String email,
      String password,
      ) async {
    return await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Google Sign-In
  Future<UserCredential> signInWithGoogle() async {
    final GoogleSignInAccount googleUser =
    await _googleSignIn.authenticate();

    final GoogleSignInAuthentication googleAuth =
        googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    return await _firebaseAuth.signInWithCredential(credential);
  }

  // Logout
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    await _googleSignIn.signOut();
  }

  // Get current user
  User? get currentUser => _firebaseAuth.currentUser;

  // Listen to authentication changes
  Stream<User?> get authStateChanges =>
      _firebaseAuth.authStateChanges();
}
