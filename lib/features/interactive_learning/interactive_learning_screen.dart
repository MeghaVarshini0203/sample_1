import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/storage/local_storage_service.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/cashora_badge.dart';
import '../../shared/widgets/cashora_button.dart';
import '../../shared/widgets/cashora_card.dart';
import '../../shared/widgets/cashora_hero_header.dart';
import '../../shared/widgets/responsive_layout.dart';
import 'interactive_learning_data.dart';

/// Interactive Learning Lab with simulations, drag-and-drop matching,
/// safe/unsafe sorting, and step-by-step sequence ordering.
class InteractiveLearningScreen extends StatefulWidget {
  const InteractiveLearningScreen({super.key});

  @override
  State<InteractiveLearningScreen> createState() =>
      _InteractiveLearningScreenState();
}

class _InteractiveLearningScreenState extends State<InteractiveLearningScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  // Tab 1: Decision Scenarios
  final Map<String, int> _scenarioSelections = {};

  // Tab 2: Match Fraud to Warning Sign
  String? _selectedFraudId;
  final Set<String> _matchedFraudIds = {};
  String? _matchFeedback;

  // Tab 3: Safe vs Unsafe Sorting
  final Map<String, bool> _practiceAnswers = {};

  // Tab 4: Step Sequence
  late List<SequenceStep> _sequenceOrder;
  bool? _sequenceCorrect;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _sequenceOrder = [
      correctSafetySequence[2],
      correctSafetySequence[0],
      correctSafetySequence[3],
      correctSafetySequence[1],
    ];
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _rewardActivity(String challengeId, int points) async {
    final storage = context.read<LocalStorageService?>();
    if (storage == null) return;
    if (!storage.completedChallenges.contains(challengeId)) {
      await storage.completeChallenge(challengeId);
      await storage.addPoints(points);
      await storage.recordDailyActivity();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Activity completed! +$points safety points earned.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Interactive Learning Lab'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.tealAccent,
          labelColor: AppColors.pureWhite,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Scenarios'),
            Tab(text: 'Match Fraud'),
            Tab(text: 'Safe vs Unsafe'),
            Tab(text: 'Step Order'),
          ],
        ),
      ),
      body: ResponsiveContainer(
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildScenariosTab(theme),
            _buildMatchTab(theme),
            _buildSafeUnsafeTab(theme),
            _buildSequenceTab(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildScenariosTab(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const CashoraHeroHeader(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CashoraBadge(
                label: 'Real-Life Simulations',
                backgroundColor: Colors.white24,
                foregroundColor: AppColors.pureWhite,
              ),
              SizedBox(height: 8),
              Text(
                'ATM Decision-Making Scenarios',
                style: TextStyle(
                  color: AppColors.pureWhite,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Choose the safest response for each real-world ATM problem.',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...interactiveScenarios.map((scenario) {
          final picked = _scenarioSelections[scenario.id];
          final answered = picked != null;
          final isRight = picked == scenario.bestChoiceIndex;

          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: CashoraCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(scenario.title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(scenario.situation, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 12),
                  ...scenario.choices.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final selected = picked == idx;
                    final isBest = idx == scenario.bestChoiceIndex;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          alignment: Alignment.centerLeft,
                          backgroundColor: answered && isBest
                              ? AppColors.success.withValues(alpha: 0.12)
                              : (selected && !isBest
                                  ? AppColors.danger.withValues(alpha: 0.12)
                                  : null),
                          side: BorderSide(
                            color: answered && isBest
                                ? AppColors.success
                                : (selected
                                    ? AppColors.danger
                                    : theme.colorScheme.outlineVariant),
                          ),
                        ),
                        onPressed: () {
                          setState(() {
                            _scenarioSelections[scenario.id] = idx;
                          });
                          if (idx == scenario.bestChoiceIndex) {
                            _rewardActivity('act_${scenario.id}', 15);
                          }
                        },
                        child: Text(entry.value),
                      ),
                    );
                  }),
                  if (answered)
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (isRight ? AppColors.success : AppColors.warning)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        isRight
                            ? scenario.feedback
                            : 'Try the highlighted safest option above.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildMatchTab(ThemeData theme) {
    final allMatched = _matchedFraudIds.length == fraudMatchPairs.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CashoraCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Match Fraud Type to Warning Sign',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  CashoraBadge(
                    label: '${_matchedFraudIds.length}/${fraudMatchPairs.length}',
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Drag a fraud chip onto its matching warning sign (or tap a fraud type, then tap its sign).',
                style: theme.textTheme.bodySmall,
              ),
              if (_matchFeedback != null) ...[
                const SizedBox(height: 8),
                Text(
                  _matchFeedback!,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: _matchFeedback!.startsWith('Matched')
                        ? AppColors.success
                        : AppColors.danger,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: fraudMatchPairs.map((pair) {
            final matched = _matchedFraudIds.contains(pair.id);
            final selected = _selectedFraudId == pair.id;
            final chip = ChoiceChip(
              label: Text(pair.fraudType),
              selected: selected || matched,
              onSelected: matched
                  ? null
                  : (_) => setState(() => _selectedFraudId = pair.id),
            );
            if (matched) return chip;
            return Draggable<String>(
              data: pair.id,
              feedback: Material(
                color: Colors.transparent,
                child: CashoraBadge(
                  label: pair.fraudType,
                  backgroundColor: AppColors.navyPrimary,
                  foregroundColor: AppColors.pureWhite,
                ),
              ),
              child: chip,
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        ...fraudMatchPairs.reversed.map((pair) {
          final matched = _matchedFraudIds.contains(pair.id);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: DragTarget<String>(
              onAcceptWithDetails: (details) =>
                  _handleMatchAttempt(details.data, pair.id),
              builder: (context, candidateData, rejectedData) {
                return CashoraCard(
                  onTap: matched || _selectedFraudId == null
                      ? null
                      : () => _handleMatchAttempt(_selectedFraudId!, pair.id),
                  child: Row(
                    children: [
                      Icon(
                        matched
                            ? Icons.check_circle_rounded
                            : Icons.drag_indicator_rounded,
                        color: matched
                            ? AppColors.success
                            : AppColors.tealSecondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pair.warningSign,
                              style: theme.textTheme.bodyMedium,
                            ),
                            if (matched)
                              Text(
                                'Matched: ${pair.fraudType}',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: AppColors.success,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        }),
        if (allMatched)
          CashoraButton(
            label: 'Reset Matching Activity',
            variant: CashoraButtonVariant.outline,
            onPressed: () => setState(() {
              _matchedFraudIds.clear();
              _selectedFraudId = null;
              _matchFeedback = null;
            }),
          ),
      ],
    );
  }

  void _handleMatchAttempt(String fraudId, String targetId) {
    setState(() {
      if (fraudId == targetId) {
        _matchedFraudIds.add(targetId);
        _selectedFraudId = null;
        _matchFeedback = 'Matched! Great fraud-detection instinct.';
      } else {
        _matchFeedback = 'Not a match — check the warning sign carefully.';
      }
    });
    if (_matchedFraudIds.length == fraudMatchPairs.length) {
      _rewardActivity('act_fraud_match', 20);
    }
  }

  Widget _buildSafeUnsafeTab(ThemeData theme) {
    final correctCount = safetyPracticeItems
        .where((item) => _practiceAnswers[item.id] == item.isSafe)
        .length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CashoraCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Identify Safe vs. Unsafe Practices',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap Safe or Unsafe for each ATM habit.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              CashoraBadge(
                label: '$correctCount / ${safetyPracticeItems.length}',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...safetyPracticeItems.map((item) {
          final picked = _practiceAnswers[item.id];
          final answered = picked != null;
          final isRight = picked == item.isSafe;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: CashoraCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.statement, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() => _practiceAnswers[item.id] = true);
                            if (safetyPracticeItems.every(
                              (e) => _practiceAnswers[e.id] == e.isSafe,
                            )) {
                              _rewardActivity('act_safe_unsafe', 20);
                            }
                          },
                          child: const Text('Safe'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() => _practiceAnswers[item.id] = false);
                            if (safetyPracticeItems.every(
                              (e) => _practiceAnswers[e.id] == e.isSafe,
                            )) {
                              _rewardActivity('act_safe_unsafe', 20);
                            }
                          },
                          child: const Text('Unsafe'),
                        ),
                      ),
                    ],
                  ),
                  if (answered) ...[
                    const SizedBox(height: 8),
                    Text(
                      isRight ? item.explanation : 'Incorrect — ${item.explanation}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isRight ? AppColors.success : AppColors.danger,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSequenceTab(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CashoraCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Order the ATM Safety Sequence',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Use the arrows to arrange the 4 ATM steps from start (1) to finish (4).',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ..._sequenceOrder.asMap().entries.map((entry) {
          final index = entry.key;
          final step = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: CashoraCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.navyPrimary,
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: AppColors.pureWhite,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(step.label, style: theme.textTheme.bodyMedium),
                  ),
                  IconButton(
                    tooltip: 'Move up',
                    icon: const Icon(Icons.arrow_upward_rounded, size: 18),
                    onPressed: index == 0
                        ? null
                        : () {
                            setState(() {
                              final item = _sequenceOrder.removeAt(index);
                              _sequenceOrder.insert(index - 1, item);
                              _sequenceCorrect = null;
                            });
                          },
                  ),
                  IconButton(
                    tooltip: 'Move down',
                    icon: const Icon(Icons.arrow_downward_rounded, size: 18),
                    onPressed: index == _sequenceOrder.length - 1
                        ? null
                        : () {
                            setState(() {
                              final item = _sequenceOrder.removeAt(index);
                              _sequenceOrder.insert(index + 1, item);
                              _sequenceCorrect = null;
                            });
                          },
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 10),
        CashoraButton(
          label: 'Verify Sequence',
          variant: CashoraButtonVariant.secondary,
          isFullWidth: true,
          onPressed: () {
            final isCorrect = _sequenceOrder
                .asMap()
                .entries
                .every((e) => e.value.order == e.key + 1);
            setState(() => _sequenceCorrect = isCorrect);
            if (isCorrect) {
              _rewardActivity('act_sequence', 20);
            }
          },
        ),
        if (_sequenceCorrect != null) ...[
          const SizedBox(height: 12),
          CashoraCard(
            child: Text(
              _sequenceCorrect!
                  ? 'Perfect sequence! Inspect -> Shield PIN -> Collect Card & Cash -> Cancel & Exit.'
                  : 'Almost there — reorder from pre-use inspection to final Cancel & exit.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: _sequenceCorrect! ? AppColors.success : AppColors.danger,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
