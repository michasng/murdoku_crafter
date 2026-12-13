import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/map/index.dart';

Rect mapRectOf(WidgetTester tester) => tester.getRect(
  find
      .descendant(of: find.byType(MapView), matching: find.byType(CustomPaint))
      .first,
);
