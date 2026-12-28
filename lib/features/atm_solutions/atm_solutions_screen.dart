import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_icons.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/storage/local_storage_service.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/cashora_badge.dart';
import '../../shared/widgets/cashora_button.dart';
import '../../shared/widgets/cashora_card.dart';
import '../../shared/widgets/responsive_layout.dart';
import 'atm_problem_model.dart';
import 'atm_solutions_repository.dart';

/// Step-by-step troubleshooting guide for 6 common ATM problems.
class AtmSolutionsScreen extends StatefulWidget {
  const AtmSolutionsScreen({super.key});

  @override
  State<AtmSolutionsScreen> createState() => _AtmSolutionsScreenState();
}

class _AtmSolutionsScreenState extends State<AtmSolutionsScreen> {
  final List<AtmProblem> _problems =
      const AtmSolutionsRepository().getProblems();
  late Set<String> _bookmarks;
  late Set<String> _completed;

  @override
  void initState() {
    super.initState();
    final storage = context.read<LocalStorageService?>();
    _bookmarks = Set<String>.from(storage?.bookmarks ?? const []);
    _completed = Set<String>.from(storage?.completedGuides ?? const []);
  }

  Future<void> _toggleBookmark(String id) async {
    setState(() {
      if (_bookmarks.contains(id)) {
        _bookmarks.remove(id);
      } else {
        _bookmarks.add(id);
      }
    });
    final storage = context.read<LocalStorageService?>();
    await storage?.setBookmarks(_bookmarks.toList());
  }

  Future<void> _toggleCompleted(String id) async {
    final wasCompleted = _completed.contains(id);
    setState(() {
      if (wasCompleted) {
        _completed.remove(id);
      } else {
        _completed.add(id);
      }
    });
    final storage = context.read<LocalStorageService?>();
    await storage?.setCompletedGuides(_completed.toList());
    if (!wasCompleted && storage != null) {
      await storage.awardLessonPoints(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final completedCount =
        _problems.where((p) => _completed.contains(p.id)).length;

    return Scaffold(
      appBar: AppBar(title: const Text('ATM Problem Solutions')),
      body: ResponsiveContainer(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.navyPrimary, AppColors.tealSecondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        AppIcons.solutions,
                        color: AppColors.pureWhite,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'ATM Problem Solutions',
                          style: TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      CashoraBadge(
                        label: '$completedCount / ${_problems.length} Read',
                        backgroundColor: Colors.white24,
                        foregroundColor: AppColors.pureWhite,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Select the ATM issue you are facing for calm, step-by-step recovery guidance.',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      CashoraButton(
                        label: 'Emergency Guide',
                        icon: AppIcons.emergency,
                        variant: CashoraButtonVariant.danger,
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.emergency),
                      ),
                      CashoraButton(
                        label: 'Customer Rights',
                        icon: AppIcons.rights,
                        variant: CashoraButtonVariant.secondary,
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.rights),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ..._problems.map(
              (problem) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ProblemSolutionCard(
                  problem: problem,
                  theme: theme,
                  isBookmarked: _bookmarks.contains(problem.id),
                  isCompleted: _completed.contains(problem.id),
                  onToggleBookmark: () => _toggleBookmark(problem.id),
                  onToggleCompleted: () => _toggleCompleted(problem.id),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProblemSolutionCard extends StatelessWidget {
  const _ProblemSolutionCard({
    required this.problem,
    required this.theme,
    required this.isBookmarked,
    required this.isCompleted,
    required this.onToggleBookmark,
    required this.onToggleCompleted,
  });

  final AtmProblem problem;
  final ThemeData theme;
  final bool isBookmarked;
  final bool isCompleted;
  final VoidCallback onToggleBookmark;
  final VoidCallback onToggleCompleted;

  Color _urgencyColor() {
    switch (problem.urgency) {
      case 'Critical':
      case 'Urgent':
        return AppColors.danger;
      case 'Action Needed':
        return AppColors.warning;
      default:
        return AppColors.tealSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final badgeColor = _urgencyColor();

    return CashoraCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: isCompleted
              ? AppColors.success.withValues(alpha: 0.16)
              : badgeColor.withValues(alpha: 0.14),
          child: Icon(
            isCompleted ? Icons.check_rounded : problem.icon,
            color: isCompleted ? AppColors.success : badgeColor,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(problem.title, style: theme.textTheme.titleSmall),
            ),
            CashoraBadge(
              label: problem.urgency,
              backgroundColor: badgeColor.withValues(alpha: 0.14),
              foregroundColor: badgeColor,
            ),
          ],
        ),
        subtitle: Text(problem.summary, style: theme.textTheme.bodySmall),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          const Divider(),
          _StepGroup(
            title: '1. Immediate Steps (At the ATM)',
            items: problem.immediateSteps,
            accentColor: AppColors.danger,
            theme: theme,
          ),
          const SizedBox(height: 10),
          _StepGroup(
            title: '2. Next Steps (Bank & Recovery)',
            items: problem.nextSteps,
            accentColor: AppColors.tealSecondary,
            theme: theme,
          ),
          const SizedBox(height: 10),
          _StepGroup(
            title: '3. Evidence to Keep',
            items: problem.evidenceToKeep,
            accentColor: AppColors.navyPrimary,
            theme: theme,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark solution',
                icon: Icon(
                  isBookmarked ? AppIcons.bookmarksFilled : AppIcons.bookmarks,
                  color: isBookmarked ? AppColors.tealSecondary : null,
                ),
                onPressed: onToggleBookmark,
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: onToggleCompleted,
                icon: Icon(
                  isCompleted
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 18,
                ),
                label: Text(isCompleted ? 'Completed' : 'Mark as Read'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepGroup extends StatelessWidget {
  const _StepGroup({
    required this.title,
    required this.items,
    required this.accentColor,
    required this.theme,
  });

  final String title;
  final List<String> items;
  final Color accentColor;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.labelLarge?.copyWith(color: accentColor),
        ),
        const SizedBox(height: 4),
        ...items.asMap().entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${entry.key + 1}. ',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: accentColor,
                      ),
                    ),
                    Expanded(
                      child: Text(entry.value, style: theme.textTheme.bodyMedium),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
