import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_icons.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/storage/local_storage_service.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/cashora_badge.dart';
import '../../shared/widgets/cashora_button.dart';
import '../../shared/widgets/cashora_card.dart';
import '../../shared/widgets/responsive_layout.dart';
import 'bookmark_model.dart';
import 'bookmark_provider.dart';
import 'bookmark_repository.dart';

/// Displays saved lessons, safety tips, and customer rights with filtering and removal.
class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  final BookmarkRepository _repository = const BookmarkRepository();
  BookmarkCategory? _selectedFilter;

  Future<void> _removeBookmark(BuildContext context, BookmarkItem item) async {
    final provider = context.read<BookmarkProvider?>();
    if (provider != null) {
      await provider.remove(item.id);
    } else {
      final storage = context.read<LocalStorageService?>();
      if (storage != null) {
        final next = List<String>.from(storage.bookmarks)..remove(item.id);
        await storage.setBookmarks(next);
        if (mounted) setState(() {});
      }
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed "${item.title}" from bookmarks'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<BookmarkProvider?>();
    final storage = context.watch<LocalStorageService?>();
    final savedIds =
        provider?.ids ?? Set<String>.from(storage?.bookmarks ?? const []);
    final allSaved = _repository.getSavedItems(savedIds);
    final filtered = _selectedFilter == null
        ? allSaved
        : allSaved.where((item) => item.category == _selectedFilter).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Bookmarks')),
      body: ResponsiveContainer(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.navyPrimary, AppColors.tealSecondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const Icon(
                    AppIcons.bookmarksFilled,
                    color: AppColors.pureWhite,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bookmarked Content',
                          style: TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Quick offline access to saved lessons, safety tips, and RBI rights.',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  CashoraBadge(
                    label: '${allSaved.length} Saved',
                    backgroundColor: Colors.white24,
                    foregroundColor: AppColors.pureWhite,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: _selectedFilter == null,
                    onSelected: (_) => setState(() => _selectedFilter = null),
                  ),
                  const SizedBox(width: 8),
                  ...BookmarkCategory.values.map(
                    (category) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(category.label),
                        selected: _selectedFilter == category,
                        onSelected: (_) => setState(() {
                          _selectedFilter = _selectedFilter == category
                              ? null
                              : category;
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (filtered.isEmpty)
              CashoraCard(
                child: Column(
                  children: [
                    Icon(
                      AppIcons.bookmarks,
                      size: 44,
                      color: theme.colorScheme.secondary,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      allSaved.isEmpty
                          ? 'No bookmarks saved yet'
                          : 'No saved items in this category',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tap the bookmark icon on any ATM safety lesson, safety tip, or customer right to save it here.',
                      style: theme.textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 14),
                    CashoraButton(
                      label: 'Browse ATM Safety',
                      icon: AppIcons.safety,
                      variant: CashoraButtonVariant.secondary,
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRoutes.safety),
                    ),
                  ],
                ),
              )
            else
              ...filtered.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: CashoraCard(
                    onTap: () => Navigator.pushNamed(context, item.route),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundColor: theme.colorScheme.secondaryContainer,
                          child: Icon(
                            item.icon,
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CashoraBadge(label: item.category.label),
                              const SizedBox(height: 6),
                              Text(
                                item.title,
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.summary,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remove bookmark',
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.danger,
                          ),
                          onPressed: () => _removeBookmark(context, item),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
