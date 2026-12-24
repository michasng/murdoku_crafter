import 'package:material_ui/material_ui.dart';

import 'cell_brightness_cache.dart';

class CellBrightnessScope extends InheritedWidget {
  const CellBrightnessScope({
    super.key,
    required this.cache,
    required super.child,
  });

  final CellBrightnessCache cache;

  static CellBrightnessCache? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CellBrightnessScope>()?.cache;

  @override
  bool updateShouldNotify(CellBrightnessScope oldWidget) =>
      cache != oldWidget.cache;
}
