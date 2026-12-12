import 'package:flutter/widgets.dart';

import '../internal/screen_splash_painter.dart';

/// The flat vector blood splatter that briefly covers the whole play
/// screen when the ironSword hits, at [opacity] between 0 and 1.
class ScreenSplash extends StatelessWidget {
  /// Creates the splatter covering its slot at [opacity].
  const ScreenSplash({super.key, required this.opacity});

  /// How opaque the splatter is, between fully transparent and fully
  /// opaque.
  final double opacity;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: opacity,
    child: CustomPaint(painter: const ScreenSplashPainter()),
  );
}
