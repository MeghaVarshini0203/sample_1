import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_icons.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/storage/local_storage_service.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/utils/share_helper.dart';
import '../../shared/widgets/cashora_badge.dart';
import '../../shared/widgets/cashora_button.dart';
import '../../shared/widgets/cashora_card.dart';
import '../../shared/widgets/cashora_hero_header.dart';
import '../../shared/widgets/responsive_layout.dart';
import '../bookmarks/bookmark_provider.dart';
import 'education_models.dart';
import 'education_repository.dart';

/// Topic-based ATM safety case studies, RBI references, inline revision questions,
/// search, and bookmarking.
class CaseStudiesScreen extends StatefulWidget {
  const CaseStudiesScreen({super.key});

  @override
  State<CaseStudiesScreen> createState() => _CaseStudiesScreenState();
}

class _CaseStudiesScreenState extends State<CaseStudiesScreen> {
  final List<EducationCaseStudy> _allStudies =
      const EducationRepository().getCaseStudies();
  final TextEditingController _searchController = TextEditingController();

  EducationTopic? _selectedTopic;
  String _query = '';
  final Map<String, int> _revisionAnswers = {};
  late Set<String> _bookmarks;
  late Set<String> _completed;

  @override
  void initState() {
    super.initState();
    final storage = context.read<LocalStorageService?>();
    _bookmarks = Set<String>.from(storage?.bookmarks ?? const []);
    _completed = Set<String>.from(storage?.completedGuides ?? const []);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _toggleBookmark(String id) async {
    final provider = context.read<BookmarkProvider?>();
    setState(() {
      if (_bookmarks.contains(id)) {
        _bookmarks.remove(id);
      } else {
        _bookmarks.add(id);
      }
    });
    if (provider != null) {
      await provider.toggle(id);
    } else {
      final storage = context.read<LocalStorageService?>();
      await storage?.setBookmarks(_bookmarks.toList());
    }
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
        _allStudies.where((s) => _completed.contains(s.id)).length;
    final filtered = _allStudies.where((study) {
      final matchesTopic =
          _selectedTopic == null || study.topic == _selectedTopic;
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          study.title.toLowerCase().contains(q) ||
          study.summary.toLowerCase().contains(q) ||
          study.caseStudy.toLowerCase().contains(q) ||
          study.safeTakeaway.toLowerCase().contains(q);
      return matchesTopic && matchesQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Case Studies & Deep Guides')),
      body: ResponsiveContainer(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            CashoraHeroHeader(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.menu_book_rounded, color: AppColors.pureWhite),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Real-World ATM Case Studies',
                          style: TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      CashoraBadge(
                        label: '$completedCount / ${_allStudies.length} Read',
                        backgroundColor: Colors.white24,
                        foregroundColor: AppColors.pureWhite,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Beginner-friendly stories, verified RBI guidance, and quick revision questions.',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  CashoraButton(
                    label: 'Launch Interactive Activities',
                    icon: Icons.extension_outlined,
                    variant: CashoraButtonVariant.secondary,
                    onPressed: () => Navigator.pushNamed(
                      context,
                      AppRoutes.interactiveLearning,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _query = val),
              decoration: const InputDecoration(
                hintText: 'Search case studies (e.g. T+5, accessibility, skimmer)...',
                prefixIcon: Icon(AppIcons.search),
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: _selectedTopic == null,
                    onSelected: (_) => setState(() => _selectedTopic = null),
                  ),
                  const SizedBox(width: 8),
                  ...EducationTopic.values.map(
                    (topic) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(topic.label),
                        selected: _selectedTopic == topic,
                        onSelected: (_) => setState(() {
                          _selectedTopic =
                              _selectedTopic == topic ? null : topic;
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (filtered.isEmpty)
              CashoraCard(
                child: Text(
                  'No case studies match "$_query". Try clearing the filter or search.',
                  style: theme.textTheme.bodyMedium,
                ),
              )
            else
              ...filtered.map(
                (study) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _CaseStudyCard(
                    study: study,
                    theme: theme,
                    selectedOption: _revisionAnswers[study.id],
                    isBookmarked: _bookmarks.contains(study.id),
                    isCompleted: _completed.contains(study.id),
                    onSelectOption: (idx) => setState(() {
                      _revisionAnswers[study.id] = idx;
                    }),
                    onToggleBookmark: () => _toggleBookmark(study.id),
                    onToggleCompleted: () => _toggleCompleted(study.id),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CaseStudyCard extends StatelessWidget {
  const _CaseStudyCard({
    required this.study,
    required this.theme,
    required this.selectedOption,
    required this.isBookmarked,
    required this.isCompleted,
    required this.onSelectOption,
    required this.onToggleBookmark,
    required this.onToggleCompleted,
  });

  final EducationCaseStudy study;
  final ThemeData theme;
  final int? selectedOption;
  final bool isBookmarked;
  final bool isCompleted;
  final ValueChanged<int> onSelectOption;
  final VoidCallback onToggleBookmark;
  final VoidCallback onToggleCompleted;

  @override
  Widget build(BuildContext context) {
    final answered = selectedOption != null;
    final isRight = selectedOption == study.correctOptionIndex;

    return CashoraCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: isCompleted
              ? AppColors.success.withValues(alpha: 0.16)
              : theme.colorScheme.secondaryContainer,
          child: Icon(
            isCompleted ? Icons.check_rounded : study.icon,
            color: isCompleted ? AppColors.success : theme.colorScheme.secondary,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(study.title, style: theme.textTheme.titleSmall),
            ),
            CashoraBadge(label: study.topic.label),
          ],
        ),
        subtitle: Text(study.summary, style: theme.textTheme.bodySmall),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          const Divider(),
          Text(study.caseStudy, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Safe Takeaway: ${study.safeTakeaway}',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Quick Revision: ${study.revisionQuestion}',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          ...study.revisionOptions.asMap().entries.map((entry) {
            final idx = entry.key;
            final isBest = idx == study.correctOptionIndex;
            final isSelected = selectedOption == idx;
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  backgroundColor: answered && isBest
                      ? AppColors.success.withValues(alpha: 0.12)
                      : (isSelected && !isBest
                          ? AppColors.danger.withValues(alpha: 0.12)
                          : null),
                ),
                onPressed: () => onSelectOption(idx),
                child: Text(entry.value),
              ),
            );
          }),
          if (answered)
            Text(
              isRight
                  ? 'Correct! ${study.revisionExplanation}'
                  : 'Review: ${study.revisionExplanation}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: isRight ? AppColors.success : AppColors.danger,
                fontWeight: FontWeight.w600,
              ),
            ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(study.referenceTitle, style: theme.textTheme.labelLarge),
                Text(
                  'Source Date: ${study.referenceDate}',
                  style: theme.textTheme.bodySmall,
                ),
                TextButton.icon(
                  onPressed: () => ShareHelper.shareText(
                    context,
                    label: 'Official RBI Link',
                    text: study.referenceUrl,
                  ),
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  label: const Text('Copy Official Reference Link'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark lesson',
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
