import 'package:cloud_firestore/cloud_firestore.dart';

class StartupModel {
  final String id;
  final String name;
  final String tagline;
  final String description;
  final String? logoUrl;
  final String category;
  final String ownerId;
  final bool verified;
  final String verificationStatus; // 'pending' | 'approved' | 'rejected'
  final String? verificationNote;
  final String? aluRecognitionId; // ID provided during verification
  final int? teamSize;
  final String? website;
  final String? linkedIn;
  final DateTime createdAt;

  const StartupModel({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    this.logoUrl,
    required this.category,
    required this.ownerId,
    this.verified = false,
    this.verificationStatus = 'pending',
    this.verificationNote,
    this.aluRecognitionId,
    this.teamSize,
    this.website,
    this.linkedIn,
    required this.createdAt,
  });

  factory StartupModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return StartupModel(
      id: doc.id,
      name: data['name'] ?? '',
      tagline: data['tagline'] ?? '',
      description: data['description'] ?? '',
      logoUrl: data['logoUrl'],
      category: data['category'] ?? 'Other',
      ownerId: data['ownerId'] ?? '',
      verified: data['verified'] ?? false,
      verificationStatus: data['verificationStatus'] ?? 'pending',
      verificationNote: data['verificationNote'],
      aluRecognitionId: data['aluRecognitionId'],
      teamSize: data['teamSize'],
      website: data['website'],
      linkedIn: data['linkedIn'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'tagline': tagline,
      'description': description,
      'logoUrl': logoUrl,
      'category': category,
      'ownerId': ownerId,
      'verified': verified,
      'verificationStatus': verificationStatus,
      'verificationNote': verificationNote,
      'aluRecognitionId': aluRecognitionId,
      'teamSize': teamSize,
      'website': website,
      'linkedIn': linkedIn,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  StartupModel copyWith({
    String? name,
    String? tagline,
    String? description,
    String? logoUrl,
    String? category,
    bool? verified,
    String? verificationStatus,
    String? verificationNote,
    String? aluRecognitionId,
    int? teamSize,
    String? website,
    String? linkedIn,
  }) {
    return StartupModel(
      id: id,
      name: name ?? this.name,
      tagline: tagline ?? this.tagline,
      description: description ?? this.description,
      logoUrl: logoUrl ?? this.logoUrl,
      category: category ?? this.category,
      ownerId: ownerId,
      verified: verified ?? this.verified,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      verificationNote: verificationNote ?? this.verificationNote,
      aluRecognitionId: aluRecognitionId ?? this.aluRecognitionId,
      teamSize: teamSize ?? this.teamSize,
      website: website ?? this.website,
      linkedIn: linkedIn ?? this.linkedIn,
      createdAt: createdAt,
    );
  }
}
