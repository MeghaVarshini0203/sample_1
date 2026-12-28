import 'package:material_ui/material_ui.dart';

/// Represents a practical ATM troubleshooting scenario and step-by-step solution.
class AtmProblem {
  const AtmProblem({
    required this.id,
    required this.title,
    required this.summary,
    required this.urgency,
    required this.immediateSteps,
    required this.nextSteps,
    required this.evidenceToKeep,
    required this.icon,
  });

  final String id;
  final String title;
  final String summary;
  final String urgency;
  final List<String> immediateSteps;
  final List<String> nextSteps;
  final List<String> evidenceToKeep;
  final IconData icon;
}
