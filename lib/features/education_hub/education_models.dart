import 'package:material_ui/material_ui.dart';

/// Topic categories for Cashora's case studies and topic-based lessons.
enum EducationTopic {
  cardAndPin('Card & PIN'),
  skimming('Skimming'),
  failedTxn('Failed Txn'),
  retainedCard('Retained Card'),
  unauthorized('Unauthorized'),
  accessibility('Accessibility'),
  complaints('Complaints');

  const EducationTopic(this.label);

  final String label;
}

/// Beginner-friendly ATM safety lesson with a real-world case study,
/// official RBI reference, and an inline revision question.
class EducationCaseStudy {
  const EducationCaseStudy({
    required this.id,
    required this.title,
    required this.topic,
    required this.summary,
    required this.caseStudy,
    required this.safeTakeaway,
    required this.referenceTitle,
    required this.referenceDate,
    required this.referenceUrl,
    required this.revisionQuestion,
    required this.revisionOptions,
    required this.correctOptionIndex,
    required this.revisionExplanation,
    required this.icon,
  });

  final String id;
  final String title;
  final EducationTopic topic;
  final String summary;
  final String caseStudy;
  final String safeTakeaway;
  final String referenceTitle;
  final String referenceDate;
  final String referenceUrl;
  final String revisionQuestion;
  final List<String> revisionOptions;
  final int correctOptionIndex;
  final String revisionExplanation;
  final IconData icon;
}
