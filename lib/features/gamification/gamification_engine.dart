import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_icons.dart';
import '../../core/storage/local_storage_service.dart';
import '../progress/progress_calculator.dart';
import 'gamification_models.dart';

/// Computes user levels, daily/weekly challenges, rewards, and badges
/// from [LocalStorageService].
class GamificationEngine {
  const GamificationEngine();

  static const List<({int threshold, String title})> _levelTiers = [
    (threshold: 0, title: 'Safety Novice'),
    (threshold: 100, title: 'Vigilant User'),
    (threshold: 250, title: 'Fraud Spotter'),
    (threshold: 500, title: 'Rights Defender'),
    (threshold: 800, title: 'ATM Guardian'),
  ];

  UserLevelInfo computeLevel(int points) {
    int level = 1;
    String title = _levelTiers.first.title;
    int currentFloor = 0;
    int nextCeiling = _levelTiers[1].threshold;

    for (var i = 0; i < _levelTiers.length; i++) {
      if (points >= _levelTiers[i].threshold) {
        level = i + 1;
        title = _levelTiers[i].title;
        currentFloor = _levelTiers[i].threshold;
        nextCeiling = i + 1 < _levelTiers.length
            ? _levelTiers[i + 1].threshold
            : _levelTiers[i].threshold + 300;
      }
    }

    final span = (nextCeiling - currentFloor).clamp(1, 10000);
    final ratio = ((points - currentFloor) / span).clamp(0.0, 1.0);

    return UserLevelInfo(
      level: level,
      title: title,
      currentPoints: points,
      nextLevelPoints: nextCeiling,
      progressToNext: ratio,
    );
  }

  GamificationSummary buildSummary(LocalStorageService? storage) {
    final progress = const ProgressCalculator().compute(storage);
    final points = storage?.totalPoints ?? 0;
    final streak = storage?.streakDays ?? 0;
    final dailyGoal = storage?.dailyGoalLessons ?? 3;
    final weeklyGoal = storage?.weeklyGoalQuizzes ?? 3;
    final claimedChallenges =
        Set<String>.from(storage?.completedChallenges ?? const []);
    final unlockedRewards =
        Set<String>.from(storage?.unlockedRewards ?? const []);

    final now = DateTime.now();
    final dayKey =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final weekNumber = ((now.difference(DateTime(now.year, 1, 1)).inDays) ~/ 7) + 1;
    final weekKey = '${now.year}W$weekNumber';

    final challenges = [
      SafetyChallenge(
        id: 'daily_lessons_$dayKey',
        title: 'Daily Lesson Goal',
        description: 'Complete $dailyGoal ATM safety lessons.',
        frequency: ChallengeFrequency.daily,
        currentCount: progress.completedLessons,
        targetCount: dailyGoal,
        rewardPoints: 30,
        claimed: claimedChallenges.contains('daily_lessons_$dayKey'),
        icon: AppIcons.safety,
      ),
      SafetyChallenge(
        id: 'daily_quiz_$dayKey',
        title: 'Daily Quiz Check',
        description: 'Complete at least 1 ATM safety quiz.',
        frequency: ChallengeFrequency.daily,
        currentCount: progress.quizzesCompleted,
        targetCount: 1,
        rewardPoints: 25,
        claimed: claimedChallenges.contains('daily_quiz_$dayKey'),
        icon: AppIcons.quiz,
      ),
      SafetyChallenge(
        id: 'weekly_quizzes_$weekKey',
        title: 'Weekly Quiz Streak',
        description: 'Complete $weeklyGoal quizzes to master ATM safety.',
        frequency: ChallengeFrequency.weekly,
        currentCount: progress.quizzesCompleted,
        targetCount: weeklyGoal,
        rewardPoints: 75,
        claimed: claimedChallenges.contains('weekly_quizzes_$weekKey'),
        icon: Icons.emoji_events_outlined,
      ),
      SafetyChallenge(
        id: 'weekly_bookmarks_$weekKey',
        title: 'Weekly Safety Library',
        description: 'Bookmark 3 important lessons, tips, or RBI rights.',
        frequency: ChallengeFrequency.weekly,
        currentCount: progress.bookmarksCount,
        targetCount: 3,
        rewardPoints: 40,
        claimed: claimedChallenges.contains('weekly_bookmarks_$weekKey'),
        icon: AppIcons.bookmarks,
      ),
    ];

    final rewards = [
      GamificationReward(
        id: 'reward_pin_shield',
        title: 'PIN Shield Emblem',
        description: 'Awarded for reaching 50 safety points.',
        requiredPoints: 50,
        unlocked: unlockedRewards.contains('reward_pin_shield'),
        icon: Icons.shield_outlined,
      ),
      GamificationReward(
        id: 'reward_fraud_radar',
        title: 'Fraud Radar Title',
        description: 'Awarded for reaching 150 safety points.',
        requiredPoints: 150,
        unlocked: unlockedRewards.contains('reward_fraud_radar'),
        icon: Icons.radar_rounded,
      ),
      GamificationReward(
        id: 'reward_rbi_champion',
        title: 'RBI Rights Champion',
        description: 'Awarded for reaching 300 safety points.',
        requiredPoints: 300,
        unlocked: unlockedRewards.contains('reward_rbi_champion'),
        icon: Icons.gavel_outlined,
      ),
      GamificationReward(
        id: 'reward_atm_guardian',
        title: 'ATM Guardian Gold',
        description: 'Awarded for reaching 500 safety points.',
        requiredPoints: 500,
        unlocked: unlockedRewards.contains('reward_atm_guardian'),
        icon: Icons.workspace_premium_outlined,
      ),
    ];

    return GamificationSummary(
      levelInfo: computeLevel(points),
      streakDays: streak,
      dailyGoalLessons: dailyGoal,
      weeklyGoalQuizzes: weeklyGoal,
      progress: progress,
      challenges: challenges,
      rewards: rewards,
    );
  }
}
