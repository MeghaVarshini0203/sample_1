import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_icons.dart';
import '../../core/storage/local_storage_service.dart';
import '../../core/storage/storage_models.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/cashora_badge.dart';
import '../../shared/widgets/cashora_button.dart';
import '../../shared/widgets/cashora_card.dart';
import '../../shared/widgets/cashora_hero_header.dart';
import '../../shared/widgets/cashora_section_header.dart';
import '../../shared/widgets/responsive_layout.dart';
import 'quiz_models.dart';
import 'quiz_repository.dart';
import 'quiz_results_view.dart';

/// Interactive ATM safety quiz supporting difficulty levels, topic quizzes,
/// daily/timed/random/final assessments, saved questions, search, and retry-incorrect.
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
  final TextEditingController _searchController = TextEditingController();

  QuizDifficulty? _activeDifficulty;
  String? _activeModeLabel;
  List<QuizQuestion> _questions = const [];
  int _questionIndex = 0;
  int? _selectedOption;
  bool _answerSubmitted = false;
  final List<QuizAnswerRecord> _records = [];
  QuizResultSummary? _summary;

  bool _isTimedMode = false;
  int _remainingSeconds = 0;
  int _elapsedSeconds = 0;
  String _attemptKey = '';
  Timer? _timer;
  String _bankQuery = '';
  bool _showSavedOnly = false;

  @override
  void dispose() {
    _timer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _startSession({
    required List<QuizQuestion> questions,
    required QuizDifficulty difficulty,
    String? modeLabel,
    bool timed = false,
  }) {
    _timer?.cancel();
    setState(() {
      _activeDifficulty = difficulty;
      _activeModeLabel = modeLabel;
      _questions = questions;
      _questionIndex = 0;
      _selectedOption = null;
      _answerSubmitted = false;
      _records.clear();
      _summary = null;
      _isTimedMode = timed;
      _elapsedSeconds = 0;
      _remainingSeconds = timed ? questions.length * 25 : 0;
      _attemptKey =
          'quiz_${DateTime.now().microsecondsSinceEpoch}_${questions.length}';
    });

    if (timed) {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        setState(() {
          _elapsedSeconds++;
          if (_remainingSeconds > 0) {
            _remainingSeconds--;
          } else {
            timer.cancel();
            _finishQuiz();
          }
        });
      });
    }
  }

  void _startQuiz(QuizDifficulty difficulty) {
    _startSession(
      questions: _repository.getQuestions(difficulty),
      difficulty: difficulty,
    );
  }

  void _submitAnswer() {
    if (_selectedOption == null || _answerSubmitted) return;
    final current = _questions[_questionIndex];
    final isCorrect = _selectedOption == current.correctIndex;
    final storage = context.read<LocalStorageService?>();
    storage?.recordTopicResult(current.topic.name, isCorrect);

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
    await _finishQuiz();
  }

  Future<void> _finishQuiz() async {
    _timer?.cancel();
    final score = _records.where((r) => r.isCorrect).length;
    final total = _questions.length;
    final percentage = total == 0 ? 0 : ((score / total) * 100).round();

    final summary = QuizResultSummary(
      difficulty: _activeDifficulty ?? QuizDifficulty.beginner,
      records: List<QuizAnswerRecord>.from(_records),
      score: score,
      total: total,
      percentage: percentage,
      modeLabel: _activeModeLabel,
      elapsedSeconds: _isTimedMode ? _elapsedSeconds : null,
    );

    final storage = context.read<LocalStorageService?>();
    if (storage != null) {
      await storage.addQuizResult(
        StoredQuizResult(
          difficulty: _activeModeLabel ?? summary.difficulty.label,
          score: score,
          total: total,
          percentage: percentage,
          completedAtIso: DateTime.now().toIso8601String(),
        ),
      );
      await storage.awardQuizPoints(_attemptKey, score * 10);
    }

    if (!mounted) return;
    if (widget.onQuizFinished != null) {
      widget.onQuizFinished!(summary);
      return;
    }
    setState(() => _summary = summary);
  }

  Future<void> _toggleSaveQuestion(String id) async {
    final storage = context.read<LocalStorageService?>();
    if (storage == null) return;
    final saved = Set<String>.from(storage.savedQuestionIds);
    if (saved.contains(id)) {
      saved.remove(id);
    } else {
      saved.add(id);
    }
    await storage.setSavedQuestionIds(saved.toList());
    if (mounted) setState(() {});
  }

  void _resetToMenu() {
    _timer?.cancel();
    setState(() {
      _activeDifficulty = null;
      _activeModeLabel = null;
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
      final incorrect = _summary!.incorrectQuestions;
      content = QuizResultsView(
        summary: _summary!,
        onRetry: () => _startSession(
          questions: _questions,
          difficulty: _summary!.difficulty,
          modeLabel: _activeModeLabel,
          timed: _isTimedMode,
        ),
        onRetryIncorrect: incorrect.isEmpty
            ? null
            : () => _startSession(
                  questions: incorrect,
                  difficulty: _summary!.difficulty,
                  modeLabel: 'Retry Incorrect Questions',
                ),
        onChangeDifficulty: _resetToMenu,
      );
    } else if (_activeDifficulty == null) {
      content = _buildDifficultySelector(theme, storage);
    } else {
      content = _buildQuestionView(theme, storage);
    }

    final body = ResponsiveContainer(maxWidth: 760, child: content);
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
    final points = storage?.totalPoints ?? 0;
    final streak = storage?.streakDays ?? 0;
    final savedIds = Set<String>.from(storage?.savedQuestionIds ?? const []);
    final weakestTopic =
        _repository.getWeakestTopic(storage?.topicAccuracy ?? const {});
    final history = storage?.quizHistory ?? const [];

    final allQuestions = _repository.getAllQuestions();
    final bankMatches = _showSavedOnly
        ? allQuestions.where((q) => savedIds.contains(q.id)).toList()
        : (_bankQuery.trim().isEmpty
            ? const <QuizQuestion>[]
            : _repository.searchQuestions(_bankQuery));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CashoraHeroHeader(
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
                '${allQuestions.length} Questions  •  $completed Completed  •  $points pts  •  $streak-Day Streak',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const CashoraSectionHeader(
          title: 'Difficulty Levels',
          subtitle: 'Core assessment tracks',
        ),
        const SizedBox(height: 10),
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
                        Text(
                          difficulty.label,
                          style: theme.textTheme.titleMedium,
                        ),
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
        const SizedBox(height: 10),
        const CashoraSectionHeader(
          title: 'Special Quiz Modes',
          subtitle: 'Daily, timed, randomized, and final assessments',
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            CashoraButton(
              label: 'Daily Quiz (5 Qs)',
              icon: Icons.today_outlined,
              variant: CashoraButtonVariant.secondary,
              onPressed: () => _startSession(
                questions: _repository.getDailyQuiz(),
                difficulty: QuizDifficulty.intermediate,
                modeLabel: 'Daily ATM Safety Quiz',
              ),
            ),
            CashoraButton(
              label: 'Timed Quiz (10 Qs)',
              icon: Icons.timer_outlined,
              variant: CashoraButtonVariant.primary,
              onPressed: () => _startSession(
                questions: _repository.getRandomQuiz(count: 10),
                difficulty: QuizDifficulty.intermediate,
                modeLabel: 'Timed Quiz Challenge',
                timed: true,
              ),
            ),
            CashoraButton(
              label: 'Random Revision',
              icon: Icons.shuffle_rounded,
              variant: CashoraButtonVariant.outline,
              onPressed: () => _startSession(
                questions: _repository.getRandomQuiz(count: 10),
                difficulty: QuizDifficulty.intermediate,
                modeLabel: 'Randomized Revision Test',
              ),
            ),
            CashoraButton(
              label: 'Final Assessment (15 Qs)',
              icon: Icons.workspace_premium_outlined,
              variant: CashoraButtonVariant.primary,
              onPressed: () => _startSession(
                questions: _repository.getFinalAssessment(),
                difficulty: QuizDifficulty.advanced,
                modeLabel: 'Final ATM Safety Assessment',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        CashoraCard(
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.warning.withValues(alpha: 0.16),
                child: const Icon(
                  Icons.recommend_outlined,
                  color: AppColors.warning,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recommended Practice: ${weakestTopic.label}',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Strengthen this topic based on your quiz history.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => _startSession(
                  questions: _repository.getQuestionsByTopic(weakestTopic),
                  difficulty: QuizDifficulty.intermediate,
                  modeLabel: '${weakestTopic.label} Quiz',
                ),
                child: const Text('Practice'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const CashoraSectionHeader(
          title: 'Topic-Wise Quizzes',
          subtitle: 'Focus on a specific ATM safety domain',
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: QuizTopic.values
              .map(
                (topic) => ActionChip(
                  label: Text(topic.label),
                  onPressed: () => _startSession(
                    questions: _repository.getQuestionsByTopic(topic),
                    difficulty: QuizDifficulty.intermediate,
                    modeLabel: '${topic.label} Quiz',
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 18),
        CashoraSectionHeader(
          title: 'Question Bank & Saved (${savedIds.length})',
          subtitle: 'Search all ${allQuestions.length} questions or review saved ones',
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _searchController,
          onChanged: (val) => setState(() => _bankQuery = val),
          decoration: InputDecoration(
            hintText: 'Search 100+ questions (e.g. skimmer, T+5, OTP)...',
            prefixIcon: const Icon(AppIcons.search),
            suffixIcon: IconButton(
              tooltip: _showSavedOnly ? 'Show search' : 'Show saved questions',
              icon: Icon(
                _showSavedOnly ? AppIcons.bookmarksFilled : AppIcons.bookmarks,
                color: _showSavedOnly ? AppColors.tealSecondary : null,
              ),
              onPressed: () => setState(() => _showSavedOnly = !_showSavedOnly),
            ),
          ),
        ),
        if (bankMatches.isNotEmpty) ...[
          const SizedBox(height: 10),
          ...bankMatches.take(8).map(
                (q) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: CashoraCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CashoraBadge(label: q.topic.label),
                            const SizedBox(width: 6),
                            CashoraBadge(label: q.type.label),
                            const Spacer(),
                            IconButton(
                              icon: Icon(
                                savedIds.contains(q.id)
                                    ? AppIcons.bookmarksFilled
                                    : AppIcons.bookmarks,
                                color: savedIds.contains(q.id)
                                    ? AppColors.tealSecondary
                                    : null,
                              ),
                              onPressed: () => _toggleSaveQuestion(q.id),
                            ),
                          ],
                        ),
                        Text(q.question, style: theme.textTheme.titleSmall),
                        const SizedBox(height: 4),
                        Text(q.explanation, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
              ),
        ],
        if (history.isNotEmpty) ...[
          const SizedBox(height: 16),
          const CashoraSectionHeader(
            title: 'Recent Quiz History',
            subtitle: 'Your latest completed assessments',
          ),
          const SizedBox(height: 8),
          ...history.take(5).map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: CashoraCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.history_rounded,
                          color: AppColors.tealSecondary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item.difficulty,
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        CashoraBadge(
                          label: '${item.score}/${item.total} (${item.percentage}%)',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        ],
      ],
    );
  }

  Widget _buildQuestionView(
    ThemeData theme,
    LocalStorageService? storage,
  ) {
    final question = _questions[_questionIndex];
    final progress = (_questionIndex + 1) / _questions.length;
    final isLast = _questionIndex == _questions.length - 1;
    final isSaved =
        storage?.savedQuestionIds.contains(question.id) ?? false;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            CashoraBadge(label: _activeModeLabel ?? _activeDifficulty!.label),
            const SizedBox(width: 6),
            if (_isTimedMode)
              CashoraBadge(
                label: '${_remainingSeconds}s',
                icon: Icons.timer_outlined,
                backgroundColor: AppColors.warning.withValues(alpha: 0.16),
                foregroundColor: AppColors.warning,
              ),
            const Spacer(),
            IconButton(
              tooltip: isSaved ? 'Remove saved question' : 'Save question',
              icon: Icon(
                isSaved ? AppIcons.bookmarksFilled : AppIcons.bookmarks,
                color: isSaved ? AppColors.tealSecondary : null,
              ),
              onPressed: () => _toggleSaveQuestion(question.id),
            ),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CashoraBadge(label: question.topic.label),
                  const SizedBox(width: 6),
                  CashoraBadge(label: question.type.label),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                question.question,
                style: theme.textTheme.titleLarge,
              ),
            ],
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
            fillColor =
                theme.colorScheme.secondaryContainer.withValues(alpha: 0.45);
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
                    width:
                        (isSelected || (_answerSubmitted && isCorrectOption))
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
}
