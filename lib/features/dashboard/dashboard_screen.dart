import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_icons.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/storage/local_storage_service.dart';
import '../../core/theme/app_colors.dart';
import '../../data/repositories/module_repository.dart';
import '../../features/bookmarks/bookmark_provider.dart';
import '../../features/bookmarks/bookmark_repository.dart';
import '../../shared/widgets/cashora_animated_reveal.dart';
import '../../shared/widgets/cashora_badge.dart';
import '../../shared/widgets/cashora_button.dart';
import '../../shared/widgets/cashora_card.dart';
import '../../shared/widgets/cashora_hero_header.dart';
import '../../shared/widgets/cashora_section_header.dart';
import '../../shared/widgets/responsive_layout.dart';

/// Cashora Home Dashboard featuring welcome banner, search, daily tip,
/// quick actions, progress summary, and learning categories.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.onSelectTab});

  final ValueChanged<int>? onSelectTab;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _tipIndex = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openSearch() {
    final query = _searchController.text.trim();
    Navigator.pushNamed(context, AppRoutes.search, arguments: query);
  }

  void _cycleTip() {
    setState(() {
      _tipIndex = (_tipIndex + 1) % BookmarkRepository.dailySafetyTips.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final storage = context.watch<LocalStorageService?>();
    final bookmarkProvider = context.watch<BookmarkProvider?>();
    final modules = const ModuleRepository().getModules();
    final completedCount = storage?.completedGuides.length ?? 0;
    final bookmarksCount =
        bookmarkProvider?.count ?? storage?.bookmarks.length ?? 0;
    final quizzesCount = storage?.quizzesCompleted ?? 0;
    final progressRatio =
        modules.isEmpty ? 0.0 : (completedCount / modules.length).clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = ResponsiveBreakpoints.gridColumns(width);
        final padding = ResponsiveBreakpoints.horizontalPadding(width);

        return ResponsiveContainer(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: padding, vertical: 16),
            children: [
              CashoraAnimatedReveal(child: _buildWelcomeSection(context)),
              const SizedBox(height: 16),
              _buildSearchBar(context),
              const SizedBox(height: 20),
              CashoraSectionHeader(
                title: 'Quick Actions',
                subtitle: 'Instant access to urgent and essential tools',
              ),
              const SizedBox(height: 10),
              _buildQuickActions(context),
              const SizedBox(height: 20),
              _buildSafetyTipCard(theme),
              const SizedBox(height: 20),
              _buildProgressSummary(
                context,
                theme,
                completedCount: completedCount,
                totalModules: modules.length,
                bookmarksCount: bookmarksCount,
                quizzesCount: quizzesCount,
                progressRatio: progressRatio,
              ),
              const SizedBox(height: 20),
              CashoraSectionHeader(
                title: 'Learning Categories',
                subtitle: 'Explore all ATM safety, fraud, and rights modules',
                actionLabel: 'Guides Tab',
                onAction: () => widget.onSelectTab != null
                    ? widget.onSelectTab!(1)
                    : Navigator.pushNamed(context, AppRoutes.safety),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: modules.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.15,
                ),
                itemBuilder: (context, index) {
                  final module = modules[index];
                  return CashoraModuleCard(
                    title: module.title,
                    subtitle: module.subtitle,
                    icon: module.icon,
                    onTap: () => Navigator.pushNamed(context, module.route),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWelcomeSection(BuildContext context) {
    return CashoraHeroHeader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CashoraBadge(
            label: 'Offline Ready',
            icon: AppIcons.brand,
            backgroundColor: Colors.white24,
            foregroundColor: AppColors.pureWhite,
          ),
          const SizedBox(height: 12),
          const Text(
            AppStrings.appTitle,
            style: TextStyle(
              color: AppColors.pureWhite,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            AppStrings.appTagline,
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              CashoraButton(
                label: 'Emergency Guide',
                icon: AppIcons.emergency,
                variant: CashoraButtonVariant.danger,
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.emergency),
              ),
              CashoraButton(
                label: 'Start Safety Check',
                icon: AppIcons.safety,
                variant: CashoraButtonVariant.secondary,
                onPressed: () => Navigator.pushNamed(context, AppRoutes.safety),
              ),
              CashoraButton(
                label: 'Interactive Lab',
                icon: Icons.extension_outlined,
                variant: CashoraButtonVariant.primary,
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.interactiveLearning,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => _openSearch(),
      decoration: InputDecoration(
        hintText: 'Search ATM safety, fraud signs, error codes...',
        prefixIcon: const Icon(AppIcons.search),
        suffixIcon: IconButton(
          tooltip: 'Run search',
          icon: const Icon(AppIcons.chevronRight),
          onPressed: _openSearch,
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      (
        label: 'Emergency',
        icon: AppIcons.emergency,
        route: AppRoutes.emergency,
        color: AppColors.danger,
      ),
      (
        label: 'Take Quiz',
        icon: AppIcons.quiz,
        route: AppRoutes.quiz,
        color: AppColors.tealSecondary,
      ),
      (
        label: 'Bookmarks',
        icon: AppIcons.bookmarks,
        route: AppRoutes.bookmarks,
        color: AppColors.navyPrimary,
      ),
      (
        label: 'Library',
        icon: AppIcons.library,
        route: AppRoutes.library,
        color: AppColors.tealAccent,
      ),
    ];

    return Row(
      children: actions
          .map(
            (action) => Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: CashoraCard(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 6,
                  ),
                  onTap: () => Navigator.pushNamed(context, action.route),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: action.color.withValues(alpha: 0.14),
                        child: Icon(action.icon, size: 18, color: action.color),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        action.label,
                        style: Theme.of(context).textTheme.labelMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildSafetyTipCard(ThemeData theme) {
    final tip = BookmarkRepository.dailySafetyTips[_tipIndex];
    final bookmarkProvider = context.watch<BookmarkProvider?>();
    final storage = context.watch<LocalStorageService?>();
    final isBookmarked = bookmarkProvider?.isBookmarked(tip.id) ??
        (storage?.bookmarks.contains(tip.id) ?? false);

    return CashoraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(AppIcons.tips, color: AppColors.tealSecondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Safety Tip of the Day',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip:
                    isBookmarked ? 'Remove tip bookmark' : 'Bookmark safety tip',
                icon: Icon(
                  isBookmarked ? AppIcons.bookmarksFilled : AppIcons.bookmarks,
                  color: isBookmarked ? AppColors.tealSecondary : null,
                ),
                onPressed: () async {
                  if (bookmarkProvider != null) {
                    await bookmarkProvider.toggle(tip.id);
                  } else if (storage != null) {
                    final next = Set<String>.from(storage.bookmarks);
                    if (next.contains(tip.id)) {
                      next.remove(tip.id);
                    } else {
                      next.add(tip.id);
                    }
                    await storage.setBookmarks(next.toList());
                    if (mounted) setState(() {});
                  }
                },
              ),
              TextButton(
                onPressed: _cycleTip,
                child: const Text('Next Tip'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            tip.text,
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: CashoraButton(
              label: 'Explore Daily Tips',
              icon: AppIcons.tips,
              variant: CashoraButtonVariant.outline,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.tips),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSummary(
    BuildContext context,
    ThemeData theme, {
    required int completedCount,
    required int totalModules,
    required int bookmarksCount,
    required int quizzesCount,
    required double progressRatio,
  }) {
    final percent = (progressRatio * 100).round();
    return CashoraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(AppIcons.progress, color: AppColors.navyPrimary),
              const SizedBox(width: 8),
              Text('Progress Summary', style: theme.textTheme.titleMedium),
              const Spacer(),
              CashoraBadge(label: '$percent% Complete'),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progressRatio,
              minHeight: 8,
              backgroundColor: theme.colorScheme.secondaryContainer,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.tealSecondary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$completedCount / $totalModules Guides',
                style: theme.textTheme.bodyMedium,
              ),
              Text(
                '$bookmarksCount Saved  •  $quizzesCount Quizzes',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 12),
          CashoraButton(
            label: 'View Progress Details',
            icon: AppIcons.progress,
            variant: CashoraButtonVariant.secondary,
            isFullWidth: true,
            onPressed: () => Navigator.pushNamed(context, AppRoutes.progress),
          ),
        ],
      ),
    );
  }
}
