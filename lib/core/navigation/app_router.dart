import 'package:material_ui/material_ui.dart';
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
        return _placeholder(
          settings,
          title: 'Onboarding',
          description: 'Interactive Cashora onboarding flow.',
          icon: Icons.waving_hand_outlined,
        );
      case AppRoutes.safety:
        return _placeholder(
          settings,
          title: 'ATM Safety',
          description: 'Essential physical and PIN safety checklists.',
          icon: Icons.shield_outlined,
        );
      case AppRoutes.fraud:
        return _placeholder(
          settings,
          title: 'Fraud Awareness',
          description: 'Spot skimmers, card traps, and social engineering.',
          icon: Icons.warning_amber_rounded,
        );
      case AppRoutes.rights:
        return _placeholder(
          settings,
          title: 'Customer Rights',
          description: 'Regulatory protections and chargeback timelines.',
          icon: Icons.gavel_outlined,
        );
      case AppRoutes.solutions:
        return _placeholder(
          settings,
          title: 'ATM Problem Solutions',
          description: 'Step-by-step recovery for stuck cards and failed debits.',
          icon: Icons.build_circle_outlined,
        );
      case AppRoutes.emergency:
        return _placeholder(
          settings,
          title: 'Emergency Guide',
          description: 'Rapid card blocking and fraud reporting steps.',
          icon: Icons.emergency_outlined,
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
