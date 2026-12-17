import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/cell_hover_listener.dart';

void main() {
  group('CellHoverListener', () {
    late List<CellPosition?> reportedCells;

    setUp(() => reportedCells = []);

    Future<void> showGrid(WidgetTester tester) => tester.pumpWidget(
      CellHoverListener(
        columnCount: 3,
        rowCount: 2,
        cellSizePixels: 100,
        onHoveredCell: reportedCells.add,
      ),
    );

    Future<TestGesture> hoverPointer(WidgetTester tester) async {
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer();
      addTearDown(gesture.removePointer);
      return gesture;
    }

    testWidgets('then the hovered cell is reported', (tester) async {
      await showGrid(tester);
      final gesture = await hoverPointer(tester);

      await gesture.moveTo(const Offset(150, 50));
      await tester.pump();
      await gesture.moveTo(const Offset(250, 150));
      await tester.pump();

      expect(reportedCells, [
        const CellPosition(column: 1, row: 0),
        const CellPosition(column: 2, row: 1),
      ]);
    });

    testWidgets('when the pointer leaves the grid, then no cell is '
        'reported', (tester) async {
      await showGrid(tester);
      final gesture = await hoverPointer(tester);

      await gesture.moveTo(const Offset(150, 50));
      await tester.pump();
      await gesture.moveTo(const Offset(350, 50));
      await tester.pump();

      expect(reportedCells, [const CellPosition(column: 1, row: 0), null]);
    });

    testWidgets('when a button is pressed, then no cell is reported', (
      tester,
    ) async {
      await showGrid(tester);
      final gesture = await hoverPointer(tester);
      await gesture.moveTo(const Offset(150, 50));
      await tester.pump();

      await gesture.down(const Offset(150, 50));
      await tester.pump();
      await gesture.moveTo(const Offset(50, 50));
      await tester.pump();

      expect(reportedCells, [const CellPosition(column: 1, row: 0), null]);
    });

    testWidgets('when the pressed button is released, then the cell under it '
        'is reported', (tester) async {
      await showGrid(tester);
      final gesture = await hoverPointer(tester);

      await gesture.down(const Offset(150, 50));
      await tester.pump();
      await gesture.moveTo(const Offset(50, 50));
      await gesture.up();
      await tester.pump();

      expect(reportedCells, [const CellPosition(column: 0, row: 0)]);
    });

    testWidgets('when a pan or zoom runs, then no cell is reported', (
      tester,
    ) async {
      await showGrid(tester);
      final gesture = await hoverPointer(tester);
      await gesture.moveTo(const Offset(150, 50));
      await tester.pump();

      await tester.sendEventToBinding(
        const PointerPanZoomStartEvent(pointer: 2, position: Offset(150, 50)),
      );
      await gesture.moveTo(const Offset(50, 50));
      await tester.pump();
      await tester.sendEventToBinding(
        const PointerPanZoomEndEvent(pointer: 2, position: Offset(50, 50)),
      );
      await gesture.moveTo(const Offset(250, 50));
      await tester.pump();

      expect(reportedCells, [
        const CellPosition(column: 1, row: 0),
        null,
        const CellPosition(column: 2, row: 0),
      ]);
    });

    testWidgets(
      'when a touch leaves with a hover event after release, then no cell is '
      'reported',
      (tester) async {
        await showGrid(tester);

        final touch = await tester.startGesture(
          const Offset(150, 50),
          kind: PointerDeviceKind.touch,
        );
        await tester.pump();
        await touch.up();
        await tester.pump();
        await tester.sendEventToBinding(
          const PointerHoverEvent(
            kind: PointerDeviceKind.touch,
            device: 99,
            position: Offset(150, 50),
          ),
        );
        await tester.pump();

        expect(reportedCells, isEmpty);
      },
    );

    testWidgets('when a stylus hovers, then the hovered cell is reported', (
      tester,
    ) async {
      await showGrid(tester);
      final stylus = await tester.createGesture(kind: PointerDeviceKind.stylus);
      await stylus.addPointer();
      addTearDown(stylus.removePointer);

      await stylus.moveTo(const Offset(150, 50));
      await tester.pump();

      expect(reportedCells, [const CellPosition(column: 1, row: 0)]);
    });

    testWidgets(
      'when touch follows a mouse hover, then the cell stays cleared until '
      'the mouse moves again',
      (tester) async {
        await showGrid(tester);
        final mouse = await hoverPointer(tester);
        await mouse.moveTo(const Offset(150, 50));
        await tester.pump();

        final touch = await tester.startGesture(
          const Offset(250, 150),
          kind: PointerDeviceKind.touch,
        );
        await tester.pump();
        await touch.up();
        await tester.pump();
        await tester.sendEventToBinding(
          const PointerHoverEvent(
            kind: PointerDeviceKind.touch,
            device: 99,
            position: Offset(250, 150),
          ),
        );
        await tester.pump();
        await mouse.moveTo(const Offset(50, 50));
        await tester.pump();

        expect(reportedCells, [
          const CellPosition(column: 1, row: 0),
          null,
          const CellPosition(column: 0, row: 0),
        ]);
      },
    );
  });
}
