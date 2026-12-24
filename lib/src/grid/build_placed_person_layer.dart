import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

typedef BuildPlacedPersonLayer = Widget? Function(
  Person person,
  double cellSizePixels,
);
