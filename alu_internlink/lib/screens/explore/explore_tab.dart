import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/data/demo_data.dart';
import '../../providers/opportunity_provider.dart';
import '../../providers/bookmark_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/shared_widgets.dart';
import '../opportunity/opportunity_detail_screen.dart';

class ExploreTab extends StatefulWidget {
  const ExploreTab({super.key});

  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  final _searchCtrl = TextEditingController();
  String _selectedCat = 'All';

  static const _categories = [
    'All', 'Design', 'Engineering', 'Marketing', 'Data', 'Business', 'Content', 'Other'
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final oppProvider = context.watch<OpportunityProvider>();
    final bookmarkProvider = context.watch<BookmarkProvider>();
    final auth = context.watch<AuthProvider>();

    var all = oppProvider.opportunities.isEmpty
        ? List.of(demoOpportunities)
        : List.of(oppProvider.opportunities);

    if (_selectedCat != 'All') {
      all = all.where((o) => o.category == _selectedCat).toList();
    }
    final q = _searchCtrl.text.toLowerCase();
    if (q.isNotEmpty) {
      all = all
          .where((o) =>
              o.title.toLowerCase().contains(q) ||
              o.startupName.toLowerCase().contains(q) ||
              o.category.toLowerCase().contains(q))
          .toList();
    }

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Explore',
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search opportunities...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {});
                            },
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 50,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => CategoryChip(
                label: _categories[i],
                selected: _selectedCat == _categories[i],
                onTap: () => setState(() => _selectedCat = _categories[i]),
              ),
            ),
          ),
          Container(height: 1, color: AppColors.divider),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                Text(
                  '${all.length} opportunit${all.length == 1 ? 'y' : 'ies'} found',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: all.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.search_off_rounded,
                            size: 48, color: AppColors.textMuted),
                        const SizedBox(height: 12),
                        Text('No opportunities found',
                            style: GoogleFonts.plusJakartaSans(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500)),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: all.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (ctx, i) {
                      final opp = all[i];
                      return OpportunityListTile(
                        opportunity: opp,
                        isBookmarked: bookmarkProvider.isBookmarked(opp.id),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => OpportunityDetailScreen(opportunity: opp))),
                        onBookmark: () {
                          if (auth.user != null) {
                            bookmarkProvider.toggle(auth.user!.uid, opp.id);
                          }
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
