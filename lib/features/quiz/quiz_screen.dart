import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_icons.dart';
import '../../core/storage/local_storage_service.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/cashora_badge.dart';
import '../../shared/widgets/cashora_button.dart';
import '../../shared/widgets/cashora_card.dart';
import '../../shared/widgets/responsive_layout.dart';
import 'quiz_models.dart';
import 'quiz_repository.dart';

/// Interactive ATM safety quiz supporting Beginner, Intermediate, and Advanced levels.
class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    this.showAppBar = true,
    this.onQuizFinished,
  });

  final bool showAppBar;
  final ValueChanged<QuizResultSummary>? onQuizFinished;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final QuizRepository _repository = const QuizRepository();

  QuizDifficulty? _activeDifficulty;
  List<QuizQuestion> _questions = const [];
  int _questionIndex = 0;
  int? _selectedOption;
  bool _answerSubmitted = false;
  final List<QuizAnswerRecord> _records = [];
  QuizResultSummary? _summary;

  void _startQuiz(QuizDifficulty difficulty) {
    setState(() {
      _activeDifficulty = difficulty;
      _questions = _repository.getQuestions(difficulty);
      _questionIndex = 0;
      _selectedOption = null;
      _answerSubmitted = false;
      _records.clear();
      _summary = null;
    });
  }

  void _submitAnswer() {
    if (_selectedOption == null || _answerSubmitted) return;
    final current = _questions[_questionIndex];
    setState(() {
      _answerSubmitted = true;
      _records.add(
        QuizAnswerRecord(question: current, selectedIndex: _selectedOption!),
      );
    });
  }

  Future<void> _nextOrFinish() async {
    if (_questionIndex < _questions.length - 1) {
      setState(() {
        _questionIndex++;
        _selectedOption = null;
        _answerSubmitted = false;
      });
      return;
    }

    final score = _records.where((r) => r.isCorrect).length;
    final total = _questions.length;
    final percentage = total == 0 ? 0 : ((score / total) * 100).round();

    final summary = QuizResultSummary(
      difficulty: _activeDifficulty!,
      records: List<QuizAnswerRecord>.from(_records),
      score: score,
      total: total,
      percentage: percentage,
    );

    final storage = context.read<LocalStorageService?>();
    if (storage != null) {
      await storage.setQuizzesCompleted(storage.quizzesCompleted + 1);
      if (percentage > storage.bestQuizScore) {
        await storage.setBestQuizScore(percentage);
      }
    }

    if (!mounted) return;
    if (widget.onQuizFinished != null) {
      widget.onQuizFinished!(summary);
      return;
    }
    setState(() => _summary = summary);
  }

  void _resetToMenu() {
    setState(() {
      _activeDifficulty = null;
      _summary = null;
      _records.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final storage = context.watch<LocalStorageService?>();

    Widget content;
    if (_summary != null) {
      content = _buildQuickSummary(theme, _summary!);
    } else if (_activeDifficulty == null) {
      content = _buildDifficultySelector(theme, storage);
    } else {
      content = _buildQuestionView(theme);
    }

    final body = ResponsiveContainer(maxWidth: 720, child: content);
    if (!widget.showAppBar) return body;

    return Scaffold(
      appBar: AppBar(title: const Text('ATM Safety Quiz')),
      body: body,
    );
  }

  Widget _buildDifficultySelector(
    ThemeData theme,
    LocalStorageService? storage,
  ) {
    final completed = storage?.quizzesCompleted ?? 0;
    final bestScore = storage?.bestQuizScore ?? 0;

    return ListView(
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
                  const Icon(AppIcons.quiz, color: AppColors.pureWhite),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'ATM Safety Quiz',
                      style: TextStyle(
                        color: AppColors.pureWhite,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  CashoraBadge(
                    label: 'Best: $bestScore%',
                    backgroundColor: Colors.white24,
                    foregroundColor: AppColors.pureWhite,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Choose a difficulty level below. Quizzes completed: $completed',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...QuizDifficulty.values.map((difficulty) {
          final count = _repository.getQuestions(difficulty).length;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: CashoraCard(
              onTap: () => _startQuiz(difficulty),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: theme.colorScheme.secondaryContainer,
                    child: Icon(
                      AppIcons.quiz,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(difficulty.label, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          difficulty.description,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  CashoraBadge(label: '$count Qs'),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildQuestionView(ThemeData theme) {
    final question = _questions[_questionIndex];
    final progress = (_questionIndex + 1) / _questions.length;
    final isLast = _questionIndex == _questions.length - 1;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            CashoraBadge(label: _activeDifficulty!.label),
            const Spacer(),
            Text(
              'Question ${_questionIndex + 1} of ${_questions.length}',
              style: theme.textTheme.labelLarge,
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: theme.colorScheme.secondaryContainer,
            valueColor: const AlwaysStoppedAnimation<Color>(
              AppColors.tealSecondary,
            ),
          ),
        ),
        const SizedBox(height: 16),
        CashoraCard(
          child: Text(
            question.question,
            style: theme.textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 14),
        ...question.options.asMap().entries.map((entry) {
          final index = entry.key;
          final option = entry.value;
          final isSelected = _selectedOption == index;
          final isCorrectOption = index == question.correctIndex;

          Color? borderColor;
          Color? fillColor;
          if (_answerSubmitted) {
            if (isCorrectOption) {
              borderColor = AppColors.success;
              fillColor = AppColors.success.withValues(alpha: 0.12);
            } else if (isSelected) {
              borderColor = AppColors.danger;
              fillColor = AppColors.danger.withValues(alpha: 0.12);
            }
          } else if (isSelected) {
            borderColor = AppColors.tealSecondary;
            fillColor = theme.colorScheme.secondaryContainer.withValues(alpha: 0.45);
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _answerSubmitted
                  ? null
                  : () => setState(() => _selectedOption = index),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: fillColor ?? theme.cardTheme.color,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: borderColor ?? theme.colorScheme.outlineVariant,
                    width: (isSelected || (_answerSubmitted && isCorrectOption))
                        ? 1.8
                        : 1,
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: isSelected
                          ? AppColors.tealSecondary
                          : theme.colorScheme.secondaryContainer,
                      child: Text(
                        String.fromCharCode(65 + index),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? AppColors.pureWhite
                              : theme.colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(option, style: theme.textTheme.bodyLarge),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
        if (_answerSubmitted) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: (_selectedOption == question.correctIndex
                      ? AppColors.success
                      : AppColors.warning)
                  .withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _selectedOption == question.correctIndex
                    ? AppColors.success
                    : AppColors.warning,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _selectedOption == question.correctIndex
                      ? 'Correct!'
                      : 'Incorrect — Review Explanation',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: _selectedOption == question.correctIndex
                        ? AppColors.success
                        : AppColors.danger,
                  ),
                ),
                const SizedBox(height: 4),
                Text(question.explanation, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        if (!_answerSubmitted)
          CashoraButton(
            label: 'Submit Answer',
            isFullWidth: true,
            onPressed: _selectedOption == null ? null : _submitAnswer,
          )
        else
          CashoraButton(
            label: isLast ? 'Finish Quiz' : 'Next Question',
            variant: CashoraButtonVariant.secondary,
            isFullWidth: true,
            onPressed: _nextOrFinish,
          ),
      ],
    );
  }

  Widget _buildQuickSummary(ThemeData theme, QuizResultSummary summary) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CashoraCard(
          child: Column(
            children: [
              const Icon(
                Icons.emoji_events_rounded,
                size: 48,
                color: AppColors.tealSecondary,
              ),
              const SizedBox(height: 12),
              Text(
                '${summary.difficulty.label} Quiz Complete',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                '${summary.score} / ${summary.total} (${summary.percentage}%)',
                style: theme.textTheme.displaySmall?.copyWith(
                  color: AppColors.tealSecondary,
                ),
              ),
              const SizedBox(height: 16),
              CashoraButton(
                label: 'Retry Quiz',
                variant: CashoraButtonVariant.secondary,
                isFullWidth: true,
                onPressed: () => _startQuiz(summary.difficulty),
              ),
              const SizedBox(height: 10),
              CashoraButton(
                label: 'Choose Difficulty',
                variant: CashoraButtonVariant.outline,
                isFullWidth: true,
                onPressed: _resetToMenu,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
