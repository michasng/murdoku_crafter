import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

/// Wraps the [token] of a [character] placed on a cell of [cellSizePixels],
/// e.g. to highlight or animate it.
typedef DecoratePlacedCharacter = Widget Function(
  Character character,
  double cellSizePixels,
  Widget token,
);
