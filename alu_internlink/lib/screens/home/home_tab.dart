import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/data/demo_data.dart';
import '../../providers/auth_provider.dart';
import '../../providers/opportunity_provider.dart';
import '../../providers/bookmark_provider.dart';
import '../../widgets/shared_widgets.dart';
import '../opportunity/opportunity_detail_screen.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  static const _categories = ['Design', 'Engineering', 'Marketing', 'Data', 'Other'];
  static const _catIcons = [
    Icons.brush_rounded,
    Icons.code_rounded,
    Icons.campaign_rounded,
    Icons.analytics_rounded,
    Icons.more_horiz_rounded,
  ];
  static const _catColors = [
    AppColors.catDesign,
    AppColors.catEngineering,
    AppColors.catMarketing,
    AppColors.catData,
    AppColors.catOther,
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final oppProvider = context.watch<OpportunityProvider>();
    final bookmarkProvider = context.watch<BookmarkProvider>();
    final userName = auth.user?.displayName ?? 'Explorer';
    final firstName = userName.split(' ').first;

    final opportunities = oppProvider.opportunities.isEmpty
        ? demoOpportunities
        : oppProvider.opportunities;
    final recommended = opportunities.isNotEmpty ? opportunities.first : null;
    final recent = opportunities.skip(1).toList();

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // ── Header ─────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, $firstName 👋',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Find meaningful ways to contribute.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Stack(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: const Icon(Icons.notifications_outlined,
                            color: AppColors.textSecondary, size: 22),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(
                        firstName.isNotEmpty ? firstName[0].toUpperCase() : '?',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Search bar (decorative, taps to explore) ───────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 20),
                    const SizedBox(width: 10),
                    Text(
                      'Search opportunities...',
                      style: GoogleFonts.plusJakartaSans(
                        color: AppColors.textMuted,
                        fontSize: 14,
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.tune_rounded, color: AppColors.textMuted, size: 18),
                  ],
                ),
              ),
            ),
          ),

          // ── Recommended ────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recommended',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                  Text('See all',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
          if (recommended != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: FeaturedOpportunityCard(
                  opportunity: recommended,
                  isBookmarked: bookmarkProvider.isBookmarked(recommended.id),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => OpportunityDetailScreen(opportunity: recommended))),
                  onBookmark: () {
                    if (auth.user != null) {
                      bookmarkProvider.toggle(auth.user!.uid, recommended.id);
                    }
                  },
                ),
              ),
            ),

          // ── Category grid ──────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: Text('Browse by category',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 90,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 16),
                itemBuilder: (_, i) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: _catColors[i].withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(_catIcons[i], color: _catColors[i], size: 24),
                    ),
                    const SizedBox(height: 5),
                    Text(_categories[i],
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ),
          ),

          // ── Recent opportunities ───────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Text('Recent opportunities',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (ctx, i) {
                final opp = recent[i];
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  child: OpportunityListTile(
                    opportunity: opp,
                    isBookmarked: bookmarkProvider.isBookmarked(opp.id),
                    onTap: () => Navigator.of(ctx).push(MaterialPageRoute(
                        builder: (_) => OpportunityDetailScreen(opportunity: opp))),
                    onBookmark: () {
                      if (auth.user != null) {
                        bookmarkProvider.toggle(auth.user!.uid, opp.id);
                      }
                    },
                  ),
                );
              },
              childCount: recent.length,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}
