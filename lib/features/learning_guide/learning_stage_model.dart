import 'package:material_ui/material_ui.dart';

/// Represents one stage in Cashora's illustrated 3-step ATM learning guide.
class LearningStage {
  const LearningStage({
    required this.id,
    required this.stepNumber,
    required this.stageLabel,
    required this.title,
    required this.summary,
    required this.steps,
    required this.illustrationIcon,
    required this.accentIcon,
  });

  final String id;
  final int stepNumber;
  final String stageLabel;
  final String title;
  final String summary;
  final List<String> steps;
  final IconData illustrationIcon;
  final IconData accentIcon;
}
