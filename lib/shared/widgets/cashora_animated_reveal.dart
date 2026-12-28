import 'package:material_ui/material_ui.dart';

/// Smooth entrance animation that automatically respects reduced-motion settings.
class CashoraAnimatedReveal extends StatelessWidget {
  const CashoraAnimatedReveal({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 280),
  });

  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return child;
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, widgetChild) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - value)),
            child: widgetChild,
          ),
        );
      },
      child: child,
    );
  }
}
