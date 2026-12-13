import 'package:material_ui/material_ui.dart';

import '../internal/tile_leading.dart';

part 'play_tool_icon_visual.dart';
part 'play_tool_picture_visual.dart';

sealed class PlayToolVisual {
  const PlayToolVisual();

  String get label;

  Widget get tileLeading;

  Widget image(double sizePixels);
}
