import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

class SkinCatalogScope extends InheritedWidget {
  const SkinCatalogScope({
    super.key,
    required this.skins,
    required super.child,
  });

  final List<Skin> skins;

  static List<Skin> skinsOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SkinCatalogScope>()?.skins ??
      const [];

  @override
  bool updateShouldNotify(SkinCatalogScope oldWidget) =>
      skins != oldWidget.skins;
}
