import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

class AreaTextureCatalogScope extends InheritedWidget {
  const AreaTextureCatalogScope({
    super.key,
    required this.textures,
    required super.child,
  });

  final List<AreaTexture> textures;

  static List<AreaTexture> texturesOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<AreaTextureCatalogScope>()
          ?.textures ??
      const [];

  @override
  bool updateShouldNotify(AreaTextureCatalogScope oldWidget) =>
      textures != oldWidget.textures;
}
