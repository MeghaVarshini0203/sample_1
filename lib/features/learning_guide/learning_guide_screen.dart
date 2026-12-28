import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/storage/local_storage_service.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/cashora_badge.dart';
import '../../shared/widgets/cashora_button.dart';
import '../../shared/widgets/cashora_card.dart';
import '../../shared/widgets/responsive_layout.dart';
import 'learning_guide_repository.dart';
import 'learning_stage_model.dart';

/// Interactive 3-stage illustrated ATM learning guide with Previous/Next and progress tracking.
class LearningGuideScreen extends StatefulWidget {
  const LearningGuideScreen({super.key});

  @override
  State<LearningGuideScreen> createState() => _LearningGuideScreenState();
}

class _LearningGuideScreenState extends State<LearningGuideScreen> {
  final List<LearningStage> _stages =
      const LearningGuideRepository().getStages();
  int _currentIndex = 0;
  late Set<String> _completedIds;

  @override
  void initState() {
    super.initState();
    final storage = context.read<LocalStorageService?>();
    _completedIds = Set<String>.from(storage?.completedGuides ?? const []);
  }

  LearningStage get _currentStage => _stages[_currentIndex];
  bool get _isFirst => _currentIndex == 0;
  bool get _isLast => _currentIndex == _stages.length - 1;

  Future<void> _toggleStageCompletion(String id) async {
    final wasCompleted = _completedIds.contains(id);
    setState(() {
      if (wasCompleted) {
        _completedIds.remove(id);
      } else {
        _completedIds.add(id);
      }
    });
    final storage = context.read<LocalStorageService?>();
    await storage?.setCompletedGuides(_completedIds.toList());
    if (!wasCompleted && storage != null) {
      await storage.awardLessonPoints(id);
    }
  }

  Future<void> _markCurrentAndAdvance() async {
    if (!_completedIds.contains(_currentStage.id)) {
      await _toggleStageCompletion(_currentStage.id);
    }
    if (!mounted) return;
    if (!_isLast) {
      setState(() => _currentIndex++);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All 3 ATM learning stages completed!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _previous() {
    if (_isFirst) return;
    setState(() => _currentIndex--);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stage = _currentStage;
    final completedCount =
        _stages.where((s) => _completedIds.contains(s.id)).length;
    final isCurrentDone = _completedIds.contains(stage.id);
    final progressValue = (_currentIndex + 1) / _stages.length;

    return Scaffold(
      appBar: AppBar(title: const Text('ATM Step-by-Step Guide')),
      body: ResponsiveContainer(
        maxWidth: 720,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(stage.stageLabel, style: theme.textTheme.labelLarge),
                      const Spacer(),
                      CashoraBadge(
                        label: '$completedCount / ${_stages.length} Completed',
                        backgroundColor: completedCount == _stages.length
                            ? AppColors.success.withValues(alpha: 0.16)
                            : null,
                        foregroundColor: completedCount == _stages.length
                            ? AppColors.success
                            : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progressValue,
                      minHeight: 8,
                      backgroundColor: theme.colorScheme.secondaryContainer,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.tealSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_stages.length, (i) {
                      final active = i == _currentIndex;
                      final done = _completedIds.contains(_stages[i].id);
                      return InkWell(
                        onTap: () => setState(() => _currentIndex = i),
                        borderRadius: BorderRadius.circular(12),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: active ? 28 : 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: done
                                ? AppColors.success
                                : active
                                    ? AppColors.tealSecondary
                                    : theme.colorScheme.outlineVariant,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _StageIllustration(stage: stage),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          stage.title,
                          style: theme.textTheme.headlineSmall,
                        ),
                      ),
                      CashoraBadge(
                        label: isCurrentDone ? 'Completed' : 'In Progress',
                        icon: isCurrentDone
                            ? Icons.check_circle_rounded
                            : Icons.pending_outlined,
                        backgroundColor: isCurrentDone
                            ? AppColors.success.withValues(alpha: 0.16)
                            : AppColors.tealContainer,
                        foregroundColor: isCurrentDone
                            ? AppColors.success
                            : AppColors.navyPrimary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(stage.summary, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 16),
                  CashoraCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: stage.steps.asMap().entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor: AppColors.tealSecondary,
                                child: Text(
                                  '${entry.key + 1}',
                                  style: const TextStyle(
                                    color: AppColors.pureWhite,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  entry.value,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => _toggleStageCompletion(stage.id),
                      icon: Icon(
                        isCurrentDone
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                      ),
                      label: Text(
                        isCurrentDone
                            ? 'Marked as Completed'
                            : 'Mark Stage Complete',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: CashoraButton(
                      label: 'Previous',
                      icon: Icons.chevron_left_rounded,
                      variant: CashoraButtonVariant.outline,
                      onPressed: _isFirst ? null : _previous,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CashoraButton(
                      label: _isLast ? 'Finish Guide' : 'Next',
                      icon: _isLast
                          ? Icons.check_rounded
                          : Icons.chevron_right_rounded,
                      variant: CashoraButtonVariant.secondary,
                      onPressed: _markCurrentAndAdvance,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StageIllustration extends StatelessWidget {
  const _StageIllustration({required this.stage});

  final LearningStage stage;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navyPrimary, AppColors.tealSecondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(
              stage.illustrationIcon,
              size: 46,
              color: AppColors.pureWhite,
            ),
          ),
          Positioned(
            right: 20,
            bottom: 16,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.tealAccent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                stage.accentIcon,
                size: 22,
                color: AppColors.navyPrimary,
              ),
            ),
          ),
          Positioned(
            left: 16,
            top: 14,
            child: CashoraBadge(
              label: 'Step ${stage.stepNumber}',
              backgroundColor: Colors.white24,
              foregroundColor: AppColors.pureWhite,
            ),
          ),
        ],
      ),
    );
  }
}
