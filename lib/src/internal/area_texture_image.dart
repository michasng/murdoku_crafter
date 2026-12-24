import 'dart:ui' as ui;

import '../domain/index.dart';

ui.Image? areaTextureImage(
  Map<AreaTexture, ui.Image> images,
  AreaTexture texture,
) => images[texture] ?? images[AreaTexture.defaultTexture];
