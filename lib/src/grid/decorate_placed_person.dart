import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

typedef DecoratePlacedPerson = Widget Function(
  Person person,
  double cellSizePixels,
  Widget token,
);
