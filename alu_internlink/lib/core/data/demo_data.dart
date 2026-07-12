import '../../models/opportunity_model.dart';

/// Demo opportunities used when Firebase is not yet connected.
/// In production these come from Firestore real-time streams.
final List<OpportunityModel> demoOpportunities = [
  OpportunityModel(
    id: '1', startupId: 's1', startupName: 'EduBridge',
    title: 'UX Research Volunteer',
    description: 'Join EduBridge to conduct user research and improve learning experiences across Africa. You will run interviews, synthesize findings, and present insights to the product team.',
    category: 'Design', skills: ['UX Design', 'Research', 'Figma'],
    type: 'Volunteer', location: 'Remote',
    weeklyHours: '4–6 hrs', duration: '3 months',
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
  ),
  OpportunityModel(
    id: '2', startupId: 's2', startupName: 'Learnify',
    title: 'Flutter Developer',
    description: 'Build mobile app features using Flutter and Firebase for our learning platform. You\'ll work on real screens, state management, and Firebase integration in a collaborative team.',
    category: 'Engineering', skills: ['Flutter', 'Dart', 'Firebase'],
    type: 'Part-time', location: 'On-campus',
    weeklyHours: '8–10 hrs', duration: '6 months',
    createdAt: DateTime.now().subtract(const Duration(days: 3)),
  ),
  OpportunityModel(
    id: '3', startupId: 's3', startupName: 'GreenLoop',
    title: 'Social Media Assistant',
    description: 'Create and manage content to grow GreenLoop\'s social media presence on Instagram, Twitter, and LinkedIn. Develop campaigns around sustainability topics.',
    category: 'Marketing', skills: ['Social Media', 'Content Writing', 'Canva'],
    type: 'Part-time', location: 'Kigali',
    weeklyHours: '5–8 hrs', duration: '4 months',
    createdAt: DateTime.now().subtract(const Duration(days: 5)),
  ),
  OpportunityModel(
    id: '4', startupId: 's4', startupName: 'DataNest',
    title: 'Data Analyst Intern',
    description: 'Build dashboards and automate reporting pipelines using Python and Tableau for our data-driven clients across East Africa.',
    category: 'Data', skills: ['Python', 'Tableau', 'SQL'],
    type: 'Full-time', location: 'Hybrid',
    weeklyHours: '20 hrs', duration: '3 months',
    createdAt: DateTime.now().subtract(const Duration(days: 7)),
  ),
  OpportunityModel(
    id: '5', startupId: 's5', startupName: 'AgriTech Hub',
    title: 'Business Development Intern',
    description: 'Identify market opportunities and build partnerships with agricultural cooperatives across Rwanda and Uganda.',
    category: 'Business', skills: ['Research', 'Communication', 'Excel'],
    type: 'Part-time', location: 'On-campus',
    weeklyHours: '6–8 hrs', duration: '3 months',
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
  ),
  OpportunityModel(
    id: '6', startupId: 's6', startupName: 'HealthPing',
    title: 'Content Creator',
    description: 'Write blog posts and produce short-form video content about digital health solutions for African audiences.',
    category: 'Content', skills: ['Writing', 'Video Editing', 'SEO'],
    type: 'Part-time', location: 'Remote',
    weeklyHours: '4 hrs', duration: '2 months',
    createdAt: DateTime.now().subtract(const Duration(hours: 10)),
  ),
];
