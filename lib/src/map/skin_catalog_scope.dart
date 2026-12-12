import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

/// Provides the selectable skins to the pickers below it.
class SkinCatalogScope extends InheritedWidget {
  /// Provides [skins] to [child].
  const SkinCatalogScope({
    super.key,
    required this.skins,
    required super.child,
  });

  /// The available skins in display order.
  final List<Skin> skins;

  /// The skins of the nearest scope, or none without a scope.
  static List<Skin> skinsOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SkinCatalogScope>()?.skins ??
      const [];

  @override
  bool updateShouldNotify(SkinCatalogScope oldWidget) =>
      skins != oldWidget.skins;
}
