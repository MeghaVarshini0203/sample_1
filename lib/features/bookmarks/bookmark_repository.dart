import '../../core/constants/app_icons.dart';
import '../../core/navigation/app_routes.dart';
import '../atm_solutions/atm_solutions_repository.dart';
import '../customer_rights/customer_rights_repository.dart';
import '../education_hub/education_repository.dart';
import '../fraud_awareness/fraud_repository.dart';
import '../safety_basics/safety_guide_repository.dart';
import 'bookmark_model.dart';

/// Aggregates all bookmarkable lessons, safety tips, and customer rights items.
class BookmarkRepository {
  const BookmarkRepository();

  static const List<({String id, String title, String text})> dailySafetyTips = [
    (
      id: 'tip_slot_check',
      title: 'Inspect the Card Slot',
      text:
          'Always tug gently on the card reader slot before inserting your card to detect loose skimmers.',
    ),
    (
      id: 'tip_shield_pin',
      title: 'Shield Your PIN',
      text:
          'Shield the ATM keypad with your free hand every time you enter your PIN, even when alone.',
    ),
    (
      id: 'tip_no_strangers',
      title: 'Decline Stranger Help',
      text:
          'Never accept assistance from strangers inside an ATM booth or share your PIN or OTP.',
    ),
    (
      id: 'tip_sms_alerts',
      title: 'Enable Instant Alerts',
      text:
          'Enable instant SMS and banking app alerts so unauthorized withdrawals are caught immediately.',
    ),
  ];

  List<BookmarkItem> getAllCatalogItems() {
    final items = <BookmarkItem>[];

    for (final topic in const SafetyGuideRepository().getTopics()) {
      items.add(
        BookmarkItem(
          id: topic.id,
          title: topic.title,
          summary: topic.summary,
          category: BookmarkCategory.lesson,
          route: AppRoutes.safety,
          icon: topic.icon,
        ),
      );
    }

    for (final topic in const FraudRepository().getTopics()) {
      items.add(
        BookmarkItem(
          id: topic.id,
          title: topic.title,
          summary: topic.summary,
          category: BookmarkCategory.lesson,
          route: AppRoutes.fraud,
          icon: topic.icon,
        ),
      );
    }

    for (final problem in const AtmSolutionsRepository().getProblems()) {
      items.add(
        BookmarkItem(
          id: problem.id,
          title: problem.title,
          summary: problem.summary,
          category: BookmarkCategory.lesson,
          route: AppRoutes.solutions,
          icon: problem.icon,
        ),
      );
    }

    for (final right in const CustomerRightsRepository().getTopics()) {
      items.add(
        BookmarkItem(
          id: right.id,
          title: right.title,
          summary: right.summary,
          category: BookmarkCategory.customerRight,
          route: AppRoutes.rights,
          icon: right.icon,
        ),
      );
    }

    for (final tip in dailySafetyTips) {
      items.add(
        BookmarkItem(
          id: tip.id,
          title: tip.title,
          summary: tip.text,
          category: BookmarkCategory.safetyTip,
          route: AppRoutes.tips,
          icon: AppIcons.tips,
        ),
      );
    }

    for (final study in const EducationRepository().getCaseStudies()) {
      items.add(
        BookmarkItem(
          id: study.id,
          title: study.title,
          summary: study.summary,
          category: BookmarkCategory.lesson,
          route: AppRoutes.caseStudies,
          icon: study.icon,
        ),
      );
    }

    return items;
  }

  List<BookmarkItem> getSavedItems(Set<String> savedIds) {
    return getAllCatalogItems()
        .where((item) => savedIds.contains(item.id))
        .toList();
  }
}
