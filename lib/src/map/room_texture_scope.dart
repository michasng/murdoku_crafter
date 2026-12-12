import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

/// Provides the rendered room texture images to the map views below it.
class RoomTextureScope extends InheritedWidget {
  /// Provides [images] to [child].
  const RoomTextureScope({
    super.key,
    required this.images,
    required super.child,
  });

  /// The rendered image of each room texture.
  final Map<RoomTexture, ui.Image> images;

  /// The texture images of the nearest scope, or none without a scope.
  static Map<RoomTexture, ui.Image> imagesOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RoomTextureScope>()?.images ??
      const {};

  @override
  bool updateShouldNotify(RoomTextureScope oldWidget) =>
      images != oldWidget.images;
}
