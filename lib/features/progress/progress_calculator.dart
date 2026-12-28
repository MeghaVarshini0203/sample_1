import 'package:material_ui/material_ui.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/storage/local_storage_service.dart';
import '../atm_solutions/atm_solutions_repository.dart';
import '../customer_rights/customer_rights_repository.dart';
import '../fraud_awareness/fraud_repository.dart';
import '../learning_guide/learning_guide_repository.dart';
import '../safety_basics/safety_guide_repository.dart';
import 'progress_model.dart';

/// Computes Cashora learning progress, module breakdowns, and achievements.
class ProgressCalculator {
  const ProgressCalculator();

  ProgressSummaryData compute(LocalStorageService? storage) {
    final completedIds = Set<String>.from(storage?.completedGuides ?? const []);
    final quizzesCompleted = storage?.quizzesCompleted ?? 0;
    final bestQuizScore = storage?.bestQuizScore ?? 0;
    final bookmarksCount = storage?.bookmarks.length ?? 0;

    final safetyTopics = const SafetyGuideRepository().getTopics();
    final fraudTopics = const FraudRepository().getTopics();
    final rightsTopics = const CustomerRightsRepository().getTopics();
    final solutionTopics = const AtmSolutionsRepository().getProblems();
    final guideStages = const LearningGuideRepository().getStages();

    final modules = [
      ModuleProgressItem(
        title: 'ATM Safety Basics',
        completed: safetyTopics.where((t) => completedIds.contains(t.id)).length,
        total: safetyTopics.length,
        route: AppRoutes.safety,
      ),
      ModuleProgressItem(
        title: '3-Step Learning Guide',
        completed: guideStages.where((s) => completedIds.contains(s.id)).length,
        total: guideStages.length,
        route: AppRoutes.learningGuide,
      ),
      ModuleProgressItem(
        title: 'Fraud Awareness',
        completed: fraudTopics.where((t) => completedIds.contains(t.id)).length,
        total: fraudTopics.length,
        route: AppRoutes.fraud,
      ),
      ModuleProgressItem(
        title: 'Customer Rights',
        completed: rightsTopics.where((t) => completedIds.contains(t.id)).length,
        total: rightsTopics.length,
        route: AppRoutes.rights,
      ),
      ModuleProgressItem(
        title: 'ATM Problem Solutions',
        completed:
            solutionTopics.where((t) => completedIds.contains(t.id)).length,
        total: solutionTopics.length,
        route: AppRoutes.solutions,
      ),
    ];

    final completedLessons =
        modules.fold<int>(0, (sum, item) => sum + item.completed);
    final totalLessons = modules.fold<int>(0, (sum, item) => sum + item.total);
    final overallPercentage = totalLessons == 0
        ? 0
        : ((completedLessons / totalLessons) * 100).round();

    final achievements = [
      AchievementBadge(
        id: 'ach_first_step',
        title: 'First Step',
        description: 'Complete your first ATM safety lesson.',
        unlocked: completedLessons >= 1,
        icon: Icons.flag_outlined,
      ),
      AchievementBadge(
        id: 'ach_safety_scholar',
        title: 'Safety Scholar',
        description: 'Complete 10 or more lessons across modules.',
        unlocked: completedLessons >= 10,
        icon: Icons.school_outlined,
      ),
      AchievementBadge(
        id: 'ach_quiz_starter',
        title: 'Quiz Challenger',
        description: 'Complete at least 1 ATM safety quiz.',
        unlocked: quizzesCompleted >= 1,
        icon: Icons.quiz_outlined,
      ),
      AchievementBadge(
        id: 'ach_quiz_master',
        title: 'Quiz Master',
        description: 'Achieve 80% or higher on any quiz.',
        unlocked: bestQuizScore >= 80,
        icon: Icons.emoji_events_outlined,
      ),
      AchievementBadge(
        id: 'ach_collector',
        title: 'Quick Reference',
        description: 'Bookmark 3 or more lessons, tips, or rights.',
        unlocked: bookmarksCount >= 3,
        icon: Icons.bookmark_added_outlined,
      ),
      AchievementBadge(
        id: 'ach_all_complete',
        title: 'ATM Safety Champion',
        description: 'Complete all $totalLessons Cashora lessons.',
        unlocked: totalLessons > 0 && completedLessons >= totalLessons,
        icon: Icons.verified_rounded,
      ),
    ];

    return ProgressSummaryData(
      completedLessons: completedLessons,
      totalLessons: totalLessons,
      overallPercentage: overallPercentage,
      quizzesCompleted: quizzesCompleted,
      bestQuizScore: bestQuizScore,
      bookmarksCount: bookmarksCount,
      modules: modules,
      achievements: achievements,
    );
  }
}
