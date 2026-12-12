import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/skin_cutout_source.dart';
import 'skin_scope.dart';

/// The unsmoothed square cutout of the top of [skin], [sizePixels] wide and
/// high.
class SkinPicture extends StatelessWidget {
  /// Creates the picture of [skin].
  const SkinPicture({super.key, required this.skin, required this.sizePixels});

  /// The skin drawn.
  final Skin skin;

  /// The width and height of the picture.
  final double sizePixels;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(sizePixels),
    painter: _SkinCutoutPainter(SkinScope.imageOf(context, skin)),
  );
}

class _SkinCutoutPainter extends CustomPainter {
  const _SkinCutoutPainter(this.image);

  final ui.Image? image;

  @override
  void paint(Canvas canvas, Size size) {
    final image = this.image;
    if (image == null) return;
    canvas.drawImageRect(
      image,
      skinCutoutSource(Size(image.width.toDouble(), image.height.toDouble())),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.none,
    );
  }

  @override
  bool shouldRepaint(_SkinCutoutPainter oldDelegate) =>
      image != oldDelegate.image;
}
