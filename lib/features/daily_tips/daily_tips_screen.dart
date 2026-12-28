import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_icons.dart';
import '../../core/storage/local_storage_service.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/cashora_badge.dart';
import '../../shared/widgets/cashora_button.dart';
import '../../shared/widgets/cashora_card.dart';
import '../../shared/widgets/cashora_section_header.dart';
import '../../shared/widgets/responsive_layout.dart';
import '../bookmarks/bookmark_provider.dart';
import 'daily_tip_model.dart';
import 'daily_tips_repository.dart';

/// Daily ATM Safety Tips screen featuring today's tip, categorized tips,
/// previous tips, bookmarking, and share functionality.
class DailyTipsScreen extends StatefulWidget {
  const DailyTipsScreen({super.key});

  @override
  State<DailyTipsScreen> createState() => _DailyTipsScreenState();
}

class _DailyTipsScreenState extends State<DailyTipsScreen> {
  final DailyTipsRepository _repository = const DailyTipsRepository();
  TipCategory? _selectedCategory;

  Future<void> _shareTip(DailyTip tip) async {
    final shareText = 'Cashora ATM Safety Tip — ${tip.title}: ${tip.message}';
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tip copied to clipboard for sharing: ${tip.title}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
    try {
      await Clipboard.setData(ClipboardData(text: shareText));
    } catch (_) {}
  }

  Future<void> _toggleBookmark(String id) async {
    final provider = context.read<BookmarkProvider?>();
    if (provider != null) {
      await provider.toggle(id);
      return;
    }
    final storage = context.read<LocalStorageService?>();
    if (storage != null) {
      final next = Set<String>.from(storage.bookmarks);
      if (next.contains(id)) {
        next.remove(id);
      } else {
        next.add(id);
      }
      await storage.setBookmarks(next.toList());
      if (mounted) setState(() {});
    }
  }

  bool _isBookmarked(BuildContext context, String id) {
    final provider = context.watch<BookmarkProvider?>();
    final storage = context.watch<LocalStorageService?>();
    return provider?.isBookmarked(id) ??
        (storage?.bookmarks.contains(id) ?? false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final todaysTip = _repository.getTodaysTip();
    final allTips = _repository.getAllTips();
    final previousTips = allTips.skip(1).where((tip) {
      return _selectedCategory == null || tip.category == _selectedCategory;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Daily Safety Tips')),
      body: ResponsiveContainer(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildFeaturedDailyTip(context, theme, todaysTip),
            const SizedBox(height: 20),
            const CashoraSectionHeader(
              title: 'Previous & Categorized Tips',
              subtitle: 'Filter by category, bookmark, or share with family',
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: _selectedCategory == null,
                    onSelected: (_) => setState(() => _selectedCategory = null),
                  ),
                  const SizedBox(width: 8),
                  ...TipCategory.values.map(
                    (cat) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(cat.label),
                        selected: _selectedCategory == cat,
                        onSelected: (_) => setState(() {
                          _selectedCategory =
                              _selectedCategory == cat ? null : cat;
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            ...previousTips.map(
              (tip) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _TipCard(
                  tip: tip,
                  theme: theme,
                  isBookmarked: _isBookmarked(context, tip.id),
                  onBookmark: () => _toggleBookmark(tip.id),
                  onShare: () => _shareTip(tip),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedDailyTip(
    BuildContext context,
    ThemeData theme,
    DailyTip tip,
  ) {
    final bookmarked = _isBookmarked(context, tip.id);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navyPrimary, AppColors.tealSecondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CashoraBadge(
                label: 'Tip of the Day',
                icon: AppIcons.tips,
                backgroundColor: Colors.white24,
                foregroundColor: AppColors.pureWhite,
              ),
              const SizedBox(width: 8),
              CashoraBadge(
                label: tip.category.label,
                backgroundColor: Colors.white12,
                foregroundColor: AppColors.pureWhite,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            tip.title,
            style: const TextStyle(
              color: AppColors.pureWhite,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            tip.message,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              CashoraButton(
                label: 'Share Tip',
                icon: Icons.share_outlined,
                variant: CashoraButtonVariant.secondary,
                onPressed: () => _shareTip(tip),
              ),
              CashoraButton(
                label: bookmarked ? 'Bookmarked' : 'Bookmark',
                icon: bookmarked ? AppIcons.bookmarksFilled : AppIcons.bookmarks,
                variant: CashoraButtonVariant.primary,
                onPressed: () => _toggleBookmark(tip.id),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({
    required this.tip,
    required this.theme,
    required this.isBookmarked,
    required this.onBookmark,
    required this.onShare,
  });

  final DailyTip tip;
  final ThemeData theme;
  final bool isBookmarked;
  final VoidCallback onBookmark;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return CashoraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: theme.colorScheme.secondaryContainer,
                child: Icon(tip.icon, color: theme.colorScheme.secondary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tip.title, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(tip.dayLabel, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              CashoraBadge(label: tip.category.label),
            ],
          ),
          const SizedBox(height: 10),
          Text(tip.message, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark tip',
                icon: Icon(
                  isBookmarked ? AppIcons.bookmarksFilled : AppIcons.bookmarks,
                  color: isBookmarked ? AppColors.tealSecondary : null,
                ),
                onPressed: onBookmark,
              ),
              IconButton(
                tooltip: 'Share tip',
                icon: const Icon(Icons.share_outlined),
                onPressed: onShare,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
