import 'package:material_ui/material_ui.dart';

/// Represents an emergency ATM scenario and immediate response steps.
class EmergencyScenario {
  const EmergencyScenario({
    required this.id,
    required this.title,
    required this.summary,
    required this.actions,
    required this.icon,
  });

  final String id;
  final String title;
  final String summary;
  final List<String> actions;
  final IconData icon;
}

/// Official Indian emergency helpline or reporting portal contact.
class OfficialHelpline {
  const OfficialHelpline({
    required this.title,
    required this.contactValue,
    required this.description,
    required this.icon,
  });

  final String title;
  final String contactValue;
  final String description;
  final IconData icon;
}
