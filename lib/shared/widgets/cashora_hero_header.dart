import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';

/// Premium navy-to-teal gradient hero banner used across Cashora screens.
class CashoraHeroHeader extends StatelessWidget {
  const CashoraHeroHeader({
    super.key,
    required this.child,
    this.gradientColors = const [
      AppColors.navyPrimary,
      AppColors.navyContainer,
      AppColors.tealSecondary,
    ],
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 22,
  });

  final Widget child;
  final List<Color> gradientColors;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: AppColors.navyPrimary.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -24,
            top: -24,
            child: Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.tealAccent.withValues(alpha: 0.14),
              ),
            ),
          ),
          Positioned(
            right: 24,
            bottom: -36,
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}
