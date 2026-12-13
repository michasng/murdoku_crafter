import 'package:material_ui/material_ui.dart';

import '../internal/tile_leading.dart';

part 'editor_tool_icon_visual.dart';
part 'editor_tool_picture_visual.dart';

// Single source for the tool panel's tiles and the selection preview.
sealed class EditorToolVisual {
  const EditorToolVisual();

  String get label;

  Widget get tileLeading;

  Widget image(double sizePixels);
}
