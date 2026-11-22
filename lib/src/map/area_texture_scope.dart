import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

/// Provides the rendered area texture images to the map views below it.
class AreaTextureScope extends InheritedWidget {
  /// Provides [images] to [child].
  const AreaTextureScope({
    super.key,
    required this.images,
    required super.child,
  });

  /// The rendered image of each area texture.
  final Map<AreaTexture, ui.Image> images;

  /// The texture images of the nearest scope, or none without a scope.
  static Map<AreaTexture, ui.Image> imagesOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AreaTextureScope>()?.images ??
      const {};

  @override
  bool updateShouldNotify(AreaTextureScope oldWidget) =>
      images != oldWidget.images;
}
