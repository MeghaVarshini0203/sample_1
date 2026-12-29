import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';

enum CashoraButtonVariant { primary, secondary, outline, danger }

/// Reusable Material 3 action button supporting Cashora brand variants.
class CashoraButton extends StatelessWidget {
  const CashoraButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = CashoraButtonVariant.primary,
    this.isFullWidth = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final CashoraButtonVariant variant;
  final bool isFullWidth;

  @override
  Widget build(BuildContext context) {
    final content = icon == null
        ? Text(label, overflow: TextOverflow.ellipsis)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18),
              const SizedBox(width: 8),
              Flexible(
                child: Text(label, overflow: TextOverflow.ellipsis),
              ),
            ],
          );

    final Widget button;
    switch (variant) {
      case CashoraButtonVariant.primary:
        button = ElevatedButton(onPressed: onPressed, child: content);
      case CashoraButtonVariant.secondary:
        button = ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.tealSecondary,
            foregroundColor: AppColors.pureWhite,
          ),
          child: content,
        );
      case CashoraButtonVariant.outline:
        button = OutlinedButton(onPressed: onPressed, child: content);
      case CashoraButtonVariant.danger:
        button = ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.danger,
            foregroundColor: AppColors.pureWhite,
          ),
          child: content,
        );
    }

    if (!isFullWidth) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}
