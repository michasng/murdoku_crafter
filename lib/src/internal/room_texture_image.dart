import 'dart:ui' as ui;

import '../domain/index.dart';

ui.Image? roomTextureImage(
  Map<RoomTexture, ui.Image> images,
  RoomTexture texture,
) => images[texture] ?? images[RoomTexture.defaultTexture];
