import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cashora/app.dart';
import 'package:cashora/core/storage/local_storage_service.dart';
import 'package:cashora/core/storage/storage_models.dart';
import 'package:cashora/core/theme/theme_provider.dart';
import 'package:cashora/features/atm_solutions/atm_solutions_screen.dart';
import 'package:cashora/features/bookmarks/bookmark_provider.dart';
import 'package:cashora/features/bookmarks/bookmarks_screen.dart';
import 'package:cashora/features/customer_rights/customer_rights_screen.dart';
import 'package:cashora/features/daily_tips/daily_tips_screen.dart';
import 'package:cashora/features/emergency/emergency_screen.dart';
import 'package:cashora/features/fraud_awareness/fraud_awareness_screen.dart';
import 'package:cashora/features/help_about/help_about_screen.dart';
import 'package:cashora/features/learning_guide/learning_guide_screen.dart';
import 'package:cashora/features/notifications/notifications_screen.dart';
import 'package:cashora/features/profile/profile_screen.dart';
import 'package:cashora/features/profile/settings_provider.dart';
import 'package:cashora/features/progress/progress_screen.dart';
import 'package:cashora/features/quiz/quiz_screen.dart';
import 'package:cashora/features/reference_library/reference_library_screen.dart';
import 'package:cashora/features/safety_basics/atm_safety_screen.dart';
import 'package:cashora/features/search/search_screen.dart';
import 'package:cashora/shared/widgets/cashora_animated_reveal.dart';
import 'package:cashora/shared/widgets/cashora_badge.dart';
import 'package:cashora/shared/widgets/cashora_button.dart';
import 'package:cashora/shared/widgets/responsive_layout.dart';

Future<void> _pumpCashoraApp(
  WidgetTester tester, {
  required LocalStorageService storage,
  required ThemeProvider themeProvider,
}) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<LocalStorageService>.value(value: storage),
        ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
      ],
      child: const CashoraApp(),
    ),
  );
}

