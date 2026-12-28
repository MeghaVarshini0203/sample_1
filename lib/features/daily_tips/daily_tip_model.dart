import 'package:material_ui/material_ui.dart';

/// Categories for Cashora's daily ATM safety tips.
enum TipCategory {
  pinPrivacy('PIN Privacy'),
  cardSecurity('Card Security'),
  fraudPrevention('Fraud Prevention'),
  postTransaction('Post-Transaction');

  const TipCategory(this.label);

  final String label;
}

/// Represents a single actionable daily ATM safety tip.
class DailyTip {
  const DailyTip({
    required this.id,
    required this.title,
    required this.message,
    required this.category,
    required this.dayLabel,
    required this.icon,
  });

  final String id;
  final String title;
  final String message;
  final TipCategory category;
  final String dayLabel;
  final IconData icon;
}
