import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cashora/core/storage/local_storage_service.dart';
import 'package:cashora/features/interactive_learning/interactive_learning_screen.dart';
import 'package:cashora/features/quiz/quiz_models.dart';
import 'package:cashora/features/quiz/quiz_repository.dart';
import 'package:cashora/features/quiz/quiz_screen.dart';

void main() {
  test('QuizRepository provides 100+ questions across topics, types, and modes', () {
    const repo = QuizRepository();
    final all = repo.getAllQuestions();
    expect(all.length, greaterThanOrEqualTo(100));

    for (final topic in QuizTopic.values) {
      expect(repo.getQuestionsByTopic(topic).isNotEmpty, isTrue);
    }
    expect(
      all.any((q) => q.type == QuizQuestionType.trueFalse),
      isTrue,
    );
    expect(
      all.any((q) => q.type == QuizQuestionType.scenario),
      isTrue,
    );
    expect(repo.getDailyQuiz().length, 5);
    expect(repo.getRandomQuiz(count: 10).length, 10);
    expect(repo.getFinalAssessment().length, 15);
    expect(repo.searchQuestions('skimmer').isNotEmpty, isTrue);

    final weakest = repo.getWeakestTopic({
      QuizTopic.cardSafety.name: (correct: 4, total: 4),
      QuizTopic.pinProtection.name: (correct: 1, total: 4),
    });
    expect(weakest, QuizTopic.pinProtection);
  });

  testWidgets('InteractiveLearningScreen handles scenarios, matching, safe/unsafe, and sequence',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();

    await tester.pumpWidget(
      Provider<LocalStorageService>.value(
        value: storage,
        child: const MaterialApp(home: InteractiveLearningScreen()),
      ),
    );

    expect(find.text('ATM Decision-Making Scenarios'), findsOneWidget);
    await tester.tap(
      find.text('Decline help, press Cancel, and immediately hotlist the card via your official bank app'),
    );
    await tester.pumpAndSettle();
    expect(storage.totalPoints, 15);

    await tester.tap(find.text('Safe vs Unsafe'));
    await tester.pumpAndSettle();
    expect(find.text('Identify Safe vs. Unsafe Practices'), findsOneWidget);

    await tester.tap(find.text('Step Order'));
    await tester.pumpAndSettle();
    expect(find.text('Order the ATM Safety Sequence'), findsOneWidget);
  });

  testWidgets('QuizScreen supports question bank search and special quiz modes',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();

    await tester.pumpWidget(
      Provider<LocalStorageService>.value(
        value: storage,
        child: const MaterialApp(home: QuizScreen()),
      ),
    );

    await tester.scrollUntilVisible(
      find.text('Daily Quiz (5 Qs)'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Special Quiz Modes'), findsOneWidget);
    expect(find.text('Daily Quiz (5 Qs)'), findsOneWidget);
    expect(find.text('Final Assessment (15 Qs)'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byType(TextField),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byType(TextField), 'skimmer');
    await tester.pumpAndSettle();
    expect(find.textContaining('skimmer'), findsWidgets);
  });

  test('LocalStorageService persists points, streaks, saved questions, and topic accuracy',
      () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();

    await storage.addPoints(40);
    await storage.recordDailyActivity();
    await storage.setSavedQuestionIds(['q_beg_1', 'qb_pin_1']);
    await storage.recordTopicResult(QuizTopic.pinProtection.name, true);
    await storage.recordTopicResult(QuizTopic.pinProtection.name, false);

    expect(storage.totalPoints, 40);
    expect(storage.streakDays, 1);
    expect(storage.savedQuestionIds, ['q_beg_1', 'qb_pin_1']);
    expect(storage.topicAccuracy[QuizTopic.pinProtection.name]?.correct, 1);
    expect(storage.topicAccuracy[QuizTopic.pinProtection.name]?.total, 2);
  });
}
