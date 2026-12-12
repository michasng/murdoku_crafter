import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

/// Provides the loaded skin images to the pictures below it.
class SkinScope extends InheritedWidget {
  /// Provides [images] to [child].
  const SkinScope({super.key, required this.images, required super.child});

  /// The image of each skin.
  final Map<Skin, ui.Image> images;

  /// The image of [skin] of the nearest scope, or of the default skin when
  /// [skin] is unknown; none without a scope.
  static ui.Image? imageOf(BuildContext context, Skin skin) {
    final images = context
        .dependOnInheritedWidgetOfExactType<SkinScope>()
        ?.images;
    return images?[skin] ?? images?[Skin.defaultSkin];
  }

  @override
  bool updateShouldNotify(SkinScope oldWidget) => images != oldWidget.images;
}
