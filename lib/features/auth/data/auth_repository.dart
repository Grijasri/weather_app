import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthRepository {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> initializeGoogleSignIn() async {
    await _googleSignIn.initialize();
  }

  Future<UserCredential> createAccount(
      String email,
      String password,
      ) async {
    return await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential> createAccountWithUsername(
      String username,
      String email,
      String password,
      ) async {
    final usernameKey = username.trim().toLowerCase();

    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    try {
      final userId = credential.user!.uid;

      final usernameRef =
      _firestore.collection('usernames').doc(usernameKey);

      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(usernameRef);

        if (snapshot.exists) {
          throw Exception('Username is already taken');
        }

        transaction.set(usernameRef, {
          'email': email.trim(),
          'uid': userId,
        });

        transaction.set(
          _firestore.collection('users').doc(userId),
          {
            'username': username.trim(),
            'email': email.trim(),
          },
        );
      });

      return credential;
    } catch (e) {
      await credential.user?.delete();
      rethrow;
    }
  }

  Future<UserCredential> loginWithEmail(
      String email,
      String password,
      ) async {
    return await _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }
  Future<UserCredential> loginWithUsername(
      String username,
      String password,
      ) async {
    final usernameKey = username.trim().toLowerCase();

    final document = await _firestore
        .collection('usernames')
        .doc(usernameKey)
        .get();

    if (!document.exists) {
      throw Exception('Username not found');
    }

    final email = document.data()?['email'] as String?;

    if (email == null) {
      throw Exception('Email not found for this username');
    }

    return await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }
  Future<UserCredential> signInWithGoogle() async {
    final GoogleSignInAccount googleUser =
    await _googleSignIn.authenticate();

    final GoogleSignInAuthentication googleAuth =
        googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    final userCredential =
    await _firebaseAuth.signInWithCredential(credential);
    final user = userCredential.user!;

    await _firestore.collection('users').doc(user.uid).set({
      'email': user.email,
      'username': user.displayName ?? 'User',
    }, SetOptions(merge: true));

    return userCredential;
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    await _googleSignIn.signOut();
  }
  User? get currentUser => _firebaseAuth.currentUser;

  Stream<User?> get authStateChanges =>
      _firebaseAuth.authStateChanges();
  // Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    await _firebaseAuth.sendPasswordResetEmail(
      email: email.trim(),
    );
  }
}

