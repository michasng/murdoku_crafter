import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

typedef DecoratePlacedCharacter = Widget Function(
  Character character,
  double cellSizePixels,
  Widget token,
);
