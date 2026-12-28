import 'package:material_ui/material_ui.dart';

/// Represents a core functional module in Cashora.
class SafetyModule {
  const SafetyModule({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.route,
    required this.icon,
  });

  final String id;
  final String title;
  final String subtitle;
  final String route;
  final IconData icon;
}
