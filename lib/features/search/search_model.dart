import 'package:material_ui/material_ui.dart';

/// Categories indexed by Cashora's global offline search.
enum SearchCategory {
  safetyLesson('Safety Lessons'),
  fraudType('Fraud Types'),
  customerRight('Customer Rights'),
  atmProblem('ATM Problems & Solutions'),
  safetyTip('Safety Tips');

  const SearchCategory(this.label);

  final String label;
}

/// Searchable index entry across Cashora's offline repositories.
class SearchEntry {
  const SearchEntry({
    required this.id,
    required this.title,
    required this.snippet,
    required this.keywords,
    required this.category,
    required this.route,
    required this.icon,
  });

  final String id;
  final String title;
  final String snippet;
  final String keywords;
  final SearchCategory category;
  final String route;
  final IconData icon;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return false;
    return title.toLowerCase().contains(q) ||
        snippet.toLowerCase().contains(q) ||
        keywords.toLowerCase().contains(q) ||
        category.label.toLowerCase().contains(q);
  }
}
