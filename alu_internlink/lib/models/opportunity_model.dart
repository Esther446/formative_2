import 'package:cloud_firestore/cloud_firestore.dart';

class OpportunityModel {
  final String id;
  final String startupId;
  final String startupName;
  final String? startupLogoUrl;
  final String title;
  final String description;
  final String category;
  final List<String> skills;
  final String type; // 'Part-time' | 'Full-time' | 'Volunteer' | 'Project-based'
  final String location; // 'Remote' | 'On-campus' | 'Kigali' | 'Hybrid'
  final String? weeklyHours;
  final String? duration;
  final bool isActive;
  final DateTime createdAt;

  const OpportunityModel({
    required this.id,
    required this.startupId,
    required this.startupName,
    this.startupLogoUrl,
    required this.title,
    required this.description,
    required this.category,
    this.skills = const [],
    required this.type,
    required this.location,
    this.weeklyHours,
    this.duration,
    this.isActive = true,
    required this.createdAt,
  });

  factory OpportunityModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return OpportunityModel(
      id: doc.id,
      startupId: data['startupId'] ?? '',
      startupName: data['startupName'] ?? '',
      startupLogoUrl: data['startupLogoUrl'],
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? 'Other',
      skills: List<String>.from(data['skills'] ?? []),
      type: data['type'] ?? 'Part-time',
      location: data['location'] ?? 'On-campus',
      weeklyHours: data['weeklyHours'],
      duration: data['duration'],
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'startupId': startupId,
      'startupName': startupName,
      'startupLogoUrl': startupLogoUrl,
      'title': title,
      'description': description,
      'category': category,
      'skills': skills,
      'type': type,
      'location': location,
      'weeklyHours': weeklyHours,
      'duration': duration,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inDays > 0) return 'Posted ${diff.inDays}d ago';
    if (diff.inHours > 0) return 'Posted ${diff.inHours}h ago';
    return 'Just posted';
  }
}
