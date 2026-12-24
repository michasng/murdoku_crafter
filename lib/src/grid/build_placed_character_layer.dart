import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

typedef BuildPlacedCharacterLayer = Widget? Function(
  Character character,
  double cellSizePixels,
);
