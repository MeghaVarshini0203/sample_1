import 'package:material_ui/material_ui.dart';

/// Category of a bookmarked Cashora item.
enum BookmarkCategory {
  lesson('Lessons'),
  safetyTip('Safety Tips'),
  customerRight('Customer Rights');

  const BookmarkCategory(this.label);

  final String label;
}

/// Unified bookmarkable item resolved from Cashora's local repositories.
class BookmarkItem {
  const BookmarkItem({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.route,
    required this.icon,
  });

  final String id;
  final String title;
  final String summary;
  final BookmarkCategory category;
  final String route;
  final IconData icon;
}
