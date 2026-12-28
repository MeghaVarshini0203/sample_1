import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';

/// Custom Cashora brand emblem combining a shield and ATM card motif.
class CashoraLogo extends StatelessWidget {
  const CashoraLogo({super.key, this.size = 84});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.tealAccent, AppColors.tealSecondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: AppColors.tealAccent.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.shield_rounded,
            size: size * 0.62,
            color: AppColors.pureWhite,
          ),
          Icon(
            Icons.credit_card_rounded,
            size: size * 0.26,
            color: AppColors.navyPrimary,
          ),
        ],
      ),
    );
  }
}

/// ATM safety shield illustration depicting a protected ATM terminal.
class AtmSafetyShieldIllustration extends StatelessWidget {
  const AtmSafetyShieldIllustration({super.key, this.width = 180});

  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: width * 0.72,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: width * 0.78,
            height: width * 0.56,
            decoration: BoxDecoration(
              color: AppColors.navyContainer,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.tealAccent.withValues(alpha: 0.45),
                width: 1.5,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.tealAccent.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 16,
                      color: AppColors.tealAccent,
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _keypadPreview(),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.tealSecondary.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.verified_user_rounded,
                        size: 24,
                        color: AppColors.tealAccent,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            right: 4,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.tealAccent,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.navyPrimary, width: 2.5),
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 18,
                color: AppColors.navyPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _keypadPreview() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        2,
        (_) => Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            children: List.generate(
              3,
              (_) => Container(
                width: 8,
                height: 6,
                margin: const EdgeInsets.only(right: 4),
                decoration: BoxDecoration(
                  color: Colors.white38,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
