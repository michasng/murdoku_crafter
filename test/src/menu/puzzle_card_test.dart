import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/menu/index.dart';

import '../create_test_puzzle.dart';

void main() {
  group('PuzzleCard', () {
    late List<bool> selectionChanges;
    late List<PuzzleAction> selectedActions;

    setUp(() {
      selectionChanges = [];
      selectedActions = [];
    });

    Future<void> showCard(
      WidgetTester tester, {
      required Puzzle puzzle,
      bool selected = false,
      bool movable = false,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReorderableListView(
              onReorderItem: (_, _) {},
              children: [
                PuzzleCard(
                  key: ValueKey(puzzle.id),
                  puzzle: puzzle,
                  index: 0,
                  selected: selected,
                  movable: movable,
                  onSelectedChanged: selectionChanges.add,
                  onActionSelected: selectedActions.add,
                ),
              ],
            ),
          ),
        ),
      );
    }

    for (final status in PuzzleStatus.values) {
      testWidgets('enables selection checkbox for $status puzzles', (
        tester,
      ) async {
        await showCard(
          tester,
          puzzle: createTestPuzzle(
            id: '1',
            name: 'Villa',
          ).copyWith(status: status),
        );

        await tester.tap(find.byType(Checkbox));

        expect(selectionChanges, [true]);
      });
    }

    testWidgets('places the drag handle on the left and the checkbox on the '
        'right', (tester) async {
      await showCard(
        tester,
        puzzle: createTestPuzzle(id: '1', name: 'Villa'),
      );

      final dragHandleLeft = tester
          .getTopLeft(find.byIcon(Icons.drag_handle))
          .dx;
      final titleLeft = tester.getTopLeft(find.text('Villa')).dx;
      final checkboxLeft = tester.getTopLeft(find.byType(Checkbox)).dx;

      expect(dragHandleLeft, lessThan(titleLeft));
      expect(titleLeft, lessThan(checkboxLeft));
    });

    testWidgets('forwards movable state to its overflow menu', (tester) async {
      await showCard(
        tester,
        puzzle: createTestPuzzle(id: '1', name: 'Villa'),
        movable: true,
      );

      await tester.tap(find.byTooltip('Weitere Aktionen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Verschieben'));
      await tester.pumpAndSettle();

      expect(selectedActions, [PuzzleAction.move]);
    });
  });
}