void main() {
  testWidgets('First launch shows Onboarding then persists completion',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();
    final themeProvider = ThemeProvider(storage);

    await _pumpCashoraApp(tester, storage: storage, themeProvider: themeProvider);

    expect(find.text('Cashora'), findsOneWidget);
    expect(find.text('Your Safety, Our Priority.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('ATM Safety First'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Stop ATM Fraud'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Know Your Customer Rights'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(storage.isOnboardingDone, isTrue);
    expect(find.text('Cashora – ATM Safety Guide'), findsOneWidget);
  });

  testWidgets('Onboarding Skip navigates to Dashboard and persists state',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();
    final themeProvider = ThemeProvider(storage);

    await _pumpCashoraApp(tester, storage: storage, themeProvider: themeProvider);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(storage.isOnboardingDone, isTrue);
    expect(find.text('Cashora – ATM Safety Guide'), findsOneWidget);
  });

  testWidgets('Returning user skips Onboarding and toggles light/dark theme',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'cashora_onboarding_done': true,
      'cashora_completed_guides': ['safety', 'fraud'],
      'cashora_bookmarks': ['safety'],
      'cashora_quizzes_completed': 1,
    });
    final storage = await LocalStorageService.init();
    final themeProvider = ThemeProvider(storage);

    await _pumpCashoraApp(tester, storage: storage, themeProvider: themeProvider);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Cashora – ATM Safety Guide'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Safety Tip of the Day'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Safety Tip of the Day'), findsOneWidget);

    await tester.ensureVisible(find.text('Next Tip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next Tip'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Shield the ATM keypad with your free hand'),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.text('Progress Summary'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Progress Summary'), findsOneWidget);
    expect(find.text('2 / 8 Guides'), findsOneWidget);
    expect(find.text('1 Saved  •  1 Quizzes'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('ATM Safety'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Learning Categories'), findsOneWidget);
    expect(find.text('ATM Safety'), findsOneWidget);

    expect(themeProvider.isDarkMode, isFalse);
    await tester.tap(find.byTooltip('Toggle theme'));
    await tester.pumpAndSettle();
    expect(themeProvider.isDarkMode, isTrue);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('3-Step Learning Guide'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Reusable CashoraButton and CashoraBadge render properly',
      (WidgetTester tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              const CashoraBadge(label: 'Verified'),
              CashoraButton(
                label: 'Take Quiz',
                variant: CashoraButtonVariant.secondary,
                onPressed: () => tapped = true,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Verified'), findsOneWidget);
    await tester.tap(find.text('Take Quiz'));
    expect(tapped, isTrue);
  });

  test('ResponsiveBreakpoints returns adaptive column counts', () {
    expect(ResponsiveBreakpoints.gridColumns(360), 2);
    expect(ResponsiveBreakpoints.gridColumns(720), 3);
    expect(ResponsiveBreakpoints.gridColumns(1024), 4);
  });

  testWidgets('AtmSafetyScreen renders 6 topics and persists bookmark & read state',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();

    await tester.pumpWidget(
      Provider<LocalStorageService>.value(
        value: storage,
        child: const MaterialApp(home: AtmSafetyScreen()),
      ),
    );

    expect(find.text('ATM Safety Basics'), findsNWidgets(2));
    expect(find.text('0 / 6 Read'), findsOneWidget);
    expect(find.text('1. Meaning of ATM Safety'), findsOneWidget);
    expect(find.text('2. Before Visiting an ATM'), findsOneWidget);
    expect(find.text('3. Checking Surroundings'), findsOneWidget);
    expect(find.text('4. Protecting PIN Privacy'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('6. Completing Transactions Safely'), 200);
    expect(find.text('5. Safe Card Handling'), findsOneWidget);
    expect(find.text('6. Completing Transactions Safely'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('1. Meaning of ATM Safety'), -200);
    await tester.tap(find.text('1. Meaning of ATM Safety'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Example: Just like locking your front door'), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Bookmark topic'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Bookmark topic'));
    await tester.ensureVisible(find.text('Mark as Read'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as Read'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('1 / 6 Read'), -200);
    expect(find.text('1 / 6 Read'), findsOneWidget);
    expect(storage.bookmarks, contains('safety_meaning'));
    expect(storage.completedGuides, contains('safety_meaning'));
  });

  testWidgets('FraudAwarenessScreen renders 7 topics and defensive guidance',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();

    await tester.pumpWidget(
      Provider<LocalStorageService>.value(
        value: storage,
        child: const MaterialApp(home: FraudAwarenessScreen()),
      ),
    );

    expect(find.text('ATM Fraud Awareness'), findsOneWidget);
    expect(find.text('0 / 7 Read'), findsOneWidget);
    expect(find.text('1. Card Trapping'), findsOneWidget);
    expect(find.text('2. Card Skimming'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('7. Social Engineering'), 200);
    expect(find.text('6. Phishing'), findsOneWidget);
    expect(find.text('7. Social Engineering'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('1. Card Trapping'), -200);
    await tester.tap(find.text('1. Card Trapping'));
    await tester.pumpAndSettle();

    expect(find.text('Warning Signs'), findsOneWidget);
    expect(find.text('Prevention'), findsOneWidget);
    expect(find.text('Safe Response'), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Bookmark topic'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Bookmark topic'));
    await tester.ensureVisible(find.text('Mark as Read'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as Read'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('1 / 7 Read'), -200);
    expect(find.text('1 / 7 Read'), findsOneWidget);
    expect(storage.bookmarks, contains('fraud_card_trapping'));
    expect(storage.completedGuides, contains('fraud_card_trapping'));
  });

  testWidgets('CustomerRightsScreen renders 6 RBI topics with source dates',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();

    await tester.pumpWidget(
      Provider<LocalStorageService>.value(
        value: storage,
        child: const MaterialApp(home: CustomerRightsScreen()),
      ),
    );

    expect(find.text('Customer Rights (India)'), findsOneWidget);
    expect(find.text('0 / 6 Read'), findsOneWidget);
    expect(find.text('1. Failed ATM Transactions (T+5 Rule)'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('6. Grievance Redressal (RBI Ombudsman)'),
      200,
    );
    expect(find.text('6. Grievance Redressal (RBI Ombudsman)'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('1. Failed ATM Transactions (T+5 Rule)'),
      -200,
    );
    await tester.tap(find.text('1. Failed ATM Transactions (T+5 Rule)'));
    await tester.pumpAndSettle();

    expect(find.text('Source Date: 20 September 2019'), findsOneWidget);
    expect(find.text('Copy Official Reference Link'), findsOneWidget);

    await tester.ensureVisible(find.text('Mark as Read'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as Read'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('1 / 6 Read'), -200);
    expect(find.text('1 / 6 Read'), findsOneWidget);
    expect(storage.completedGuides, contains('rights_failed_atm'));
  });

  testWidgets('AtmSolutionsScreen renders 6 problem scenarios and step-by-step guidance',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();

    await tester.pumpWidget(
      Provider<LocalStorageService>.value(
        value: storage,
        child: const MaterialApp(home: AtmSolutionsScreen()),
      ),
    );

    expect(find.text('ATM Problem Solutions'), findsNWidgets(2));
    expect(find.text('0 / 6 Read'), findsOneWidget);
    expect(find.text('1. Cash Not Received (Account Debited)'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('6. Unauthorized Transactions'), 200);
    expect(find.text('6. Unauthorized Transactions'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('1. Cash Not Received (Account Debited)'),
      -200,
    );
    await tester.tap(find.text('1. Cash Not Received (Account Debited)'));
    await tester.pumpAndSettle();

    expect(find.text('1. Immediate Steps (At the ATM)'), findsOneWidget);
    expect(find.text('2. Next Steps (Bank & Recovery)'), findsOneWidget);
    expect(find.text('3. Evidence to Keep'), findsOneWidget);

    await tester.ensureVisible(find.text('Mark as Read'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as Read'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('1 / 6 Read'), -200);
    expect(find.text('1 / 6 Read'), findsOneWidget);
    expect(storage.completedGuides, contains('solution_cash_not_received'));
  });

  testWidgets('EmergencyScreen renders Indian helplines, privacy guarantee, and scenarios',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: EmergencyScreen()),
    );

    expect(find.text('Emergency Safety Guide'), findsOneWidget);
    expect(find.text('1930'), findsOneWidget);
    expect(find.text('https://cybercrime.gov.in'), findsOneWidget);
    expect(
      find.textContaining('never asks for, collects, or stores ATM PINs'),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.text('5. Reporting & Contacting Your Bank'),
      200,
    );
    expect(find.text('5. Reporting & Contacting Your Bank'), findsOneWidget);
  });

  testWidgets('LearningGuideScreen navigates 3 stages and persists completion',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();

    await tester.pumpWidget(
      Provider<LocalStorageService>.value(
        value: storage,
        child: const MaterialApp(home: LearningGuideScreen()),
      ),
    );

    expect(find.text('Stage 1 of 3'), findsOneWidget);
    expect(find.text('Before Using ATM'), findsOneWidget);
    expect(find.text('0 / 3 Completed'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Stage 2 of 3'), findsOneWidget);
    expect(find.text('During ATM Use'), findsOneWidget);
    expect(find.text('1 / 3 Completed'), findsOneWidget);

    await tester.tap(find.text('Previous'));
    await tester.pumpAndSettle();
    expect(find.text('Before Using ATM'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Stage 3 of 3'), findsOneWidget);
    expect(find.text('After Completing Transaction'), findsOneWidget);

    await tester.tap(find.text('Finish Guide'));
    await tester.pumpAndSettle();
    expect(find.text('3 / 3 Completed'), findsOneWidget);
    expect(storage.completedGuides, contains('learning_guide_after'));
  });

  testWidgets('QuizScreen runs Beginner quiz with validation, explanations, and score',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();

    await tester.pumpWidget(
      Provider<LocalStorageService>.value(
        value: storage,
        child: const MaterialApp(home: QuizScreen()),
      ),
    );

    expect(find.text('Beginner'), findsOneWidget);
    expect(find.text('Intermediate'), findsOneWidget);
    expect(find.text('Advanced'), findsOneWidget);

    await tester.tap(find.text('Beginner'));
    await tester.pumpAndSettle();

    // Q1
    await tester.tap(find.text('Shield the keypad completely with your free hand'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Submit Answer'), 150);
    await tester.tap(find.text('Submit Answer'));
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Next Question'), 150);
    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();

    // Q2
    await tester.tap(find.text('A well-lit bank-branch ATM with security cameras'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Submit Answer'), 150);
    await tester.tap(find.text('Submit Answer'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Next Question'), 150);
    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();

    // Q3
    await tester.tap(find.text('Keep it until you verify your balance, or shred it'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Submit Answer'), 150);
    await tester.tap(find.text('Submit Answer'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Next Question'), 150);
    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();

    // Q4
    await tester.tap(
      find.text('Your card is returned, cash is pocketed, and welcome screen is back'),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Submit Answer'), 150);
    await tester.tap(find.text('Submit Answer'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Finish Quiz'), 150);
    await tester.tap(find.text('Finish Quiz'));
    await tester.pumpAndSettle();

    expect(find.text('Beginner Quiz Complete'), findsOneWidget);
    expect(find.text('4 / 4 (100%)'), findsOneWidget);
    expect(find.text('4 Correct'), findsOneWidget);
    expect(find.text('0 Incorrect'), findsOneWidget);
    expect(storage.quizzesCompleted, 1);
    expect(storage.bestQuizScore, 100);

    await tester.tap(find.text('Review Answers'));
    await tester.pumpAndSettle();
    expect(find.text('Answer Review'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Download Certificate'), 200);
    expect(find.text('CASHORA ATM SAFETY CERTIFICATE'), findsOneWidget);
    expect(find.text('Download Certificate'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Beginner Quiz Complete'), -200);
    await tester.ensureVisible(find.text('Retry Quiz'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retry Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 4'), findsOneWidget);
  });

  testWidgets('BookmarksScreen displays saved lessons, tips, rights and removes bookmarks',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'cashora_bookmarks': [
        'safety_meaning',
        'tip_slot_check',
        'rights_failed_atm',
      ],
    });
    final storage = await LocalStorageService.init();
    final bookmarkProvider = BookmarkProvider(storage);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<LocalStorageService>.value(value: storage),
          ChangeNotifierProvider<BookmarkProvider>.value(
            value: bookmarkProvider,
          ),
        ],
        child: const MaterialApp(home: BookmarksScreen()),
      ),
    );

    expect(find.text('3 Saved'), findsOneWidget);
    expect(find.text('1. Meaning of ATM Safety'), findsOneWidget);
    expect(find.text('Inspect the Card Slot'), findsOneWidget);
    expect(find.text('1. Failed ATM Transactions (T+5 Rule)'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'Safety Tips'));
    await tester.pumpAndSettle();
    expect(find.text('Inspect the Card Slot'), findsOneWidget);
    expect(find.text('1. Meaning of ATM Safety'), findsNothing);

    await tester.tap(find.byTooltip('Remove bookmark'));
    await tester.pumpAndSettle();

    expect(bookmarkProvider.isBookmarked('tip_slot_check'), isFalse);
    expect(storage.bookmarks, isNot(contains('tip_slot_check')));
    expect(find.text('2 Saved'), findsOneWidget);
  });

  testWidgets('SearchScreen shows suggestions, matching results, and no-results state',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SearchScreen()),
    );

    expect(find.text('Popular Suggestions'), findsOneWidget);
    expect(find.text('Skimming'), findsOneWidget);

    await tester.tap(find.text('Skimming'));
    await tester.pumpAndSettle();
    expect(find.text('2. Card Skimming'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'xyznonexistentterm');
    await tester.pumpAndSettle();
    expect(find.text('No matching results for "xyznonexistentterm"'), findsOneWidget);
  });

  testWidgets('DailyTipsScreen renders featured tip, categories, previous tips, and share',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();
    final bookmarkProvider = BookmarkProvider(storage);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<LocalStorageService>.value(value: storage),
          ChangeNotifierProvider<BookmarkProvider>.value(
            value: bookmarkProvider,
          ),
        ],
        child: const MaterialApp(home: DailyTipsScreen()),
      ),
    );

    expect(find.text('Tip of the Day'), findsOneWidget);
    expect(find.text('Inspect the Card Slot'), findsOneWidget);
    expect(find.text('Previous & Categorized Tips'), findsOneWidget);
    expect(find.text('Shield Your PIN'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'PIN Privacy'));
    await tester.pumpAndSettle();
    expect(find.text('Shield Your PIN'), findsOneWidget);
    expect(find.text('Decline Stranger Help'), findsNothing);

    await tester.ensureVisible(find.text('Share Tip'));
    await tester.tap(find.text('Share Tip'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('ProgressScreen displays statistics, module progress, and achievements',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'cashora_completed_guides': ['safety_meaning', 'fraud_card_trapping'],
      'cashora_bookmarks': ['safety_meaning', 'tip_slot_check', 'rights_failed_atm'],
      'cashora_quizzes_completed': 2,
      'cashora_best_quiz_score': 85,
    });
    final storage = await LocalStorageService.init();
    final bookmarkProvider = BookmarkProvider(storage);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<LocalStorageService>.value(value: storage),
          ChangeNotifierProvider<BookmarkProvider>.value(
            value: bookmarkProvider,
          ),
        ],
        child: const MaterialApp(home: ProgressScreen()),
      ),
    );

    expect(find.text('2/28'), findsOneWidget);
    expect(find.text('85%'), findsOneWidget);
    expect(find.text('7% Complete'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Module Breakdown'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Module Breakdown'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Quiz Master'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('First Step'), findsOneWidget);
    expect(find.text('Quiz Master'), findsOneWidget);
  });

  test('LocalStorageService persists onboarding, bookmarks, quizzes, lessons, settings, and progress',
      () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();

    await storage.setOnboardingDone(true);
    await storage.setBookmarks(['safety_meaning', 'tip_slot_check']);
    await storage.setCompletedGuides(['safety_meaning']);
    await storage.setUserSettings(
      const UserSettings(
        themeMode: 'dark',
        textScale: 1.15,
        remindersEnabled: true,
        dailyTipsEnabled: false,
      ),
    );
    await storage.addQuizResult(
      const StoredQuizResult(
        difficulty: 'Intermediate',
        score: 3,
        total: 4,
        percentage: 75,
        completedAtIso: '2026-12-28T15:00:00',
      ),
    );

    expect(storage.isOnboardingDone, isTrue);
    expect(storage.bookmarks, ['safety_meaning', 'tip_slot_check']);
    expect(storage.completedGuides, ['safety_meaning']);
    expect(storage.userSettings.themeMode, 'dark');
    expect(storage.userSettings.textScale, 1.15);
    expect(storage.userSettings.remindersEnabled, isTrue);
    expect(storage.userSettings.dailyTipsEnabled, isFalse);
    expect(storage.quizHistory.length, 1);
    expect(storage.quizHistory.first.difficulty, 'Intermediate');
    expect(storage.bestQuizScore, 75);
    expect(storage.progressSnapshot.completedLessonsCount, 1);
    expect(storage.progressSnapshot.bookmarksCount, 2);
    expect(storage.progressSnapshot.quizzesCompleted, 1);
  });

  testWidgets('ProfileScreen updates text size, reminders, and resets progress with confirmation',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'cashora_completed_guides': ['safety_meaning'],
      'cashora_bookmarks': ['safety_meaning'],
      'cashora_quizzes_completed': 1,
      'cashora_best_quiz_score': 100,
    });
    final storage = await LocalStorageService.init();
    final themeProvider = ThemeProvider(storage);
    final bookmarkProvider = BookmarkProvider(storage);
    final settingsProvider = SettingsProvider(storage);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<LocalStorageService>.value(value: storage),
          ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
          ChangeNotifierProvider<BookmarkProvider>.value(
            value: bookmarkProvider,
          ),
          ChangeNotifierProvider<SettingsProvider>.value(
            value: settingsProvider,
          ),
        ],
        child: const MaterialApp(home: ProfileScreen()),
      ),
    );

    expect(find.text('Cashora Learner'), findsOneWidget);
    expect(find.text('1/28'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Large'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Large'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Large'));
    await tester.pumpAndSettle();
    expect(settingsProvider.textScale, 1.15);

    await tester.scrollUntilVisible(
      find.text('Reset Learning Progress'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Reset Learning Progress'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset Learning Progress'));
    await tester.pumpAndSettle();

    expect(find.text('Reset Learning Progress?'), findsOneWidget);
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    expect(storage.completedGuides, isEmpty);
    expect(storage.quizzesCompleted, 0);
    expect(storage.bookmarks, isEmpty);
  });

  testWidgets('NotificationsScreen toggles reminders and triggers test notification',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();
    final settingsProvider = SettingsProvider(storage);

    await tester.pumpWidget(
      ChangeNotifierProvider<SettingsProvider>.value(
        value: settingsProvider,
        child: const MaterialApp(home: NotificationsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Local Safety Reminders'), findsOneWidget);
    expect(find.text('Scheduled for 09:00 daily'), findsOneWidget);

    await tester.tap(find.text('Enable Learning Reminders'));
    await tester.pumpAndSettle();
    expect(settingsProvider.remindersEnabled, isTrue);

    await tester.scrollUntilVisible(
      find.text('Send Test Safety Reminder'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Send Test Safety Reminder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send Test Safety Reminder'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('ReferenceLibraryScreen renders resources, filters, and copies contacts',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ReferenceLibraryScreen()),
    );

    expect(find.text('Reference Library'), findsNWidgets(2));
    expect(find.text('10 Resources'), findsOneWidget);
    expect(find.text('ATM Pre-Use Inspection Checklist'), findsOneWidget);

    final chip = find.widgetWithText(FilterChip, 'Useful Contacts');
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(find.text('National Cyber Crime Helpline — 1930'), findsOneWidget);
    expect(find.text('ATM Pre-Use Inspection Checklist'), findsNothing);
  });

  testWidgets('HelpAboutScreen renders share actions, help, FAQ, and contact info',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'cashora_best_quiz_score': 90});
    final storage = await LocalStorageService.init();

    await tester.pumpWidget(
      Provider<LocalStorageService>.value(
        value: storage,
        child: const MaterialApp(home: HelpAboutScreen()),
      ),
    );

    expect(find.text('Share Cashora'), findsOneWidget);
    expect(find.text('Share Safety Tip'), findsOneWidget);
    expect(find.text('Share Learning Content'), findsOneWidget);
    expect(find.text('Share Quiz Achievement'), findsOneWidget);

    await tester.tap(find.text('Share Quiz Achievement'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(SnackBar), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Frequently Asked Questions'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Does Cashora work completely offline?'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Contact Information'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('support@cashora-guide.example'), findsOneWidget);
  });

  testWidgets('CashoraAnimatedReveal and global text scaling respect accessibility settings',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'cashora_onboarding_done': true});
    final storage = await LocalStorageService.init();
    final themeProvider = ThemeProvider(storage);
    final settingsProvider = SettingsProvider(storage);
    await settingsProvider.setTextScale(1.3);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<LocalStorageService>.value(value: storage),
          ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
          ChangeNotifierProvider<SettingsProvider>.value(
            value: settingsProvider,
          ),
        ],
        child: const CashoraApp(),
      ),
    );

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    final media = MediaQuery.of(tester.element(find.text('Cashora – ATM Safety Guide')));
    expect(media.textScaler.scale(1.0), 1.3);

    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          home: Scaffold(
            body: CashoraAnimatedReveal(child: Text('Reduced Motion Ready')),
          ),
        ),
      ),
    );
    expect(find.text('Reduced Motion Ready'), findsOneWidget);
  });
}
