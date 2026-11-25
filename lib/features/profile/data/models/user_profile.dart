import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String firstName;
  final String lastName;
  final String email;
  final String username;
  final DateTime? dateOfBirth;
  final String country;
  final String city;
  final String pinCode;
  final String phoneNumber;

  UserProfile({
    required this.firstName,
    required this.lastName,
    required this.email,
    this.username = '',
    this.dateOfBirth,
    required this.country,
    required this.city,
    required this.pinCode,
    required this.phoneNumber,
  });

  // Convert Dart object into Firestore data
  Map<String, dynamic> toMap() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'username': username,
      'dateOfBirth': dateOfBirth == null
          ? null
          : Timestamp.fromDate(dateOfBirth!),
      'country': country,
      'city': city,
      'pinCode': pinCode,
      'phoneNumber': phoneNumber,
    };
  }

  // Convert Firestore data into Dart object
  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      email: map['email'] ?? '',
      username: map['username'] ?? '',
      dateOfBirth: map['dateOfBirth'] == null
          ? null
          : (map['dateOfBirth'] as Timestamp).toDate(),
      country: map['country'] ?? '',
      city: map['city'] ?? '',
      pinCode: map['pinCode'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
    );
  }
}
