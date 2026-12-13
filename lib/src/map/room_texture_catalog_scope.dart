import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

class RoomTextureCatalogScope extends InheritedWidget {
  const RoomTextureCatalogScope({
    super.key,
    required this.textures,
    required super.child,
  });

  final List<RoomTexture> textures;

  static List<RoomTexture> texturesOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<RoomTextureCatalogScope>()
          ?.textures ??
      const [];

  @override
  bool updateShouldNotify(RoomTextureCatalogScope oldWidget) =>
      textures != oldWidget.textures;
}
