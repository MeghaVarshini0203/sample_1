import 'package:material_ui/material_ui.dart';

/// Represents a structured educational topic inside Cashora's ATM Safety Basics module.
class SafetyTopic {
  const SafetyTopic({
    required this.id,
    required this.title,
    required this.summary,
    required this.explanation,
    required this.example,
    required this.checklist,
    required this.icon,
  });

  final String id;
  final String title;
  final String summary;
  final String explanation;
  final String example;
  final List<String> checklist;
  final IconData icon;
}
