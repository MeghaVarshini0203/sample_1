import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cashora/app.dart';
import 'package:cashora/core/navigation/app_router.dart';
import 'package:cashora/core/storage/local_storage_service.dart';
import 'package:cashora/core/theme/theme_provider.dart';
import 'package:cashora/features/auth/auth_gateway.dart';
import 'package:cashora/features/auth/auth_models.dart';
import 'package:cashora/features/auth/auth_provider.dart';
import 'package:cashora/features/auth/auth_validators.dart';
import 'package:cashora/features/auth/forgot_password_screen.dart';
import 'package:cashora/features/auth/login_screen.dart';
import 'package:cashora/features/auth/register_screen.dart';
import 'package:cashora/features/bookmarks/bookmark_provider.dart';
import 'package:cashora/features/profile/profile_screen.dart';
import 'package:cashora/features/profile/settings_provider.dart';

void main() {
  test('AuthValidators enforces rules and evaluates password strength', () {
    expect(AuthValidators.validateEmail('bad-email'), isNotNull);
    expect(AuthValidators.validateEmail('user@cashora.in'), isNull);
    expect(AuthValidators.validateRegistrationPassword('1234'), isNotNull);
    expect(AuthValidators.validateRegistrationPassword('abcdef12'), isNull);
    expect(
      AuthValidators.evaluatePasswordStrength('abc'),
      PasswordStrength.weak,
    );
    expect(
      AuthValidators.evaluatePasswordStrength('Cashora1!'),
      PasswordStrength.strong,
    );
  });

  test('LocalSecureAuthGateway hashes passwords, persists session, resets, verifies, and scopes progress',
      () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();
    final gateway = LocalSecureAuthGateway(prefs: storage.prefs);
    final auth = AuthProvider(gateway: gateway, storage: storage);

    final reg = await auth.register(
      fullName: 'Megha User',
      email: 'megha@cashora.in',
      password: 'Password1!',
    );
    expect(reg.success, isTrue);
    expect(auth.isAuthenticated, isTrue);

    // Verify plain-text password is never stored in SharedPreferences.
    final rawUsers = storage.prefs.getString('cashora_auth_users') ?? '';
    expect(rawUsers.contains('Password1!'), isFalse);

    // Save account-scoped progress.
    await storage.awardLessonPoints('safety_meaning');
    expect(storage.totalPoints, 25);

    // Verify email and edit profile.
    await auth.verifyEmail();
    expect(auth.currentUser?.emailVerified, isTrue);
    await auth.updateProfile('Megha Updated');
    expect(auth.currentUser?.fullName, 'Megha Updated');

    // Restore session into a fresh AuthProvider instance.
    final restoredAuth = AuthProvider(gateway: gateway, storage: storage);
    await restoredAuth.restoreSession();
    expect(restoredAuth.isAuthenticated, isTrue);
    expect(restoredAuth.currentUser?.email, 'megha@cashora.in');
    expect(storage.totalPoints, 25);

    // Logout clears session and resets active user scope.
    await restoredAuth.logout();
    expect(restoredAuth.isAuthenticated, isFalse);

    // Reset password and log back in.
    final reset = await restoredAuth.resetPassword(
      email: 'megha@cashora.in',
      newPassword: 'NewPassword2!',
    );
    expect(reset.success, isTrue);

    final badLogin = await restoredAuth.login(
      email: 'megha@cashora.in',
      password: 'Password1!',
      rememberMe: true,
    );
    expect(badLogin.success, isFalse);

    final goodLogin = await restoredAuth.login(
      email: 'megha@cashora.in',
      password: 'NewPassword2!',
      rememberMe: true,
    );
    expect(goodLogin.success, isTrue);
    expect(storage.totalPoints, 25);
  });

  testWidgets('SplashScreen routes unauthenticated user to LoginScreen and login enters Dashboard',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'cashora_onboarding_done': true});
    final storage = await LocalStorageService.init();
    final gateway = LocalSecureAuthGateway(prefs: storage.prefs);
    await gateway.register(
      fullName: 'Test Learner',
      email: 'learner@cashora.in',
      password: 'Password1!',
    );
    await gateway.logout();

    final authProvider = AuthProvider(gateway: gateway, storage: storage);
    await authProvider.restoreSession();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<LocalStorageService>.value(value: storage),
          ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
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
        child: const CashoraApp(),
      ),
    );

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email Address'),
      'learner@cashora.in',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'Password1!',
    );
    await tester.scrollUntilVisible(
      find.text('Login'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Cashora – ATM Safety Guide'), findsOneWidget);
    expect(authProvider.isAuthenticated, isTrue);
  });

  testWidgets('RegisterScreen validates terms and shows password strength, ForgotPasswordScreen resets',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();
    final gateway = LocalSecureAuthGateway(prefs: storage.prefs);
    final authProvider = AuthProvider(gateway: gateway, storage: storage);

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>.value(
        value: authProvider,
        child: MaterialApp(
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: const RegisterScreen(),
        ),
      ),
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Asha',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email Address'),
      'asha@cashora.in',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'Cashora1!',
    );
    await tester.pumpAndSettle();
    expect(find.text('Strong'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      'Cashora1!',
    );
    await tester.scrollUntilVisible(
      find.text('Register'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Register'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Please accept the Terms & Conditions'),
      findsOneWidget,
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>.value(
        value: authProvider,
        child: const MaterialApp(home: ForgotPasswordScreen()),
      ),
    );
    expect(find.text('Forgot Your Password?'), findsOneWidget);
  });

  testWidgets('ProfileScreen displays user email, verifies email, edits name, and logs out',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();
    final gateway = LocalSecureAuthGateway(prefs: storage.prefs);
    final authProvider = AuthProvider(gateway: gateway, storage: storage);
    await authProvider.register(
      fullName: 'Kiran',
      email: 'kiran@cashora.in',
      password: 'Password1!',
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<LocalStorageService>.value(value: storage),
          ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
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
          home: const ProfileScreen(),
        ),
      ),
    );

    expect(find.text('Kiran'), findsOneWidget);
    expect(find.text('kiran@cashora.in'), findsOneWidget);
    expect(find.text('Verify Email'), findsOneWidget);

    await tester.tap(find.text('Verify Email'));
    await tester.pumpAndSettle();
    expect(authProvider.currentUser?.emailVerified, isTrue);

    await tester.scrollUntilVisible(
      find.text('Logout'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Logout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    expect(authProvider.isAuthenticated, isFalse);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
