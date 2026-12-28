import 'package:material_ui/material_ui.dart';

/// Represents an unlockable learning achievement badge in Cashora.
class AchievementBadge {
  const AchievementBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.unlocked,
    required this.icon,
  });

  final String id;
  final String title;
  final String description;
  final bool unlocked;
  final IconData icon;
}

/// Breakdown of completed lessons within a single Cashora module.
class ModuleProgressItem {
  const ModuleProgressItem({
    required this.title,
    required this.completed,
    required this.total,
    required this.route,
  });

  final String title;
  final int completed;
  final int total;
  final String route;

  double get ratio => total == 0 ? 0.0 : (completed / total).clamp(0.0, 1.0);
  int get percentage => (ratio * 100).round();
}

/// Aggregated learning statistics, percentage, and achievements.
class ProgressSummaryData {
  const ProgressSummaryData({
    required this.completedLessons,
    required this.totalLessons,
    required this.overallPercentage,
    required this.quizzesCompleted,
    required this.bestQuizScore,
    required this.bookmarksCount,
    required this.modules,
    required this.achievements,
  });

  final int completedLessons;
  final int totalLessons;
  final int overallPercentage;
  final int quizzesCompleted;
  final int bestQuizScore;
  final int bookmarksCount;
  final List<ModuleProgressItem> modules;
  final List<AchievementBadge> achievements;
}
