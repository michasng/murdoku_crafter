import 'dart:ui' as ui;

import '../domain/index.dart';

/// The image of [texture] in [images], or of the default texture when
/// [texture] is unknown.
ui.Image? roomTextureImage(
  Map<RoomTexture, ui.Image> images,
  RoomTexture texture,
) => images[texture] ?? images[RoomTexture.defaultTexture];
