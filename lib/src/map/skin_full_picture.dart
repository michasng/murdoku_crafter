import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'skin_scope.dart';

class SkinFullPicture extends StatelessWidget {
  const SkinFullPicture({
    super.key,
    required this.skin,
    required this.heightPixels,
  });

  final Skin skin;

  final double heightPixels;

  @override
  Widget build(BuildContext context) {
    final image = SkinScope.imageOf(context, skin);
    if (image == null) return SizedBox(height: heightPixels);
    return CustomPaint(
      size: Size(heightPixels * image.width / image.height, heightPixels),
      painter: _SkinFullPainter(image),
    );
  }
}

class _SkinFullPainter extends CustomPainter {
  const _SkinFullPainter(this.image);

  final ui.Image image;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawImageRect(
      image,
      Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.none,
    );
  }

  @override
  bool shouldRepaint(_SkinFullPainter oldDelegate) =>
      image != oldDelegate.image;
}
