import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cashora/core/storage/local_storage_service.dart';
import 'package:cashora/features/gamification/gamification_engine.dart';
import 'package:cashora/features/gamification/rewards_dashboard_screen.dart';

void main() {
  test('LocalStorageService awards lesson and quiz points without duplicates',
      () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();

    final firstLesson = await storage.awardLessonPoints('safety_meaning');
    final duplicateLesson = await storage.awardLessonPoints('safety_meaning');

    expect(firstLesson, isTrue);
    expect(duplicateLesson, isFalse);
    expect(storage.totalPoints, 25);

    final firstQuiz = await storage.awardQuizPoints('attempt_1', 40);
    final duplicateQuiz = await storage.awardQuizPoints('attempt_1', 40);

    expect(firstQuiz, isTrue);
    expect(duplicateQuiz, isFalse);
    expect(storage.totalPoints, 65);
    expect(storage.streakDays, 1);
  });

  test('GamificationEngine computes levels, challenges, and unlocks rewards safely',
      () async {
    SharedPreferences.setMockInitialValues({
      'cashora_total_points': 120,
      'cashora_completed_guides': ['safety_meaning', 'fraud_card_trapping', 'rights_failed_atm'],
      'cashora_quizzes_completed': 1,
    });
    final storage = await LocalStorageService.init();
    const engine = GamificationEngine();
    final summary = engine.buildSummary(storage);

    expect(summary.levelInfo.level, 2);
    expect(summary.levelInfo.title, 'Vigilant User');
    expect(summary.challenges.any((c) => c.canClaim), isTrue);

    final firstUnlock = await storage.unlockReward('reward_pin_shield', 50);
    final duplicateUnlock = await storage.unlockReward('reward_pin_shield', 50);
    expect(firstUnlock, isTrue);
    expect(duplicateUnlock, isFalse);
  });

  testWidgets('RewardsDashboardScreen updates goals, claims challenge, and unlocks reward',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'cashora_total_points': 60,
      'cashora_completed_guides': ['safety_meaning', 'fraud_card_trapping', 'rights_failed_atm'],
      'cashora_quizzes_completed': 1,
    });
    final storage = await LocalStorageService.init();

    await tester.pumpWidget(
      Provider<LocalStorageService>.value(
        value: storage,
        child: const MaterialApp(home: RewardsDashboardScreen()),
      ),
    );

    expect(find.text('Level 1: Safety Novice'), findsOneWidget);
    expect(find.text('60 pts'), findsOneWidget);

    await tester.tap(find.byTooltip('Increase daily goal'));
    await tester.pumpAndSettle();
    expect(storage.dailyGoalLessons, 4);

    await tester.scrollUntilVisible(
      find.text('Claim +25'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Claim +25'));
    await tester.tap(find.text('Claim +25'));
    await tester.pumpAndSettle();
    expect(storage.totalPoints, 85);

    await tester.scrollUntilVisible(
      find.text('50 pts'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('50 pts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('50 pts'));
    await tester.pumpAndSettle();
    expect(storage.unlockedRewards, contains('reward_pin_shield'));
  });
}
