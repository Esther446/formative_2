import 'package:cloud_firestore/cloud_firestore.dart';

class ApplicationModel {
  final String id;
  final String opportunityId;
  final String opportunityTitle;
  final String startupId;
  final String startupName;
  final String? startupLogoUrl;
  final String studentId;
  final String studentName;
  final String coverLetter;
  final String? resumeUrl;
  final String status; // 'applied' | 'under_review' | 'shortlisted' | 'accepted' | 'closed'
  final DateTime appliedAt;
  final DateTime updatedAt;

  const ApplicationModel({
    required this.id,
    required this.opportunityId,
    required this.opportunityTitle,
    required this.startupId,
    required this.startupName,
    this.startupLogoUrl,
    required this.studentId,
    required this.studentName,
    required this.coverLetter,
    this.resumeUrl,
    required this.status,
    required this.appliedAt,
    required this.updatedAt,
  });

  factory ApplicationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ApplicationModel(
      id: doc.id,
      opportunityId: data['opportunityId'] ?? '',
      opportunityTitle: data['opportunityTitle'] ?? '',
      startupId: data['startupId'] ?? '',
      startupName: data['startupName'] ?? '',
      startupLogoUrl: data['startupLogoUrl'],
      studentId: data['studentId'] ?? '',
      studentName: data['studentName'] ?? '',
      coverLetter: data['coverLetter'] ?? '',
      resumeUrl: data['resumeUrl'],
      status: data['status'] ?? 'applied',
      appliedAt: (data['appliedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'opportunityId': opportunityId,
      'opportunityTitle': opportunityTitle,
      'startupId': startupId,
      'startupName': startupName,
      'startupLogoUrl': startupLogoUrl,
      'studentId': studentId,
      'studentName': studentName,
      'coverLetter': coverLetter,
      'resumeUrl': resumeUrl,
      'status': status,
      'appliedAt': Timestamp.fromDate(appliedAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  ApplicationModel copyWith({String? status, DateTime? updatedAt}) {
    return ApplicationModel(
      id: id,
      opportunityId: opportunityId,
      opportunityTitle: opportunityTitle,
      startupId: startupId,
      startupName: startupName,
      startupLogoUrl: startupLogoUrl,
      studentId: studentId,
      studentName: studentName,
      coverLetter: coverLetter,
      resumeUrl: resumeUrl,
      status: status ?? this.status,
      appliedAt: appliedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get statusLabel {
    switch (status) {
      case 'applied': return 'Applied';
      case 'under_review': return 'Under Review';
      case 'shortlisted': return 'Shortlisted';
      case 'accepted': return 'Accepted';
      case 'closed': return 'Closed';
      default: return status;
    }
  }

  String get timeAgo {
    final diff = DateTime.now().difference(appliedAt);
    if (diff.inDays > 0) return 'Applied ${diff.inDays}d ago';
    if (diff.inHours > 0) return 'Applied ${diff.inHours}h ago';
    return 'Just applied';
  }
}
