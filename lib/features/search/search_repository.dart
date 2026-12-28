import '../../core/constants/app_icons.dart';
import '../../core/navigation/app_routes.dart';
import '../atm_solutions/atm_solutions_repository.dart';
import '../bookmarks/bookmark_repository.dart';
import '../customer_rights/customer_rights_repository.dart';
import '../education_hub/education_repository.dart';
import '../fraud_awareness/fraud_repository.dart';
import '../safety_basics/safety_guide_repository.dart';
import 'search_model.dart';

/// Builds and queries the unified offline search index across all Cashora modules.
class SearchRepository {
  const SearchRepository();

  static const List<String> suggestions = [
    'PIN',
    'Skimming',
    'Card Retained',
    'T+5',
    '1930',
    'Phishing',
    'Receipt',
    'Cash Not Received',
  ];

  List<SearchEntry> getAllEntries() {
    final entries = <SearchEntry>[];

    for (final topic in const SafetyGuideRepository().getTopics()) {
      entries.add(
        SearchEntry(
          id: topic.id,
          title: topic.title,
          snippet: topic.summary,
          keywords: '${topic.explanation} ${topic.checklist.join(' ')}',
          category: SearchCategory.safetyLesson,
          route: AppRoutes.safety,
          icon: topic.icon,
        ),
      );
    }

    for (final topic in const FraudRepository().getTopics()) {
      entries.add(
        SearchEntry(
          id: topic.id,
          title: topic.title,
          snippet: topic.summary,
          keywords:
              '${topic.warningSigns.join(' ')} ${topic.prevention.join(' ')} ${topic.safeResponse.join(' ')}',
          category: SearchCategory.fraudType,
          route: AppRoutes.fraud,
          icon: topic.icon,
        ),
      );
    }

    for (final right in const CustomerRightsRepository().getTopics()) {
      entries.add(
        SearchEntry(
          id: right.id,
          title: right.title,
          snippet: right.summary,
          keywords: '${right.details} ${right.keyPoints.join(' ')}',
          category: SearchCategory.customerRight,
          route: AppRoutes.rights,
          icon: right.icon,
        ),
      );
    }

    for (final problem in const AtmSolutionsRepository().getProblems()) {
      entries.add(
        SearchEntry(
          id: problem.id,
          title: problem.title,
          snippet: problem.summary,
          keywords:
              '${problem.immediateSteps.join(' ')} ${problem.nextSteps.join(' ')}',
          category: SearchCategory.atmProblem,
          route: AppRoutes.solutions,
          icon: problem.icon,
        ),
      );
    }

    for (final tip in BookmarkRepository.dailySafetyTips) {
      entries.add(
        SearchEntry(
          id: tip.id,
          title: tip.title,
          snippet: tip.text,
          keywords: 'daily tip safety ${tip.text}',
          category: SearchCategory.safetyTip,
          route: AppRoutes.tips,
          icon: AppIcons.tips,
        ),
      );
    }

    for (final study in const EducationRepository().getCaseStudies()) {
      entries.add(
        SearchEntry(
          id: study.id,
          title: study.title,
          snippet: study.summary,
          keywords:
              '${study.caseStudy} ${study.safeTakeaway} ${study.topic.label}',
          category: SearchCategory.safetyLesson,
          route: AppRoutes.caseStudies,
          icon: study.icon,
        ),
      );
    }

    return entries;
  }

  List<SearchEntry> search(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];
    return getAllEntries().where((entry) => entry.matches(trimmed)).toList();
  }
}
