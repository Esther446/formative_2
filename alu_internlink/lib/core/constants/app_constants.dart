class AppConstants {
  // App info
  static const String appName = 'ALU InternLink';
  static const String appTagline = 'Find meaningful ways to contribute.';
  static const String aluDomain = '@alueducation.com';
  static const String aluStudentDomain = '@students.alueducation.com';

  // Firestore collections
  static const String usersCollection = 'users';
  static const String startupsCollection = 'startups';
  static const String opportunitiesCollection = 'opportunities';
  static const String applicationsCollection = 'applications';
  static const String bookmarksCollection = 'bookmarks';
  static const String notificationsCollection = 'notifications';

  // Opportunity categories
  static const List<String> categories = [
    'Design',
    'Engineering',
    'Marketing',
    'Data',
    'Operations',
    'Research',
    'Content',
    'Business',
    'Other',
  ];

  // Opportunity types
  static const List<String> opportunityTypes = [
    'Part-time',
    'Full-time',
    'Volunteer',
    'Project-based',
  ];

  // Locations
  static const List<String> locations = [
    'On-campus',
    'Remote',
    'Kigali',
    'Hybrid',
  ];

  // Application statuses
  static const String statusApplied = 'applied';
  static const String statusUnderReview = 'under_review';
  static const String statusShortlisted = 'shortlisted';
  static const String statusAccepted = 'accepted';
  static const String statusClosed = 'closed';

  // Startup verification statuses
  static const String verificationPending = 'pending';
  static const String verificationApproved = 'approved';
  static const String verificationRejected = 'rejected';

  // User roles
  static const String roleStudent = 'student';
  static const String roleStartup = 'startup';
  static const String roleAdmin = 'admin';

  // SharedPreferences keys
  static const String prefOnboardingDone = 'onboarding_done';
  static const String prefUserId = 'user_id';

  // Validation
  static const int minPasswordLength = 8;
  static const int maxBioLength = 300;
  static const int maxCoverLetterLength = 1000;
}
