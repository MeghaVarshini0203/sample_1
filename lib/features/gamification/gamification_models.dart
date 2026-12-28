import 'package:material_ui/material_ui.dart';
import '../progress/progress_model.dart';

/// User level tier computed from earned safety points.
class UserLevelInfo {
  const UserLevelInfo({
    required this.level,
    required this.title,
    required this.currentPoints,
    required this.nextLevelPoints,
    required this.progressToNext,
  });

  final int level;
  final String title;
  final int currentPoints;
  final int nextLevelPoints;
  final double progressToNext;
}

/// Frequency of a gamification challenge.
enum ChallengeFrequency {
  daily('Daily Challenge'),
  weekly('Weekly Challenge');

  const ChallengeFrequency(this.label);

  final String label;
}

/// Daily or weekly ATM safety challenge with reward points and claim status.
class SafetyChallenge {
  const SafetyChallenge({
    required this.id,
    required this.title,
    required this.description,
    required this.frequency,
    required this.currentCount,
    required this.targetCount,
    required this.rewardPoints,
    required this.claimed,
    required this.icon,
  });

  final String id;
  final String title;
  final String description;
  final ChallengeFrequency frequency;
  final int currentCount;
  final int targetCount;
  final int rewardPoints;
  final bool claimed;
  final IconData icon;

  bool get isCompleted => currentCount >= targetCount;
  bool get canClaim => isCompleted && !claimed;
  double get ratio =>
      targetCount == 0 ? 0.0 : (currentCount / targetCount).clamp(0.0, 1.0);
}

/// Unlockable reward or title earned with Cashora safety points.
class GamificationReward {
  const GamificationReward({
    required this.id,
    required this.title,
    required this.description,
    required this.requiredPoints,
    required this.unlocked,
    required this.icon,
  });

  final String id;
  final String title;
  final String description;
  final int requiredPoints;
  final bool unlocked;
  final IconData icon;
}

/// Complete snapshot for the Rewards & Achievement Dashboard.
class GamificationSummary {
  const GamificationSummary({
    required this.levelInfo,
    required this.streakDays,
    required this.dailyGoalLessons,
    required this.weeklyGoalQuizzes,
    required this.progress,
    required this.challenges,
    required this.rewards,
  });

  final UserLevelInfo levelInfo;
  final int streakDays;
  final int dailyGoalLessons;
  final int weeklyGoalQuizzes;
  final ProgressSummaryData progress;
  final List<SafetyChallenge> challenges;
  final List<GamificationReward> rewards;
}
