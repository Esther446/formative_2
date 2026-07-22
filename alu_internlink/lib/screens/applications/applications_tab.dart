import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/application_provider.dart';
import '../../models/application_model.dart';
import '../../widgets/shared_widgets.dart';

// Demo applications for when Firebase is not connected
final _demoApplications = [
  ApplicationModel(
    id: 'a1',
    opportunityId: '2',
    opportunityTitle: 'Flutter Developer',
    startupId: 's2',
    startupName: 'Learnify',
    studentId: 'demo',
    studentName: 'Amina Hassan',
    coverLetter: 'I am passionate about Flutter development...',
    status: 'under_review',
    appliedAt: DateTime.now().subtract(const Duration(days: 3)),
    updatedAt: DateTime.now().subtract(const Duration(days: 1)),
  ),
  ApplicationModel(
    id: 'a2',
    opportunityId: '1',
    opportunityTitle: 'UX Research Volunteer',
    startupId: 's1',
    startupName: 'EduBridge',
    studentId: 'demo',
    studentName: 'Amina Hassan',
    coverLetter: 'I would love to improve education through UX...',
    status: 'shortlisted',
    appliedAt: DateTime.now().subtract(const Duration(days: 7)),
    updatedAt: DateTime.now().subtract(const Duration(days: 2)),
  ),
  ApplicationModel(
    id: 'a3',
    opportunityId: '3',
    opportunityTitle: 'Social Media Assistant',
    startupId: 's3',
    startupName: 'GreenLoop',
    studentId: 'demo',
    studentName: 'Amina Hassan',
    coverLetter: 'I love creating impactful sustainability content...',
    status: 'closed',
    appliedAt: DateTime.now().subtract(const Duration(days: 14)),
    updatedAt: DateTime.now().subtract(const Duration(days: 7)),
  ),
];

class ApplicationsTab extends StatefulWidget {
  const ApplicationsTab({super.key});

  @override
  State<ApplicationsTab> createState() => _ApplicationsTabState();
}

class _ApplicationsTabState extends State<ApplicationsTab> {
  String _filter = 'All';
  static const _filters = ['All', 'Applied', 'Interview', 'Accepted'];

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<ApplicationProvider>();

    final applications = appProvider.applications.isEmpty
        ? _demoApplications
        : appProvider.applications;

    List<ApplicationModel> filtered;
    switch (_filter) {
      case 'Applied':
        filtered = applications
            .where((a) =>
                a.status == 'applied' || a.status == 'under_review')
            .toList();
        break;
      case 'Interview':
        filtered =
            applications.where((a) => a.status == 'shortlisted').toList();
        break;
      case 'Accepted':
        filtered =
            applications.where((a) => a.status == 'accepted').toList();
        break;
      default:
        filtered = applications;
    }

    return SafeArea(
      child: Column(
        children: [
          // ── ALU-branded header ─────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: AppColors.divider),
              ),
            ),
            child: Row(
              children: [
                // Red accent bar
                Container(
                  width: 4,
                  height: 22,
                  decoration: BoxDecoration(
                    color: AppColors.aluRed,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'My Applications',
                  style: GoogleFonts.outfit(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.aluNavy.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${applications.length}',
                    style: GoogleFonts.outfit(
                      color: AppColors.aluNavy,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Filter chips ───────────────────────────────────────────────
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            child: SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => CategoryChip(
                  label: _filters[i],
                  selected: _filter == _filters[i],
                  onTap: () => setState(() => _filter = _filters[i]),
                ),
              ),
            ),
          ),

          Container(height: 1, color: AppColors.divider),

          // ── Applications list ──────────────────────────────────────────
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: AppColors.aluNavy.withValues(alpha: 0.07),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.assignment_outlined,
                              size: 40, color: AppColors.aluNavy),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No applications yet',
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Browse opportunities and apply!',
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 10),
                    itemBuilder: (ctx, i) =>
                        _AppCard(app: filtered[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _AppCard extends StatelessWidget {
  final ApplicationModel app;
  const _AppCard({required this.app});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.aluNavy.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StartupAvatar(name: app.startupName, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.opportunityTitle,
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      app.startupName,
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.bookmark_outline_rounded,
                  size: 20, color: AppColors.textMuted),
            ],
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: AppColors.divider),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.access_time_rounded,
                  size: 13, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(
                app.timeAgo,
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              const Spacer(),
              StatusBadge(status: app.status),
            ],
          ),
        ],
      ),
    );
  }
}
