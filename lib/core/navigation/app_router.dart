import 'package:material_ui/material_ui.dart';
import '../../features/atm_solutions/atm_solutions_screen.dart';
import '../../features/customer_rights/customer_rights_screen.dart';
import '../../features/emergency/emergency_screen.dart';
import '../../features/fraud_awareness/fraud_awareness_screen.dart';
import '../../features/learning_guide/learning_guide_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/safety_basics/atm_safety_screen.dart';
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
        return _placeholder(
          settings,
          title: 'Safety Quizzes',
          description: 'Interactive ATM safety scenarios and scoring.',
          icon: Icons.quiz_outlined,
        );
      case AppRoutes.bookmarks:
        return _placeholder(
          settings,
          title: 'Bookmarks',
          description: 'Saved guides and quick-access safety cards.',
          icon: Icons.bookmark_outline,
        );
      case AppRoutes.search:
        return _placeholder(
          settings,
          title: 'Search',
          description: 'Instant offline search across all Cashora guides.',
          icon: Icons.search,
        );
      case AppRoutes.tips:
        return _placeholder(
          settings,
          title: 'Daily Tips',
          description: 'Daily bite-sized ATM security reminders.',
          icon: Icons.lightbulb_outline,
        );
      case AppRoutes.progress:
        return _placeholder(
          settings,
          title: 'Progress Tracking',
          description: 'Track completed guides and quiz mastery.',
          icon: Icons.insights_outlined,
        );
      case AppRoutes.library:
        return _placeholder(
          settings,
          title: 'Reference Library',
          description: 'Offline ATM terminology, codes, and checklists.',
          icon: Icons.menu_book_outlined,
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
