import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'skin_scope.dart';

class StandingSkinPicture extends StatelessWidget {
  const StandingSkinPicture({
    super.key,
    required this.skin,
    required this.heightPixels,
  });

  final Skin skin;

  final double heightPixels;

  @override
  Widget build(BuildContext context) {
    final image = SkinScope.imageOf(context, skin);
    if (image == null) return const SizedBox.shrink();
    return CustomPaint(
      size: Size(heightPixels * image.width / image.height, heightPixels),
      painter: _SkinPainter(image),
    );
  }
}

class _SkinPainter extends CustomPainter {
  const _SkinPainter(this.image);

  final ui.Image image;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawImageRect(
    image,
    Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
    Offset.zero & size,
    Paint()..filterQuality = FilterQuality.none,
  );

  @override
  bool shouldRepaint(_SkinPainter oldDelegate) => image != oldDelegate.image;
}
