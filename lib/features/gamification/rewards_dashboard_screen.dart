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
import 'gamification_engine.dart';
import 'gamification_models.dart';

/// Rewards, Challenges, Levels, Streaks, and Achievement Dashboard.
class RewardsDashboardScreen extends StatefulWidget {
  const RewardsDashboardScreen({super.key});

  @override
  State<RewardsDashboardScreen> createState() => _RewardsDashboardScreenState();
}

class _RewardsDashboardScreenState extends State<RewardsDashboardScreen> {
  final GamificationEngine _engine = const GamificationEngine();

  Future<void> _claimChallenge(SafetyChallenge challenge) async {
    final storage = context.read<LocalStorageService?>();
    if (storage == null || !challenge.canClaim) return;
    if (storage.completedChallenges.contains(challenge.id)) return;
    await storage.completeChallenge(challenge.id);
    await storage.addPoints(challenge.rewardPoints);
    await storage.recordDailyActivity();
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Challenge claimed! +${challenge.rewardPoints} safety points.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _claimReward(GamificationReward reward) async {
    final storage = context.read<LocalStorageService?>();
    if (storage == null) return;
    final unlocked =
        await storage.unlockReward(reward.id, reward.requiredPoints);
    if (!mounted) return;
    if (unlocked) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Reward unlocked: ${reward.title}!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _updateDailyGoal(int delta) async {
    final storage = context.read<LocalStorageService?>();
    if (storage == null) return;
    final next = (storage.dailyGoalLessons + delta).clamp(1, 10);
    await storage.setDailyGoalLessons(next);
    if (mounted) setState(() {});
  }

  Future<void> _updateWeeklyGoal(int delta) async {
    final storage = context.read<LocalStorageService?>();
    if (storage == null) return;
    final next = (storage.weeklyGoalQuizzes + delta).clamp(1, 10);
    await storage.setWeeklyGoalQuizzes(next);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final storage = context.watch<LocalStorageService?>();
    final summary = _engine.buildSummary(storage);
    final level = summary.levelInfo;
    final progress = summary.progress;

    return Scaffold(
      appBar: AppBar(title: const Text('Rewards & Achievements')),
      body: ResponsiveContainer(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            CashoraHeroHeader(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.workspace_premium_rounded,
                        color: AppColors.tealAccent,
                        size: 28,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Level ${level.level}: ${level.title}',
                          style: const TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      CashoraBadge(
                        label: '${level.currentPoints} pts',
                        backgroundColor: Colors.white24,
                        foregroundColor: AppColors.pureWhite,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${summary.streakDays}-Day Learning Streak  •  Next level at ${level.nextLevelPoints} pts',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: level.progressToNext,
                      minHeight: 10,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.tealAccent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildGoalControls(theme, summary),
            const SizedBox(height: 18),
            const CashoraSectionHeader(
              title: 'Daily & Weekly Challenges',
              subtitle: 'Complete goals and claim bonus safety points',
            ),
            const SizedBox(height: 10),
            ...summary.challenges.map(
              (challenge) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ChallengeCard(
                  challenge: challenge,
                  theme: theme,
                  onClaim: () => _claimChallenge(challenge),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const CashoraSectionHeader(
              title: 'Unlockable Rewards',
              subtitle: 'Unlock emblems and titles with your earned points',
            ),
            const SizedBox(height: 10),
            ...summary.rewards.map(
              (reward) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: CashoraCard(
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: reward.unlocked
                            ? AppColors.success.withValues(alpha: 0.16)
                            : theme.colorScheme.secondaryContainer,
                        child: Icon(
                          reward.icon,
                          color: reward.unlocked
                              ? AppColors.success
                              : theme.colorScheme.secondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(reward.title, style: theme.textTheme.titleSmall),
                            const SizedBox(height: 2),
                            Text(
                              reward.description,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (reward.unlocked)
                        CashoraBadge(
                          label: 'Unlocked',
                          backgroundColor:
                              AppColors.success.withValues(alpha: 0.14),
                          foregroundColor: AppColors.success,
                        )
                      else
                        ElevatedButton(
                          onPressed:
                              level.currentPoints >= reward.requiredPoints
                                  ? () => _claimReward(reward)
                                  : null,
                          child: Text('${reward.requiredPoints} pts'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            CashoraSectionHeader(
              title: 'Achievement Badges',
              subtitle:
                  '${progress.achievements.where((a) => a.unlocked).length} of ${progress.achievements.length} earned',
              actionLabel: 'Progress',
              onAction: () => Navigator.pushNamed(context, AppRoutes.progress),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: progress.achievements
                  .map(
                    (badge) => CashoraBadge(
                      label: badge.title,
                      icon: badge.icon,
                      backgroundColor: badge.unlocked
                          ? AppColors.success.withValues(alpha: 0.14)
                          : null,
                      foregroundColor:
                          badge.unlocked ? AppColors.success : null,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 18),
            CashoraButton(
              label: 'Earn Points in Safety Quiz',
              icon: AppIcons.quiz,
              variant: CashoraButtonVariant.secondary,
              isFullWidth: true,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.quiz),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalControls(ThemeData theme, GamificationSummary summary) {
    return CashoraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Personal Learning Goals', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          Row(
            children: [
              const Expanded(child: Text('Daily Lesson Goal')),
              IconButton(
                tooltip: 'Decrease daily goal',
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: () => _updateDailyGoal(-1),
              ),
              Text(
                '${summary.dailyGoalLessons}',
                style: theme.textTheme.titleMedium,
              ),
              IconButton(
                tooltip: 'Increase daily goal',
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () => _updateDailyGoal(1),
              ),
            ],
          ),
          const Divider(),
          Row(
            children: [
              const Expanded(child: Text('Weekly Quiz Goal')),
              IconButton(
                tooltip: 'Decrease weekly goal',
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: () => _updateWeeklyGoal(-1),
              ),
              Text(
                '${summary.weeklyGoalQuizzes}',
                style: theme.textTheme.titleMedium,
              ),
              IconButton(
                tooltip: 'Increase weekly goal',
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () => _updateWeeklyGoal(1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({
    required this.challenge,
    required this.theme,
    required this.onClaim,
  });

  final SafetyChallenge challenge;
  final ThemeData theme;
  final VoidCallback onClaim;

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
                child: Icon(
                  challenge.icon,
                  color: theme.colorScheme.secondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CashoraBadge(label: challenge.frequency.label),
                    const SizedBox(height: 4),
                    Text(challenge.title, style: theme.textTheme.titleSmall),
                  ],
                ),
              ),
              if (challenge.claimed)
                CashoraBadge(
                  label: 'Claimed',
                  backgroundColor: AppColors.success.withValues(alpha: 0.14),
                  foregroundColor: AppColors.success,
                )
              else if (challenge.canClaim)
                ElevatedButton(
                  onPressed: onClaim,
                  child: Text('Claim +${challenge.rewardPoints}'),
                )
              else
                CashoraBadge(label: '+${challenge.rewardPoints} pts'),
            ],
          ),
          const SizedBox(height: 8),
          Text(challenge.description, style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: challenge.ratio,
              minHeight: 7,
              backgroundColor: theme.colorScheme.secondaryContainer,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.tealSecondary,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${challenge.currentCount.clamp(0, challenge.targetCount)} / ${challenge.targetCount}',
            style: theme.textTheme.labelMedium,
          ),
        ],
      ),
    );
  }
}
