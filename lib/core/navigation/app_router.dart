import 'package:material_ui/material_ui.dart';
import '../../features/atm_solutions/atm_solutions_screen.dart';
import '../../features/auth/forgot_password_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/bookmarks/bookmarks_screen.dart';
import '../../features/customer_rights/customer_rights_screen.dart';
import '../../features/daily_tips/daily_tips_screen.dart';
import '../../features/education_hub/case_studies_screen.dart';
import '../../features/emergency/emergency_screen.dart';
import '../../features/fraud_awareness/fraud_awareness_screen.dart';
import '../../features/gamification/rewards_dashboard_screen.dart';
import '../../features/help_about/help_about_screen.dart';
import '../../features/interactive_learning/interactive_learning_screen.dart';
import '../../features/learning_guide/learning_guide_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/progress/progress_screen.dart';
import '../../features/quiz/quiz_screen.dart';
import '../../features/reference_library/reference_library_screen.dart';
import '../../features/safety_basics/atm_safety_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/module_placeholder_screen.dart';
import 'app_routes.dart';

/// Centralized route generator for Cashora.
class AppRouter {
  const AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute<void>(
          builder: (_) => const SplashScreen(),
          settings: settings,
        );
      case AppRoutes.home:
        return MaterialPageRoute<void>(
          builder: (_) => const AppShell(),
          settings: settings,
        );
      case AppRoutes.onboarding:
        return MaterialPageRoute<void>(
          builder: (_) => const OnboardingScreen(),
          settings: settings,
        );
      case AppRoutes.safety:
        return MaterialPageRoute<void>(
          builder: (_) => const AtmSafetyScreen(),
          settings: settings,
        );
      case AppRoutes.learningGuide:
        return MaterialPageRoute<void>(
          builder: (_) => const LearningGuideScreen(),
          settings: settings,
        );
      case AppRoutes.fraud:
        return MaterialPageRoute<void>(
          builder: (_) => const FraudAwarenessScreen(),
          settings: settings,
        );
      case AppRoutes.rights:
        return MaterialPageRoute<void>(
          builder: (_) => const CustomerRightsScreen(),
          settings: settings,
        );
      case AppRoutes.solutions:
        return MaterialPageRoute<void>(
          builder: (_) => const AtmSolutionsScreen(),
          settings: settings,
        );
      case AppRoutes.emergency:
        return MaterialPageRoute<void>(
          builder: (_) => const EmergencyScreen(),
          settings: settings,
        );
      case AppRoutes.quiz:
        return MaterialPageRoute<void>(
          builder: (_) => const QuizScreen(),
          settings: settings,
        );
      case AppRoutes.bookmarks:
        return MaterialPageRoute<void>(
          builder: (_) => const BookmarksScreen(),
          settings: settings,
        );
      case AppRoutes.search:
        final initialQuery =
            settings.arguments is String ? settings.arguments! as String : '';
        return MaterialPageRoute<void>(
          builder: (_) => SearchScreen(initialQuery: initialQuery),
          settings: settings,
        );
      case AppRoutes.tips:
        return MaterialPageRoute<void>(
          builder: (_) => const DailyTipsScreen(),
          settings: settings,
        );
      case AppRoutes.progress:
        return MaterialPageRoute<void>(
          builder: (_) => const ProgressScreen(),
          settings: settings,
        );
      case AppRoutes.profile:
        return MaterialPageRoute<void>(
          builder: (_) => const ProfileScreen(),
          settings: settings,
        );
      case AppRoutes.notifications:
        return MaterialPageRoute<void>(
          builder: (_) => const NotificationsScreen(),
          settings: settings,
        );
      case AppRoutes.helpAbout:
        return MaterialPageRoute<void>(
          builder: (_) => const HelpAboutScreen(),
          settings: settings,
        );
      case AppRoutes.interactiveLearning:
        return MaterialPageRoute<void>(
          builder: (_) => const InteractiveLearningScreen(),
          settings: settings,
        );
      case AppRoutes.rewards:
        return MaterialPageRoute<void>(
          builder: (_) => const RewardsDashboardScreen(),
          settings: settings,
        );
      case AppRoutes.caseStudies:
        return MaterialPageRoute<void>(
          builder: (_) => const CaseStudiesScreen(),
          settings: settings,
        );
      case AppRoutes.login:
        return MaterialPageRoute<void>(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );
      case AppRoutes.register:
        return MaterialPageRoute<void>(
          builder: (_) => const RegisterScreen(),
          settings: settings,
        );
      case AppRoutes.forgotPassword:
        return MaterialPageRoute<void>(
          builder: (_) => const ForgotPasswordScreen(),
          settings: settings,
        );
      case AppRoutes.library:
        return MaterialPageRoute<void>(
          builder: (_) => const ReferenceLibraryScreen(),
          settings: settings,
        );
      default:
        return _placeholder(
          settings,
          title: 'Page Not Found',
          description: 'The requested route "${settings.name}" is not available.',
          icon: Icons.error_outline,
        );
    }
  }

  static MaterialPageRoute<void> _placeholder(
    RouteSettings settings, {
    required String title,
    required String description,
    required IconData icon,
  }) {
    return MaterialPageRoute<void>(
      builder: (_) => ModulePlaceholderScreen(
        title: title,
        description: description,
        icon: icon,
      ),
      settings: settings,
    );
  }
}
