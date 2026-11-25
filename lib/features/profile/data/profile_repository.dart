
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'models/user_profile.dart';

class ProfileRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get the logged-in user's profile
  Future<UserProfile?> getUserProfile(String userId) async {
    final document = await _firestore
        .collection('users')
        .doc(userId)
        .get();

    if (!document.exists || document.data() == null) {
      return null;
    }

    return UserProfile.fromMap(document.data()!);
  }

  // Update the user's profile
  Future<void> updateUserProfile(
      String userId,
      UserProfile profile,
      ) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .set(
      profile.toMap(),
      SetOptions(merge: true),
    );
  }

  // Delete the user's profile document
  Future<void> deleteUserProfile(String userId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .delete();
  }
}
