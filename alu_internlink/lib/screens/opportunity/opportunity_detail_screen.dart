import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/opportunity_model.dart';
import '../../providers/bookmark_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/shared_widgets.dart';
import 'apply_screen.dart';

class OpportunityDetailScreen extends StatelessWidget {
  final OpportunityModel opportunity;
  const OpportunityDetailScreen({super.key, required this.opportunity});

  @override
  Widget build(BuildContext context) {
    final bookmarks = context.watch<BookmarkProvider>();
    final auth = context.watch<AuthProvider>();
    final isBookmarked = bookmarks.isBookmarked(opportunity.id);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── App bar ───────────────────────────────────────────────────
          SliverAppBar(
            backgroundColor: AppColors.surface,
            pinned: true,
            elevation: 0,
            leading: IconButton(
              icon: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded,
                    size: 16, color: AppColors.textPrimary),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text('Opportunity Details',
                style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: AppColors.textPrimary)),
            actions: [
              IconButton(
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_outline_rounded,
                  color: isBookmarked ? AppColors.primary : AppColors.textMuted,
                ),
                onPressed: () {
                  if (auth.user != null) {
                    bookmarks.toggle(auth.user!.uid, opportunity.id);
                  }
                },
              ),
              IconButton(
                icon: const Icon(Icons.share_outlined,
                    color: AppColors.textMuted),
                onPressed: () {},
              ),
            ],
          ),

          // ── Content ────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Startup info
                  Row(
                    children: [
                      StartupAvatar(
                        logoUrl: opportunity.startupLogoUrl,
                        name: opportunity.startupName,
                        size: 56,
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(opportunity.title,
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary)),
                          const SizedBox(height: 3),
                          Text(opportunity.startupName,
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Skill tags
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: opportunity.skills
                        .map((s) => SkillTag(label: s))
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                  // Meta info
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Column(
                      children: [
                        _MetaRow(
                          icon: Icons.access_time_rounded,
                          text: opportunity.weeklyHours != null
                              ? '${opportunity.type} (${opportunity.weeklyHours}/week)'
                              : opportunity.type,
                        ),
                        const SizedBox(height: 10),
                        _MetaRow(
                          icon: Icons.location_on_outlined,
                          text: opportunity.location,
                        ),
                        const SizedBox(height: 10),
                        _MetaRow(
                          icon: Icons.calendar_today_outlined,
                          text: opportunity.timeAgo,
                        ),
                        if (opportunity.duration != null) ...[
                          const SizedBox(height: 10),
                          _MetaRow(
                            icon: Icons.hourglass_bottom_rounded,
                            text: 'Duration: ${opportunity.duration}',
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // About
                  Text('About',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                  const SizedBox(height: 8),
                  Text(opportunity.description,
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          height: 1.7)),
                  const SizedBox(height: 24),
                  // Skills required
                  Text('Skills required',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: opportunity.skills
                        .map((s) => SkillTag(label: s, color: AppColors.primary))
                        .toList(),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      // ── Apply button ──────────────────────────────────────────────────
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: const Border(top: BorderSide(color: AppColors.cardBorder)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, -4))
          ],
        ),
        child: ElevatedButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ApplyScreen(opportunity: opportunity),
            ),
          ),
          child: const Text('Apply Now'),
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _MetaRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text,
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 13, color: AppColors.textSecondary)),
        ),
      ],
    );
  }
}
