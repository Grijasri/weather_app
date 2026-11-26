import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:weather_app/features/profile/data/models/user_profile.dart';

class AuthRepository {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static GoogleSignInAccount? _signedInGoogleUser;

  Future<void> initializeGoogleSignIn() async {
    await _googleSignIn.initialize(
      serverClientId:
      '255586784809-5trma3jhg95tdj221p8jk84r62p6s432.apps.googleusercontent.com',
    );
  }

  Future<UserCredential> createAccount(
      String email,
      String password,
      ) async {
    return await _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }
  Future<UserCredential> createAccountWithUsername(
      String username,
      String email,
      String password, {
        required UserProfile profile,
      }) async {
    final usernameKey = username.trim().toLowerCase();

    final credential =
    await _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    try {
      final userId = credential.user!.uid;

      final usernameRef =
      _firestore.collection('usernames').doc(usernameKey);

      final userRef = _firestore.collection('users').doc(userId);

      await _firestore.runTransaction((transaction) async {
        final usernameSnapshot = await transaction.get(usernameRef);

        if (usernameSnapshot.exists) {
          throw Exception('Username already exists');
        }

        transaction.set(usernameRef, {
          'email': email.trim(),
          'uid': userId,
        });

        transaction.set(userRef, profile.toMap());
      });

      return credential;
    } catch (e) {
      await credential.user?.delete();
      rethrow;
    }
  }

  // Login with email and password
  Future<UserCredential> loginWithEmail(
      String email,
      String password,
      ) async {
    return await _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // Login with username and password
  Future<UserCredential> loginWithUsername(
      String username,
      String password,
      ) async {
    final usernameKey = username.trim().toLowerCase();

    final usernameSnapshot =
    await _firestore.collection('usernames').doc(usernameKey).get();

    if (!usernameSnapshot.exists) {
      throw Exception('Username not found');
    }

    final email = usernameSnapshot.data()?['email'];

    if (email == null) {
      throw Exception('Email not found for this username');
    }

    return await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Sign in with Google
  Future<UserCredential> signInWithGoogle() async {
    final googleUser = await _googleSignIn.authenticate();

    // Save the Google account for Calendar API requests.
    _signedInGoogleUser = googleUser;

    final googleAuth = googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    final userCredential =
    await _firebaseAuth.signInWithCredential(credential);

    final user = userCredential.user!;

    await _firestore.collection('users').doc(user.uid).set({
      'email': user.email,
      'username': user.displayName ?? '',
    }, SetOptions(merge: true));

    return userCredential;
  }

  // Get Google Calendar access token
  Future<String> getCalendarAccessToken() async {
    const scopes = [
      'https://www.googleapis.com/auth/calendar.events',
    ];

    GoogleSignInAccount? googleUser = _signedInGoogleUser;

    // If the account is not cached, try restoring it silently.
    if (googleUser == null) {
      final lightweightAttempt =
      _googleSignIn.attemptLightweightAuthentication();

      if (lightweightAttempt != null) {
        googleUser = await lightweightAttempt;
        _signedInGoogleUser = googleUser;
      }
    }

    if (googleUser == null) {
      throw Exception(
        'Google account not available. Please sign in with Google again.',
      );
    }

    // Check whether Calendar permission was already granted.
    final authorization =
    await googleUser.authorizationClient.authorizationForScopes(
      scopes,
    );

    // Reuse the existing access token.
    if (authorization != null) {
      return authorization.accessToken;
    }

    // Request permission only if it has not already been granted.
    final newAuthorization =
    await googleUser.authorizationClient.authorizeScopes(
      scopes,
    );

    return newAuthorization.accessToken;
  }

  // Delete account
  Future<void> deleteAccount({String? password}) async {
    final user = _firebaseAuth.currentUser;

    if (user == null) {
      throw Exception('No user is currently logged in');
    }

    final uid = user.uid;

    final isGoogleUser = user.providerData.any(
          (provider) => provider.providerId == 'google.com',
    );

    // Reauthenticate the user
    if (isGoogleUser) {
      final googleUser = await _googleSignIn.authenticate();

      _signedInGoogleUser = googleUser;

      final googleAuth = googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      await user.reauthenticateWithCredential(credential);
    } else {
      if (password == null || password.isEmpty) {
        throw Exception('Please enter your password');
      }

      final email = user.email;

      if (email == null || email.isEmpty) {
        throw Exception('User email not found');
      }

      final credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );

      await user.reauthenticateWithCredential(credential);
    }

    // Get the user's Firestore profile
    final userRef = _firestore.collection('users').doc(uid);

    final profileSnapshot = await userRef.get();

    final profileData = profileSnapshot.data();

    // Find the username mapping
    final username = profileData?['username'] as String?;

    DocumentReference<Map<String, dynamic>>? usernameRef;

    if (username != null && username.trim().isNotEmpty) {
      final usernameKey = username.trim().toLowerCase();

      final possibleUsernameRef =
      _firestore.collection('usernames').doc(usernameKey);

      final usernameSnapshot = await possibleUsernameRef.get();

      if (usernameSnapshot.exists &&
          usernameSnapshot.data()?['uid'] == uid) {
        usernameRef = possibleUsernameRef;
      }
    }

    // Delete username mapping first
    if (usernameRef != null) {
      await usernameRef.delete();
    }

    // Delete user's Firestore profile
    if (profileSnapshot.exists) {
      await userRef.delete();
    }

    // Delete Firebase Authentication account LAST
    await user.delete();

    // Sign out of Google if applicable
    if (isGoogleUser) {
      await _googleSignIn.signOut();
      _signedInGoogleUser = null;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    await _googleSignIn.signOut();

    // Clear cached Google account
    _signedInGoogleUser = null;
  }

  // Current Firebase user
  User? get currentUser => _firebaseAuth.currentUser;

  // Listen to authentication changes
  Stream<User?> get authStateChanges =>
      _firebaseAuth.authStateChanges();

  // Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    await _firebaseAuth.sendPasswordResetEmail(
      email: email.trim(),
    );
  }
}
