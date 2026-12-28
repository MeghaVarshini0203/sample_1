import 'package:material_ui/material_ui.dart';
import '../../core/navigation/app_routes.dart';
import '../models/safety_module.dart';

/// Provides the foundational list of Cashora ATM safety modules.
class ModuleRepository {
  const ModuleRepository();

  List<SafetyModule> getModules() {
    return const [
      SafetyModule(
        id: 'safety',
        title: 'ATM Safety',
        subtitle: 'Pre-use, PIN & surroundings checks',
        route: AppRoutes.safety,
        icon: Icons.shield_outlined,
      ),
      SafetyModule(
        id: 'fraud',
        title: 'Fraud Awareness',
        subtitle: 'Skimmers, shimmers & shoulder surfing',
        route: AppRoutes.fraud,
        icon: Icons.warning_amber_rounded,
      ),
      SafetyModule(
        id: 'rights',
        title: 'Customer Rights',
        subtitle: 'Failed txn rules & dispute timelines',
        route: AppRoutes.rights,
        icon: Icons.gavel_outlined,
      ),
      SafetyModule(
        id: 'solutions',
        title: 'ATM Solutions',
        subtitle: 'Card stuck, no cash & error codes',
        route: AppRoutes.solutions,
        icon: Icons.build_circle_outlined,
      ),
      SafetyModule(
        id: 'emergency',
        title: 'Emergency Guide',
        subtitle: 'Immediate card block & helplines',
        route: AppRoutes.emergency,
        icon: Icons.emergency_outlined,
      ),
      SafetyModule(
        id: 'quiz',
        title: 'Safety Quizzes',
        subtitle: 'Test your ATM safety readiness',
        route: AppRoutes.quiz,
        icon: Icons.quiz_outlined,
      ),
      SafetyModule(
        id: 'tips',
        title: 'Daily Tips',
        subtitle: 'Bite-sized daily security habits',
        route: AppRoutes.tips,
        icon: Icons.lightbulb_outline,
      ),
      SafetyModule(
        id: 'library',
        title: 'Reference Library',
        subtitle: 'Offline glossary & bank checklists',
        route: AppRoutes.library,
        icon: Icons.menu_book_outlined,
      ),
    ];
  }
}
