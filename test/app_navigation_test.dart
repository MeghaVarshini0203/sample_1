import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cashora/core/navigation/app_router.dart';
import 'package:cashora/core/navigation/app_routes.dart';
import 'package:cashora/core/storage/local_storage_service.dart';
import 'package:cashora/core/theme/theme_provider.dart';
import 'package:cashora/features/bookmarks/bookmark_provider.dart';
import 'package:cashora/features/customer_rights/customer_rights_screen.dart';
import 'package:cashora/features/profile/settings_provider.dart';
import 'package:cashora/features/quiz/quiz_models.dart';
import 'package:cashora/features/quiz/quiz_repository.dart';
import 'package:cashora/shared/widgets/app_shell.dart';

void main() {
  testWidgets('AppShell switches all 5 bottom navigation tabs cleanly',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'cashora_onboarding_done': true});
    final storage = await LocalStorageService.init();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<LocalStorageService>.value(value: storage),
          ChangeNotifierProvider<ThemeProvider>(
            create: (_) => ThemeProvider(storage),
          ),
          ChangeNotifierProvider<BookmarkProvider>(
            create: (_) => BookmarkProvider(storage),
          ),
          ChangeNotifierProvider<SettingsProvider>(
            create: (_) => SettingsProvider(storage),
          ),
        ],
        child: MaterialApp(
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: const AppShell(),
        ),
      ),
    );

    expect(find.text('Cashora – ATM Safety Guide'), findsOneWidget);

    await tester.tap(find.text('Guides'));
    await tester.pumpAndSettle();
    expect(find.text('ATM Safety Basics'), findsOneWidget);

    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Beginner'), findsOneWidget);

    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(find.text('Reference Library'), findsOneWidget);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Learning Progress'), findsOneWidget);
  });

  testWidgets('AppRouter resolves all named routes and fallback route',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'cashora_onboarding_done': true});
    final storage = await LocalStorageService.init();
    final navigatorKey = GlobalKey<NavigatorState>();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<LocalStorageService>.value(value: storage),
          ChangeNotifierProvider<ThemeProvider>(
            create: (_) => ThemeProvider(storage),
          ),
          ChangeNotifierProvider<BookmarkProvider>(
            create: (_) => BookmarkProvider(storage),
          ),
          ChangeNotifierProvider<SettingsProvider>(
            create: (_) => SettingsProvider(storage),
          ),
        ],
        child: MaterialApp(
          navigatorKey: navigatorKey,
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: const AppShell(),
        ),
      ),
    );

    final routesToTest = [
      AppRoutes.safety,
      AppRoutes.learningGuide,
      AppRoutes.fraud,
      AppRoutes.rights,
      AppRoutes.solutions,
      AppRoutes.emergency,
      AppRoutes.quiz,
      AppRoutes.bookmarks,
      AppRoutes.search,
      AppRoutes.tips,
      AppRoutes.progress,
      AppRoutes.library,
      AppRoutes.profile,
      AppRoutes.notifications,
      AppRoutes.helpAbout,
      AppRoutes.interactiveLearning,
      AppRoutes.rewards,
      AppRoutes.caseStudies,
      AppRoutes.login,
      AppRoutes.register,
      AppRoutes.forgotPassword,
      '/unknown-route',
    ];

    for (final route in routesToTest) {
      navigatorKey.currentState!.pushNamed(route);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('CustomerRightsScreen copies official reference URL with feedback',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();

    await tester.pumpWidget(
      Provider<LocalStorageService>.value(
        value: storage,
        child: const MaterialApp(home: CustomerRightsScreen()),
      ),
    );

    await tester.tap(find.text('1. Failed ATM Transactions (T+5 Rule)'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Copy Official Reference Link'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Copy Official Reference Link'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copy Official Reference Link'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SnackBar), findsOneWidget);
  });

  test('QuizRepository provides 4-option questions for all 3 difficulties', () {
    const repo = QuizRepository();
    for (final difficulty in QuizDifficulty.values) {
      final questions = repo.getQuestions(difficulty);
      expect(questions.length, 4);
      for (final q in questions) {
        expect(q.options.length, 4);
        expect(q.correctIndex, inInclusiveRange(0, 3));
        expect(q.explanation.isNotEmpty, isTrue);
      }
    }
  });

  testWidgets('AppShell renders cleanly in dark mode on tablet width',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'cashora_onboarding_done': true,
      'cashora_theme_mode': 'dark',
    });
    final storage = await LocalStorageService.init();

    tester.view.physicalSize = const Size(1024, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<LocalStorageService>.value(value: storage),
          ChangeNotifierProvider<ThemeProvider>(
            create: (_) => ThemeProvider(storage),
          ),
          ChangeNotifierProvider<BookmarkProvider>(
            create: (_) => BookmarkProvider(storage),
          ),
          ChangeNotifierProvider<SettingsProvider>(
            create: (_) => SettingsProvider(storage),
          ),
        ],
        child: MaterialApp(
          themeMode: ThemeMode.dark,
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: const AppShell(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cashora – ATM Safety Guide'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
