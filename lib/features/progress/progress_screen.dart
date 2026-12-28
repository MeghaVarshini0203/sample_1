import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_icons.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/storage/local_storage_service.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/cashora_badge.dart';
import '../../shared/widgets/cashora_button.dart';
import '../../shared/widgets/cashora_card.dart';
import '../../shared/widgets/cashora_hero_header.dart';
import '../../shared/widgets/cashora_section_header.dart';
import '../../shared/widgets/responsive_layout.dart';
import '../bookmarks/bookmark_provider.dart';
import 'progress_calculator.dart';
import 'progress_model.dart';

/// Learning Progress Dashboard displaying completed lessons, quiz scores,
/// achievements, statistics, and overall progress percentage.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final storage = context.watch<LocalStorageService?>();
    context.watch<BookmarkProvider?>();
    final data = const ProgressCalculator().compute(storage);
    final unlockedCount = data.achievements.where((a) => a.unlocked).length;

    final body = ResponsiveContainer(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildOverviewBanner(theme, data, storage),
          const SizedBox(height: 16),
          _buildStatsGrid(theme, data),
          const SizedBox(height: 16),
          _buildEngagementCard(context, theme, storage, data),
          const SizedBox(height: 20),
          const CashoraSectionHeader(
            title: 'Module Breakdown',
            subtitle: 'Tap any module to continue learning',
          ),
          const SizedBox(height: 10),
          ...data.modules.map(
            (module) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CashoraCard(
                onTap: () => Navigator.pushNamed(context, module.route),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            module.title,
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        Text(
                          '${module.completed} / ${module.total} (${module.percentage}%)',
                          style: theme.textTheme.labelMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: module.ratio,
                        minHeight: 8,
                        backgroundColor: theme.colorScheme.secondaryContainer,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.tealSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          CashoraSectionHeader(
            title: 'Achievements',
            subtitle: '$unlockedCount of ${data.achievements.length} unlocked',
          ),
          const SizedBox(height: 10),
          ...data.achievements.map(
            (badge) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CashoraCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: badge.unlocked
                          ? AppColors.success.withValues(alpha: 0.16)
                          : theme.colorScheme.surfaceContainerHighest,
                      child: Icon(
                        badge.icon,
                        color: badge.unlocked
                            ? AppColors.success
                            : theme.colorScheme.outline,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(badge.title, style: theme.textTheme.titleSmall),
                          const SizedBox(height: 2),
                          Text(
                            badge.description,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    CashoraBadge(
                      label: badge.unlocked ? 'Unlocked' : 'Locked',
                      backgroundColor: badge.unlocked
                          ? AppColors.success.withValues(alpha: 0.14)
                          : null,
                      foregroundColor:
                          badge.unlocked ? AppColors.success : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          CashoraButton(
            label: 'Take a Quiz to Boost Score',
            icon: AppIcons.quiz,
            variant: CashoraButtonVariant.secondary,
            isFullWidth: true,
            onPressed: () => Navigator.pushNamed(context, AppRoutes.quiz),
          ),
        ],
      ),
    );

    if (!showAppBar) return body;

    return Scaffold(
      appBar: AppBar(title: const Text('Learning Progress')),
      body: body,
    );
  }

  Widget _buildOverviewBanner(
    ThemeData theme,
    ProgressSummaryData data,
    LocalStorageService? storage,
  ) {
    final ratio = data.totalLessons == 0
        ? 0.0
        : (data.completedLessons / data.totalLessons).clamp(0.0, 1.0);
    final points = storage?.totalPoints ?? 0;
    final streak = storage?.streakDays ?? 0;
    final level = (points ~/ 100) + 1;

    return CashoraHeroHeader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(AppIcons.progress, color: AppColors.pureWhite),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Learning Progress',
                  style: TextStyle(
                    color: AppColors.pureWhite,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              CashoraBadge(
                label: '${data.overallPercentage}% Complete',
                backgroundColor: Colors.white24,
                foregroundColor: AppColors.pureWhite,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${data.completedLessons} of ${data.totalLessons} lessons  •  Level $level ($points pts)  •  $streak-Day Streak',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 10,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.tealAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEngagementCard(
    BuildContext context,
    ThemeData theme,
    LocalStorageService? storage,
    ProgressSummaryData data,
  ) {
    final goal = storage?.dailyGoalLessons ?? 3;
    final completedChallenges = storage?.completedChallenges.length ?? 0;
    final motivation = data.overallPercentage >= 80
        ? 'Outstanding! You are nearly an ATM Safety Champion.'
        : data.quizzesCompleted > 0
            ? 'Great momentum! Keep your streak alive with a daily challenge.'
            : 'Start with a 5-question Daily Quiz or Interactive Lab scenario!';

    return CashoraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bolt_rounded, color: AppColors.tealSecondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Challenges & Daily Goal',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              CashoraBadge(label: 'Goal: $goal/day'),
            ],
          ),
          const SizedBox(height: 8),
          Text(motivation, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 8),
          Text(
            'Interactive Challenges Completed: $completedChallenges / 6',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              CashoraButton(
                label: 'Open Interactive Lab',
                icon: Icons.extension_outlined,
                variant: CashoraButtonVariant.outline,
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.interactiveLearning,
                ),
              ),
              CashoraButton(
                label: 'Rewards & Challenges',
                icon: Icons.workspace_premium_outlined,
                variant: CashoraButtonVariant.secondary,
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.rewards,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(ThemeData theme, ProgressSummaryData data) {
    final stats = [
      (
        label: 'Lessons Done',
        value: '${data.completedLessons}/${data.totalLessons}',
        icon: AppIcons.safety,
      ),
      (
        label: 'Best Quiz',
        value: '${data.bestQuizScore}%',
        icon: AppIcons.quiz,
      ),
      (
        label: 'Quizzes Taken',
        value: '${data.quizzesCompleted}',
        icon: Icons.fact_check_outlined,
      ),
      (
        label: 'Bookmarks',
        value: '${data.bookmarksCount}',
        icon: AppIcons.bookmarks,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: stats.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 2.1,
      ),
      itemBuilder: (context, index) {
        final stat = stats[index];
        return CashoraCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: theme.colorScheme.secondaryContainer,
                child: Icon(
                  stat.icon,
                  size: 18,
                  color: theme.colorScheme.secondary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(stat.value, style: theme.textTheme.titleMedium),
                    Text(
                      stat.label,
                      style: theme.textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
