import '../../core/constants/app_icons.dart';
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
        icon: AppIcons.safety,
      ),
      SafetyModule(
        id: 'fraud',
        title: 'Fraud Awareness',
        subtitle: 'Skimmers, shimmers & shoulder surfing',
        route: AppRoutes.fraud,
        icon: AppIcons.fraud,
      ),
      SafetyModule(
        id: 'rights',
        title: 'Customer Rights',
        subtitle: 'Failed txn rules & dispute timelines',
        route: AppRoutes.rights,
        icon: AppIcons.rights,
      ),
      SafetyModule(
        id: 'solutions',
        title: 'ATM Solutions',
        subtitle: 'Card stuck, no cash & error codes',
        route: AppRoutes.solutions,
        icon: AppIcons.solutions,
      ),
      SafetyModule(
        id: 'emergency',
        title: 'Emergency Guide',
        subtitle: 'Immediate card block & helplines',
        route: AppRoutes.emergency,
        icon: AppIcons.emergency,
      ),
      SafetyModule(
        id: 'quiz',
        title: 'Safety Quizzes',
        subtitle: 'Test your ATM safety readiness',
        route: AppRoutes.quiz,
        icon: AppIcons.quiz,
      ),
      SafetyModule(
        id: 'tips',
        title: 'Daily Tips',
        subtitle: 'Bite-sized daily security habits',
        route: AppRoutes.tips,
        icon: AppIcons.tips,
      ),
      SafetyModule(
        id: 'library',
        title: 'Reference Library',
        subtitle: 'Offline glossary & bank checklists',
        route: AppRoutes.library,
        icon: AppIcons.library,
      ),
    ];
  }
}
