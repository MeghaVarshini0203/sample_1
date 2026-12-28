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
import 'fraud_repository.dart';
import 'fraud_topic_model.dart';

/// Defensive ATM Fraud Awareness screen detailing warning signs, prevention, and safe responses.
class FraudAwarenessScreen extends StatefulWidget {
  const FraudAwarenessScreen({super.key});

  @override
  State<FraudAwarenessScreen> createState() => _FraudAwarenessScreenState();
}

class _FraudAwarenessScreenState extends State<FraudAwarenessScreen> {
  final List<FraudTopic> _topics = const FraudRepository().getTopics();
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
        _topics.where((t) => _completed.contains(t.id)).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Fraud Awareness')),
      body: ResponsiveContainer(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.navyPrimary, AppColors.navyContainer],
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
                      const Icon(AppIcons.fraud, color: AppColors.warning),
                      const SizedBox(width: 8),
                      const Text(
                        'ATM Fraud Awareness',
                        style: TextStyle(
                          color: AppColors.pureWhite,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      CashoraBadge(
                        label: '$completedCount / ${_topics.length} Read',
                        backgroundColor: Colors.white24,
                        foregroundColor: AppColors.pureWhite,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Learn warning signs, preventive habits, and safe responses for 7 common ATM threats.',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  CashoraButton(
                    label: 'Open Emergency Guide',
                    icon: AppIcons.emergency,
                    variant: CashoraButtonVariant.danger,
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.emergency),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ..._topics.map(
              (topic) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _FraudTopicCard(
                  topic: topic,
                  theme: theme,
                  isBookmarked: _bookmarks.contains(topic.id),
                  isCompleted: _completed.contains(topic.id),
                  onToggleBookmark: () => _toggleBookmark(topic.id),
                  onToggleCompleted: () => _toggleCompleted(topic.id),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FraudTopicCard extends StatelessWidget {
  const _FraudTopicCard({
    required this.topic,
    required this.theme,
    required this.isBookmarked,
    required this.isCompleted,
    required this.onToggleBookmark,
    required this.onToggleCompleted,
  });

  final FraudTopic topic;
  final ThemeData theme;
  final bool isBookmarked;
  final bool isCompleted;
  final VoidCallback onToggleBookmark;
  final VoidCallback onToggleCompleted;

  @override
  Widget build(BuildContext context) {
    final isHighRisk = topic.riskLevel == 'High Risk';

    return CashoraCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: isCompleted
              ? AppColors.success.withValues(alpha: 0.16)
              : AppColors.warning.withValues(alpha: 0.16),
          child: Icon(
            isCompleted ? Icons.check_rounded : topic.icon,
            color: isCompleted ? AppColors.success : AppColors.warning,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(topic.title, style: theme.textTheme.titleSmall),
            ),
            CashoraBadge(
              label: topic.riskLevel,
              backgroundColor: (isHighRisk ? AppColors.danger : AppColors.warning)
                  .withValues(alpha: 0.14),
              foregroundColor: isHighRisk ? AppColors.danger : AppColors.warning,
            ),
          ],
        ),
        subtitle: Text(topic.summary, style: theme.textTheme.bodySmall),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          const Divider(),
          _BulletSection(
            heading: 'Warning Signs',
            items: topic.warningSigns,
            accentColor: AppColors.danger,
            icon: Icons.report_problem_outlined,
            theme: theme,
          ),
          const SizedBox(height: 10),
          _BulletSection(
            heading: 'Prevention',
            items: topic.prevention,
            accentColor: AppColors.tealSecondary,
            icon: Icons.shield_outlined,
            theme: theme,
          ),
          const SizedBox(height: 10),
          _BulletSection(
            heading: 'Safe Response',
            items: topic.safeResponse,
            accentColor: AppColors.success,
            icon: Icons.verified_user_outlined,
            theme: theme,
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

class _BulletSection extends StatelessWidget {
  const _BulletSection({
    required this.heading,
    required this.items,
    required this.accentColor,
    required this.icon,
    required this.theme,
  });

  final String heading;
  final List<String> items;
  final Color accentColor;
  final IconData icon;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: accentColor),
            const SizedBox(width: 6),
            Text(
              heading,
              style: theme.textTheme.labelLarge?.copyWith(color: accentColor),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('• ', style: TextStyle(color: accentColor)),
                Expanded(child: Text(item, style: theme.textTheme.bodyMedium)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
