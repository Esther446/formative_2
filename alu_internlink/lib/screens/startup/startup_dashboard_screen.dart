import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/startup_provider.dart';
import '../../providers/application_provider.dart';
import '../../models/opportunity_model.dart';
import '../../widgets/shared_widgets.dart';
import 'post_opportunity_screen.dart';
import 'verification_screen.dart';

class StartupDashboardScreen extends StatelessWidget {
  const StartupDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final startupProvider = context.watch<StartupProvider>();
    final appProvider = context.watch<ApplicationProvider>();
    final startup = startupProvider.startup;
    final opportunities = startupProvider.opportunities;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(startup?.name ?? 'Dashboard',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700)),
        actions: [
          if (startup != null && !startup.verified)
            TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const VerificationScreen()),
              ),
              icon: const Icon(Icons.verified_outlined,
                  size: 16, color: AppColors.warning),
              label: Text('Get Verified',
                  style: GoogleFonts.plusJakartaSans(
                      color: AppColors.warning,
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // In demo mode posting is always allowed.
          // With live Firebase: check startup?.verified == true before allowing.
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const PostOpportunityScreen()),
          );
        },
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text('Post Opportunity',
            style: GoogleFonts.plusJakartaSans(
                color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Verification status banner
            if (startup != null && !startup.verified)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.pending_rounded,
                        color: AppColors.warning, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        startup.verificationStatus == 'pending'
                            ? 'Verification pending — ALU admin will review your startup.'
                            : 'Submit your ALU Startup ID to get verified and post opportunities.',
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            // Stats
            Row(
              children: [
                _DashStat(
                    label: 'Active Roles',
                    value: opportunities.where((o) => o.isActive).length.toString(),
                    icon: Icons.work_outline_rounded,
                    color: AppColors.primary),
                const SizedBox(width: 12),
                _DashStat(
                    label: 'Applicants',
                    value: appProvider.applications.length.toString(),
                    icon: Icons.people_outline_rounded,
                    color: AppColors.success),
              ],
            ),
            const SizedBox(height: 24),
            Text('Posted Opportunities',
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            if (opportunities.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: [
                      const Icon(Icons.post_add_rounded,
                          size: 48, color: AppColors.textMuted),
                      const SizedBox(height: 12),
                      Text('No opportunities posted yet',
                          style: GoogleFonts.plusJakartaSans(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              )
            else
              ...opportunities.map((opp) => _OppDashCard(opp: opp)),
          ],
        ),
      ),
    );
  }
}

class _DashStat extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _DashStat({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(value,
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
            Text(label,
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _OppDashCard extends StatelessWidget {
  final OpportunityModel opp;
  const _OppDashCard({required this.opp});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(opp.title,
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 4),
                Row(children: [
                  SkillTag(label: opp.type, color: AppColors.primary),
                  const SizedBox(width: 6),
                  SkillTag(label: opp.location, color: AppColors.success),
                ]),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: opp.isActive
                  ? AppColors.success.withValues(alpha: 0.1)
                  : AppColors.textMuted.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              opp.isActive ? 'Active' : 'Closed',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: opp.isActive ? AppColors.success : AppColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
