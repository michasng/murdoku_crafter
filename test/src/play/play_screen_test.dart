import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/map/index.dart';
import 'package:murdoku_maker/src/play/index.dart';

import '../solver/build_test_puzzle.dart';

const _topLeft = CellPosition(column: 0, row: 0);

final _puzzle = buildTestPuzzle(
  areaRows: ['aaaa', 'aaaa', 'aaaa', 'aaaa'],
  characters: [anton(const InRowClue(row: 1)), bianka(), otto],
);

void main() {
  group('PlayScreen', () {
    late PlaySessionController controller;

    setUp(() => controller = PlaySessionController(puzzle: _puzzle));

    Future<void> showPlayScreen(
      WidgetTester tester, {
      required Size size,
    }) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(home: PlayScreen(controller: controller)),
      );
      await tester.pumpAndSettle();
    }

    Offset centerOf(WidgetTester tester, CellPosition position) {
      final mapRect = tester.getRect(
        find.descendant(
          of: find.byType(MapView),
          matching: find.byType(CustomPaint),
        ),
      );
      final cellSizePixels = mapRect.width / _puzzle.columnCount;
      return mapRect.topLeft +
          Offset(
            (position.column + 0.5) * cellSizePixels,
            (position.row + 0.5) * cellSizePixels,
          );
    }

    group('given a wide window', () {
      const wideSize = Size(1200, 800);

      testWidgets('then each character is listed with name and clue beside '
          'the map', (tester) async {
        await showPlayScreen(tester, size: wideSize);

        expect(find.text('Anton'), findsOneWidget);
        expect(find.text('In Zeile 2'), findsOneWidget);
        expect(find.text('Allein mit dem Mörder'), findsOneWidget);
        expect(find.byType(DraggableScrollableSheet), findsNothing);
        expect(
          tester.getCenter(find.text('Anton')).dx,
          lessThan(tester.getTopLeft(find.byType(MapView)).dx),
        );
      });

      testWidgets('when a cell is long pressed, then the selected character '
          'is placed', (tester) async {
        await showPlayScreen(tester, size: wideSize);

        await tester.longPressAt(centerOf(tester, _topLeft));
        await tester.pump();

        expect(controller.placements, {
          _topLeft: anton(const InRowClue(row: 1)),
        });
      });

      testWidgets('when a cell is clicked secondarily, then the selected '
          'character is placed', (tester) async {
        await showPlayScreen(tester, size: wideSize);
        await tester.tap(find.text('Bianka'));

        await tester.tapAt(
          centerOf(tester, _topLeft),
          buttons: kSecondaryButton,
        );
        await tester.pump();

        expect(controller.placements, {_topLeft: bianka()});
        expect(find.byType(AvatarPicture), findsNWidgets(4));
      });

      testWidgets('when the X tool is selected and a cell tapped, then it is '
          'marked', (tester) async {
        await showPlayScreen(tester, size: wideSize);

        await tester.tap(find.text('X'));
        await tester.tapAt(centerOf(tester, _topLeft));
        await tester.pump();

        expect(controller.exclusionMarks, {_topLeft});
      });
    });

    testWidgets('given a narrow window, then the characters are in a '
        'draggable bottom sheet', (tester) async {
      await showPlayScreen(tester, size: const Size(400, 800));

      expect(
        find.descendant(
          of: find.byType(DraggableScrollableSheet),
          matching: find.text('Anton'),
        ),
        findsOneWidget,
      );
    });
  });
}
