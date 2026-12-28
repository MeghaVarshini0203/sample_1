import 'package:material_ui/material_ui.dart';

/// Represents a verified Indian banking customer right or redressal rule.
class CustomerRightTopic {
  const CustomerRightTopic({
    required this.id,
    required this.title,
    required this.summary,
    required this.details,
    required this.keyPoints,
    required this.sourceTitle,
    required this.sourceDate,
    required this.sourceUrl,
    required this.icon,
  });

  final String id;
  final String title;
  final String summary;
  final String details;
  final List<String> keyPoints;
  final String sourceTitle;
  final String sourceDate;
  final String sourceUrl;
  final IconData icon;
}
