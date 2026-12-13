import 'package:flutter/widgets.dart';

import '../internal/screen_splash_painter.dart';

class ScreenSplash extends StatelessWidget {
  const ScreenSplash({super.key, required this.opacity});

  final double opacity;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: opacity,
    child: CustomPaint(painter: const ScreenSplashPainter()),
  );
}
