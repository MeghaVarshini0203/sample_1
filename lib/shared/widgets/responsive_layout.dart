import 'package:material_ui/material_ui.dart';

/// Responsive breakpoint helpers and constrained content container for Cashora.
class ResponsiveBreakpoints {
  const ResponsiveBreakpoints._();

  static const double compactMax = 600;
  static const double mediumMax = 900;
  static const double maxContentWidth = 960;

  static int gridColumns(double width) {
    if (width >= mediumMax) return 4;
    if (width >= compactMax) return 3;
    return 2;
  }

  static double horizontalPadding(double width) {
    if (width >= mediumMax) return 28;
    if (width >= compactMax) return 20;
    return 16;
  }
}

/// Centers child content within a maximum readable width on larger screens.
class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = ResponsiveBreakpoints.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
