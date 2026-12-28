import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_icons.dart';
import '../../core/storage/local_storage_service.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/cashora_badge.dart';
import '../../shared/widgets/cashora_card.dart';
import '../../shared/widgets/responsive_layout.dart';
import 'customer_right_model.dart';
import 'customer_rights_repository.dart';

/// Displays verified Indian banking customer rights, RBI rules, and official references.
class CustomerRightsScreen extends StatefulWidget {
  const CustomerRightsScreen({super.key});

  @override
  State<CustomerRightsScreen> createState() => _CustomerRightsScreenState();
}

class _CustomerRightsScreenState extends State<CustomerRightsScreen> {
  final List<CustomerRightTopic> _topics =
      const CustomerRightsRepository().getTopics();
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

  Future<void> _copyReferenceUrl(String url) async {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Official reference link copied: $url'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
    try {
      await Clipboard.setData(ClipboardData(text: url));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final completedCount =
        _topics.where((t) => _completed.contains(t.id)).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Customer Rights')),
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
                      const Icon(AppIcons.rights, color: AppColors.pureWhite),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Customer Rights (India)',
                          style: TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      CashoraBadge(
                        label: '$completedCount / ${_topics.length} Read',
                        backgroundColor: Colors.white24,
                        foregroundColor: AppColors.pureWhite,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Verified RBI banking guidance on failed ATM debits, unauthorized transactions, receipts, and grievance redressal.',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ..._topics.map(
              (topic) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _CustomerRightCard(
                  topic: topic,
                  theme: theme,
                  isBookmarked: _bookmarks.contains(topic.id),
                  isCompleted: _completed.contains(topic.id),
                  onToggleBookmark: () => _toggleBookmark(topic.id),
                  onToggleCompleted: () => _toggleCompleted(topic.id),
                  onCopyUrl: () => _copyReferenceUrl(topic.sourceUrl),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomerRightCard extends StatelessWidget {
  const _CustomerRightCard({
    required this.topic,
    required this.theme,
    required this.isBookmarked,
    required this.isCompleted,
    required this.onToggleBookmark,
    required this.onToggleCompleted,
    required this.onCopyUrl,
  });

  final CustomerRightTopic topic;
  final ThemeData theme;
  final bool isBookmarked;
  final bool isCompleted;
  final VoidCallback onToggleBookmark;
  final VoidCallback onToggleCompleted;
  final VoidCallback onCopyUrl;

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
          Text(topic.details, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 10),
          ...topic.keyPoints.map(
            (point) => Padding(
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
                  Expanded(
                    child: Text(point, style: theme.textTheme.bodyMedium),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.tealSecondary.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  topic.sourceTitle,
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 2),
                Text(
                  'Source Date: ${topic.sourceDate}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  topic.sourceUrl,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.tealSecondary,
                    decoration: TextDecoration.underline,
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: onCopyUrl,
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  label: const Text('Copy Official Reference Link'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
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
