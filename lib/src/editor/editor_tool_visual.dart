import 'package:material_ui/material_ui.dart';

import '../internal/tile_leading.dart';

part 'editor_tool_icon_visual.dart';
part 'editor_tool_picture_visual.dart';

/// The image and label of one editor tool — the single source the tool
/// panel's tiles and the selection preview share.
sealed class EditorToolVisual {
  const EditorToolVisual();

  /// The tool's label, e.g. the room's name or the person's formatted name.
  String get label;

  /// The tool's image as the leading of a tool-panel tile.
  Widget get tileLeading;

  /// The tool's image, square with the given side length in pixels.
  Widget image(double sizePixels);
}
