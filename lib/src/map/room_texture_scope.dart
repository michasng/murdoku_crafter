import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

class RoomTextureScope extends InheritedWidget {
  const RoomTextureScope({
    super.key,
    required this.images,
    required super.child,
  });

  final Map<RoomTexture, ui.Image> images;

  static Map<RoomTexture, ui.Image> imagesOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RoomTextureScope>()?.images ??
      const {};

  @override
  bool updateShouldNotify(RoomTextureScope oldWidget) =>
      images != oldWidget.images;
}
