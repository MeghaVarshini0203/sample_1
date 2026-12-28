import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Shared helper for copying and sharing Cashora tips, lessons, and achievements.
class ShareHelper {
  const ShareHelper._();

  static Future<void> shareText(
    BuildContext context, {
    required String label,
    required String text,
  }) async {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ready to share $label (copied to clipboard).'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
    try {
      await Clipboard.setData(ClipboardData(text: text));
    } catch (_) {}
  }
}
