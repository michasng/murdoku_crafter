import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'skin_scope.dart';

/// The unsmoothed whole image of [skin], [heightPixels] high.
class SkinFullPicture extends StatelessWidget {
  /// Creates the picture of [skin].
  const SkinFullPicture({
    super.key,
    required this.skin,
    required this.heightPixels,
  });

  /// The skin drawn.
  final Skin skin;

  /// The height of the picture; its width follows the image's proportions.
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
