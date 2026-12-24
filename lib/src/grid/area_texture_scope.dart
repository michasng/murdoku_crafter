import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

class AreaTextureScope extends InheritedWidget {
  const AreaTextureScope({
    super.key,
    required this.images,
    required super.child,
  });

  final Map<AreaTexture, ui.Image> images;

  static Map<AreaTexture, ui.Image> imagesOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AreaTextureScope>()?.images ??
      const {};

  @override
  bool updateShouldNotify(AreaTextureScope oldWidget) =>
      images != oldWidget.images;
}
