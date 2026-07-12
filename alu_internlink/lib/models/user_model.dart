import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String role; // 'student' | 'startup' | 'admin'
  final String? photoUrl;
  final String? university;
  final String? graduationYear;
  final String? bio;
  final String? location;
  final List<String> skills;
  final String? startupId; // populated if role == 'startup'
  final DateTime createdAt;

  const UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
    this.photoUrl,
    this.university,
    this.graduationYear,
    this.bio,
    this.location,
    this.skills = const [],
    this.startupId,
    required this.createdAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? '',
      role: data['role'] ?? 'student',
      photoUrl: data['photoUrl'],
      university: data['university'],
      graduationYear: data['graduationYear'],
      bio: data['bio'],
      location: data['location'],
      skills: List<String>.from(data['skills'] ?? []),
      startupId: data['startupId'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'displayName': displayName,
      'role': role,
      'photoUrl': photoUrl,
      'university': university,
      'graduationYear': graduationYear,
      'bio': bio,
      'location': location,
      'skills': skills,
      'startupId': startupId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  UserModel copyWith({
    String? displayName,
    String? photoUrl,
    String? university,
    String? graduationYear,
    String? bio,
    String? location,
    List<String>? skills,
    String? startupId,
  }) {
    return UserModel(
      uid: uid,
      email: email,
      displayName: displayName ?? this.displayName,
      role: role,
      photoUrl: photoUrl ?? this.photoUrl,
      university: university ?? this.university,
      graduationYear: graduationYear ?? this.graduationYear,
      bio: bio ?? this.bio,
      location: location ?? this.location,
      skills: skills ?? this.skills,
      startupId: startupId ?? this.startupId,
      createdAt: createdAt,
    );
  }
}
