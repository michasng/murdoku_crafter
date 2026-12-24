import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

class SkinScope extends InheritedWidget {
  const SkinScope({super.key, required this.images, required super.child});

  final Map<Skin, ui.Image> images;

  static ui.Image? imageOf(BuildContext context, Skin skin) {
    final images = context
        .dependOnInheritedWidgetOfExactType<SkinScope>()
        ?.images;
    return images?[skin] ?? images?[Skin.defaultSkin];
  }

  @override
  bool updateShouldNotify(SkinScope oldWidget) => images != oldWidget.images;
}
