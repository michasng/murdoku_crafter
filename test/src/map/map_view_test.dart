import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/map/index.dart';

const _bedroom = AreaDefinition(
  id: 1,
  name: 'Schlafzimmer',
  texture: AreaTexture.woodPlanks,
);
const _hall = AreaDefinition(id: 2, name: 'Flur', texture: AreaTexture.sand);

/// A 4 by 2 puzzle with two bedroom patches split by a hall column and one
/// empty cell.
final _puzzle = Puzzle(
  id: 'id',
  name: 'Villa',
  columnCount: 4,
  rowCount: 2,
  cells: [
    Cell(areaDefinitionId: 1),
    Cell(areaDefinitionId: 2),
    Cell(areaDefinitionId: 1),
    Cell(areaDefinitionId: 1),
    Cell(areaDefinitionId: 1),
    Cell(areaDefinitionId: 2),
    Cell(areaDefinitionId: 1),
    Cell.empty,
  ],
  areaDefinitions: [_bedroom, _hall],
  characters: [],
  status: PuzzleStatus.unchecked,
);

void main() {
  group('MapView', () {
    Future<void> showMap(WidgetTester tester, {required Size size}) =>
        tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: SizedBox.fromSize(
                size: size,
                child: MapView(puzzle: _puzzle),
              ),
            ),
          ),
        );

    testWidgets('then rows and columns are numbered from 1', (tester) async {
      await showMap(tester, size: const Size(500, 300));

      expect(find.text('1'), findsNWidgets(2));
      expect(find.text('2'), findsNWidgets(2));
      expect(find.text('3'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('then every area is labelled', (tester) async {
      await showMap(tester, size: const Size(500, 300));

      expect(find.text('Schlafzimmer 1'), findsOneWidget);
      expect(find.text('Flur'), findsOneWidget);
      expect(find.text('Schlafzimmer 2'), findsOneWidget);
    });

    testWidgets('given a wide space, then cells stay square', (tester) async {
      await showMap(tester, size: const Size(500, 300));

      final mapSize = tester.getSize(
        find.descendant(
          of: find.byType(MapView),
          matching: find.byType(CustomPaint),
        ),
      );
      expect(mapSize, const Size(400, 200));
    });
  });
}
