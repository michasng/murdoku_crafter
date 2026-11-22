import 'dart:ui' as ui;

import 'package:flutter_svg/flutter_svg.dart';

import '../domain/index.dart';

const _textureImageSizePixels = 128;

/// Renders every area texture's SVG asset to a square, tileable image.
Future<Map<AreaTexture, ui.Image>> loadAreaTextureImages() async => {
  for (final texture in AreaTexture.values)
    texture: await _loadTextureImage(texture),
};

Future<ui.Image> _loadTextureImage(AreaTexture texture) async {
  final pictureInfo = await vg.loadPicture(
    SvgAssetLoader('assets/textures/${texture.name}.svg'),
    null,
  );
  final recorder = ui.PictureRecorder();
  final scale = _textureImageSizePixels / pictureInfo.size.width;
  ui.Canvas(recorder)
    ..scale(scale)
    ..drawPicture(pictureInfo.picture);
  pictureInfo.picture.dispose();
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    _textureImageSizePixels,
    _textureImageSizePixels,
  );
  picture.dispose();
  return image;
}
