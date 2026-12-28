import 'package:material_ui/material_ui.dart';

/// Categories inside Cashora's offline Reference Library.
enum ReferenceCategory {
  atmSafety('ATM Safety'),
  customerRights('Customer Rights'),
  bankingResources('Official Banking'),
  emergencyReporting('Emergency Links'),
  usefulContacts('Useful Contacts');

  const ReferenceCategory(this.label);

  final String label;
}

/// Structured reference entry with optional copyable link/contact or in-app route.
class ReferenceEntry {
  const ReferenceEntry({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.icon,
    this.resourceValue,
    this.route,
  });

  final String id;
  final String title;
  final String description;
  final ReferenceCategory category;
  final IconData icon;
  final String? resourceValue;
  final String? route;
}
