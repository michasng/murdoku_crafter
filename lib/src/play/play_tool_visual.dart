import 'package:material_ui/material_ui.dart';

import '../internal/tile_leading.dart';

part 'play_tool_icon_visual.dart';
part 'play_tool_picture_visual.dart';

/// The image and label of one play tool — the single source the tool panel's
/// tiles and the selection preview share.
sealed class PlayToolVisual {
  const PlayToolVisual();

  /// The tool's label, e.g. the person's formatted name.
  String get label;

  /// The tool's image as the leading of a tool-panel tile.
  Widget get tileLeading;

  /// The tool's image, square with the given side length in pixels.
  Widget image(double sizePixels);
}
