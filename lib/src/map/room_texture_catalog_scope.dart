import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

/// Provides the selectable room textures to the pickers below it.
class RoomTextureCatalogScope extends InheritedWidget {
  /// Provides [textures] to [child].
  const RoomTextureCatalogScope({
    super.key,
    required this.textures,
    required super.child,
  });

  /// The available textures in display order.
  final List<RoomTexture> textures;

  /// The textures of the nearest scope, or none without a scope.
  static List<RoomTexture> texturesOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<RoomTextureCatalogScope>()
          ?.textures ??
      const [];

  @override
  bool updateShouldNotify(RoomTextureCatalogScope oldWidget) =>
      textures != oldWidget.textures;
}
