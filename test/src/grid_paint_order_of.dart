import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/grid/index.dart';

int gridPaintOrderOf(WidgetTester tester, Finder finder) {
  final target = tester.renderObject(finder);
  var index = 0;
  int? found;
  void visit(RenderObject object) {
    if (found != null) return;
    if (identical(object, target)) {
      found = index;
      return;
    }
    index++;
    object.visitChildren(visit);
  }

  visit(tester.renderObject(find.byType(PuzzleGridView)));
  return switch (found) {
    final result? => result,
    null => throw StateError(
      'Target render object was not found in PuzzleGridView.',
    ),
  };
}
