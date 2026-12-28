import 'package:material_ui/material_ui.dart';

/// Defensive ATM fraud education topic detailing signs, prevention, and safe actions.
class FraudTopic {
  const FraudTopic({
    required this.id,
    required this.title,
    required this.summary,
    required this.riskLevel,
    required this.warningSigns,
    required this.prevention,
    required this.safeResponse,
    required this.icon,
  });

  final String id;
  final String title;
  final String summary;
  final String riskLevel;
  final List<String> warningSigns;
  final List<String> prevention;
  final List<String> safeResponse;
  final IconData icon;
}
