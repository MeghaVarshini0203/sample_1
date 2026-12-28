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
import 'safety_guide_model.dart';
import 'safety_guide_repository.dart';

/// Detailed ATM Safety Basics module covering 6 essential safety topics.
class AtmSafetyScreen extends StatefulWidget {
  const AtmSafetyScreen({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  State<AtmSafetyScreen> createState() => _AtmSafetyScreenState();
}

class _AtmSafetyScreenState extends State<AtmSafetyScreen> {
  final List<SafetyTopic> _topics = const SafetyGuideRepository().getTopics();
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
    final completedInModule =
        _topics.where((t) => _completed.contains(t.id)).length;

    final body = ResponsiveContainer(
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
                    const Icon(AppIcons.safety, color: AppColors.pureWhite),
                    const SizedBox(width: 8),
                    const Text(
                      'ATM Safety Basics',
                      style: TextStyle(
                        color: AppColors.pureWhite,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    CashoraBadge(
                      label: '$completedInModule / ${_topics.length} Read',
                      backgroundColor: Colors.white24,
                      foregroundColor: AppColors.pureWhite,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Simple explanations, real-world examples, and practical checklists for every ATM visit.',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 12),
                CashoraButton(
                  label: 'Launch 3-Step Illustrated Guide',
                  icon: Icons.play_circle_outline_rounded,
                  variant: CashoraButtonVariant.secondary,
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.learningGuide),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ..._topics.map(
            (topic) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _SafetyTopicCard(
                topic: topic,
                isBookmarked: _bookmarks.contains(topic.id),
                isCompleted: _completed.contains(topic.id),
                onToggleBookmark: () => _toggleBookmark(topic.id),
                onToggleCompleted: () => _toggleCompleted(topic.id),
                theme: theme,
              ),
            ),
          ),
        ],
      ),
    );

    if (!widget.showAppBar) return body;

    return Scaffold(
      appBar: AppBar(title: const Text('ATM Safety Basics')),
      body: body,
    );
  }
}

class _SafetyTopicCard extends StatelessWidget {
  const _SafetyTopicCard({
    required this.topic,
    required this.isBookmarked,
    required this.isCompleted,
    required this.onToggleBookmark,
    required this.onToggleCompleted,
    required this.theme,
  });

  final SafetyTopic topic;
  final bool isBookmarked;
  final bool isCompleted;
  final VoidCallback onToggleBookmark;
  final VoidCallback onToggleCompleted;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return CashoraCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: isCompleted
              ? AppColors.success.withValues(alpha: 0.16)
              : theme.colorScheme.secondaryContainer,
          child: Icon(
            isCompleted ? Icons.check_rounded : topic.icon,
            color: isCompleted ? AppColors.success : theme.colorScheme.secondary,
          ),
        ),
        title: Text(topic.title, style: theme.textTheme.titleSmall),
        subtitle: Text(topic.summary, style: theme.textTheme.bodySmall),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          const Divider(),
          const SizedBox(height: 6),
          Text(topic.explanation, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.tealSecondary.withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              topic.example,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          const SizedBox(height: 12),
          ...topic.checklist.map(
            (item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 18,
                    color: AppColors.tealSecondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(item, style: theme.textTheme.bodyMedium)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark topic',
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
