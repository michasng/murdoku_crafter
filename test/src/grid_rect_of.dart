import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/grid/index.dart';

Rect gridRectOf(WidgetTester tester) => tester.getRect(
  find
      .descendant(
        of: find.byType(PuzzleGridView),
        matching: find.byType(CustomPaint),
      )
      .first,
);
