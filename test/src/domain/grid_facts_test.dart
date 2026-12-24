import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

const _bedroom = AreaDefinition(
  id: 1,
  name: 'Schlafzimmer',
  texture: AreaTexture('bretter_eiche'),
);
const _kitchen = AreaDefinition(
  id: 2,
  name: 'Küche',
  texture: AreaTexture('bretter_eiche'),
);

Puzzle _puzzleFromRows(
  List<String> rows, {
  Map<CellPosition, Cell> cellOverrides = const {},
  Map<CellEdge, ObjectType> edgeObjects = const {},
}) => Puzzle(
  id: 'id',
  name: 'Villa',
  columnCount: rows.first.length,
  rowCount: rows.length,
  cells: [
    for (final (rowIndex, row) in rows.indexed)
      for (final (columnIndex, symbol) in row.split('').indexed)
        cellOverrides[CellPosition(column: columnIndex, row: rowIndex)] ??
            switch (symbol) {
              'B' => Cell(areaDefinitionId: _bedroom.id, areaId: _bedroom.id),
              'K' => Cell(areaDefinitionId: _kitchen.id, areaId: _kitchen.id),
              _ => Cell.empty,
            },
  ],
  areaDefinitions: const [_bedroom, _kitchen],
  edgeObjects: edgeObjects,
  persons: const [],
  status: PuzzleStatus.unchecked,
);

Cell _bedPart(
  int partIndex, {
  CardinalDirection orientation = CardinalDirection.south,
  int areaDefinitionId = 1,
}) => Cell(
  areaDefinitionId: areaDefinitionId,
  areaId: areaDefinitionId,
  objectType: ObjectType.bed,
  objectOrientation: orientation,
  objectPartIndex: partIndex,
);

CellPosition _at(int column, int row) => CellPosition(column: column, row: row);

void main() {
  group('GridFacts', () {
    group('given a single area', () {
      final facts = GridFacts(_puzzleFromRows(['BB', 'BB']));

      test('a corner cell has area edges only on the grid edge', () {
        expect(facts.areaEdgeSidesAt(_at(0, 0)), {
          CardinalDirection.north,
          CardinalDirection.west,
        });
      });

      test('a cell with a neighbor on every side has no area edges', () {
        final inner = GridFacts(_puzzleFromRows(['BBB', 'BBB', 'BBB']));

        expect(inner.areaEdgeSidesAt(_at(1, 1)), isEmpty);
      });
    });

    group('given an area corner check', () {
      test('area edges on two perpendicular sides make an area corner', () {
        final facts = GridFacts(_puzzleFromRows(['BB', 'BB']));

        expect(facts.isAreaCorner(_at(0, 0)), isTrue);
      });

      test('area edges on three sides make an area corner', () {
        final facts = GridFacts(_puzzleFromRows(['BB']));

        expect(facts.isAreaCorner(_at(0, 0)), isTrue);
      });

      test('area edges on two opposite sides do not make an area corner', () {
        final facts = GridFacts(_puzzleFromRows(['B', 'B', 'B']));

        expect(facts.isAreaCorner(_at(0, 1)), isFalse);
      });

      test('an area edge on a single side does not make an area corner', () {
        final facts = GridFacts(_puzzleFromRows(['BBB', 'BBB']));

        expect(facts.isAreaCorner(_at(1, 0)), isFalse);
      });
    });

    group('given two areas side by side', () {
      final facts = GridFacts(_puzzleFromRows(['BK']));

      test('the side facing the other area is an area edge', () {
        expect(
          facts.areaEdgeSidesAt(_at(0, 0)),
          contains(CardinalDirection.east),
        );
        expect(
          facts.areaEdgeSidesAt(_at(1, 0)),
          contains(CardinalDirection.west),
        );
      });
    });

    group('given an irregular grid', () {
      final facts = GridFacts(_puzzleFromRows(['BB.', 'BKB', '.BB']));

      test('a side facing an empty cell is an area edge', () {
        expect(facts.areaEdgeSidesAt(_at(1, 0)), {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.south,
        });
      });

      test(
        'a lone area cell inside another area has area edges on every side',
        () {
          expect(
            facts.areaEdgeSidesAt(_at(1, 1)),
            CardinalDirection.values.toSet(),
          );
        },
      );

      test('a cell of the same area keeps open sides toward its area', () {
        expect(facts.areaEdgeSidesAt(_at(0, 1)), {
          CardinalDirection.west,
          CardinalDirection.east,
          CardinalDirection.south,
        });
      });
    });

    group('given an area with a bed', () {
      test('both halves of the bed are occupiable', () {
        final facts = GridFacts(
          _puzzleFromRows(
            ['BB', 'BB'],
            cellOverrides: {_at(0, 0): _bedPart(0), _at(0, 1): _bedPart(1)},
          ),
        );

        expect(facts.occupiableCells, containsAll([_at(0, 0), _at(0, 1)]));
      });

      test(
        'standing on either half of the bed is not beside that same bed',
        () {
          final facts = GridFacts(
            _puzzleFromRows(
              ['BB', 'BB'],
              cellOverrides: {_at(0, 0): _bedPart(0), _at(0, 1): _bedPart(1)},
            ),
          );

          expect(facts.isBesideObject(_at(0, 0), ObjectType.bed), isFalse);
          expect(facts.isBesideObject(_at(0, 1), ObjectType.bed), isFalse);
        },
      );

      test('standing off the bed beside either half is beside the bed', () {
        final facts = GridFacts(
          _puzzleFromRows(
            ['BBB', 'BBB'],
            cellOverrides: {_at(0, 0): _bedPart(0), _at(0, 1): _bedPart(1)},
          ),
        );

        expect(facts.isBesideObject(_at(1, 0), ObjectType.bed), isTrue);
        expect(facts.isBesideObject(_at(1, 1), ObjectType.bed), isTrue);
        expect(facts.isBesideObject(_at(2, 0), ObjectType.bed), isFalse);
      });

      test('standing on one bed is beside a different adjacent bed in the same '
          'area', () {
        final sideBySide = GridFacts(
          _puzzleFromRows(
            ['BB', 'BB'],
            cellOverrides: {
              _at(0, 0): _bedPart(0),
              _at(0, 1): _bedPart(1),
              _at(1, 0): _bedPart(0),
              _at(1, 1): _bedPart(1),
            },
          ),
        );
        final endToEnd = GridFacts(
          _puzzleFromRows(
            ['B', 'B', 'B', 'B'],
            cellOverrides: {
              _at(0, 0): _bedPart(0),
              _at(0, 1): _bedPart(1),
              _at(0, 2): _bedPart(0),
              _at(0, 3): _bedPart(1),
            },
          ),
        );

        expect(sideBySide.isBesideObject(_at(0, 0), ObjectType.bed), isTrue);
        expect(sideBySide.isBesideObject(_at(0, 1), ObjectType.bed), isTrue);
        expect(endToEnd.isBesideObject(_at(0, 0), ObjectType.bed), isFalse);
        expect(endToEnd.isBesideObject(_at(0, 1), ObjectType.bed), isTrue);
        expect(endToEnd.isBesideObject(_at(0, 2), ObjectType.bed), isTrue);
        expect(endToEnd.isBesideObject(_at(0, 3), ObjectType.bed), isFalse);
      });

      test(
        'standing on a bed is not beside an adjacent bed in another area',
        () {
          final facts = GridFacts(
            _puzzleFromRows(
              ['BK', 'BK'],
              cellOverrides: {
                _at(0, 0): _bedPart(0, areaDefinitionId: _bedroom.id),
                _at(0, 1): _bedPart(1, areaDefinitionId: _bedroom.id),
                _at(1, 0): _bedPart(0, areaDefinitionId: _kitchen.id),
                _at(1, 1): _bedPart(1, areaDefinitionId: _kitchen.id),
              },
            ),
          );

          expect(facts.isBesideObject(_at(0, 0), ObjectType.bed), isFalse);
          expect(facts.isBesideObject(_at(0, 1), ObjectType.bed), isFalse);
        },
      );

      test('an incomplete bed is tolerated without error', () {
        final missingPartner = GridFacts(
          _puzzleFromRows(
            ['BB', 'BB'],
            cellOverrides: {_at(0, 0): _bedPart(0)},
          ),
        );
        final missingMetadata = GridFacts(
          _puzzleFromRows(
            ['BB', 'BB'],
            cellOverrides: {
              _at(0, 0): Cell(
                areaDefinitionId: _bedroom.id,
                areaId: _bedroom.id,
                objectType: ObjectType.bed,
              ),
            },
          ),
        );

        expect(missingPartner.occupiableCells, contains(_at(0, 0)));
        expect(
          missingPartner.isBesideObject(_at(0, 0), ObjectType.bed),
          isFalse,
        );
        expect(
          missingPartner.isBesideObject(_at(0, 1), ObjectType.bed),
          isTrue,
        );
        expect(missingMetadata.occupiableCells, contains(_at(0, 0)));
        expect(
          missingMetadata.isBesideObject(_at(0, 0), ObjectType.bed),
          isFalse,
        );
        expect(
          missingMetadata.isBesideObject(_at(1, 0), ObjectType.bed),
          isTrue,
        );
      });
    });

    group('given edge objects', () {
      test('given an edge object on an inner area edge, when checking cells, '
          'then both adjacent cells are in front of it', () {
        final facts = GridFacts(
          _puzzleFromRows(
            ['BKK', 'BKK'],
            edgeObjects: {
              const CellEdge.vertical(nextColumnIndex: 1, rowIndex: 0):
                  ObjectType.window,
            },
          ),
        );

        expect(facts.isInFrontOfObject(_at(0, 0), ObjectType.window), isTrue);
        expect(facts.isInFrontOfObject(_at(1, 0), ObjectType.window), isTrue);
        expect(facts.isInFrontOfObject(_at(2, 0), ObjectType.window), isFalse);
        expect(facts.isInFrontOfObject(_at(0, 1), ObjectType.window), isFalse);
      });

      test('given an edge object on an outer area edge, when checking cells, '
          'then only the single touching cell is in front of it', () {
        final facts = GridFacts(
          _puzzleFromRows(
            ['BB', 'BB'],
            edgeObjects: {
              const CellEdge.horizontal(columnIndex: 1, nextRowIndex: 0):
                  ObjectType.window,
              const CellEdge.horizontal(columnIndex: 0, nextRowIndex: 2):
                  ObjectType.window,
            },
          ),
        );

        expect(facts.isInFrontOfObject(_at(1, 0), ObjectType.window), isTrue);
        expect(facts.isInFrontOfObject(_at(0, 0), ObjectType.window), isFalse);
        expect(facts.isInFrontOfObject(_at(1, 1), ObjectType.window), isFalse);
        expect(facts.isInFrontOfObject(_at(0, 1), ObjectType.window), isTrue);
      });
    });

    group('given edge objects on inner and outer area edges', () {
      const innerWindow = CellEdge.vertical(nextColumnIndex: 1, rowIndex: 0);
      const outerWindow = CellEdge.horizontal(columnIndex: 0, nextRowIndex: 0);
      const owner = Person(
        id: 0,
        name: 'Anton',
        gender: Gender.man,
        skin: Skin.defaultSkin,
        isVictim: false,
      );
      final facts = GridFacts(
        _puzzleFromRows(
          ['BK', 'BK'],
          edgeObjects: {
            innerWindow: ObjectType.window,
            outerWindow: ObjectType.window,
          },
        ),
      );
      final innerFacts = GridFacts(
        _puzzleFromRows(
          ['BK', 'BK'],
          edgeObjects: {innerWindow: ObjectType.window},
        ),
      );
      final outerFacts = GridFacts(
        _puzzleFromRows(
          ['BK', 'BK'],
          edgeObjects: {outerWindow: ObjectType.window},
        ),
      );

      test('cellEdgesOfObject returns only edges of that type', () {
        expect(
          facts.cellEdgesOfObject(ObjectType.window),
          unorderedEquals([innerWindow, outerWindow]),
        );
        expect(facts.cellEdgesOfObject(ObjectType.flower), isEmpty);
      });

      test('an inner edge object counts for both adjacent areas', () {
        expect(
          innerFacts.areaContainsObject(_at(0, 0), ObjectType.window),
          isTrue,
        );
        expect(
          innerFacts.areaContainsObject(_at(0, 1), ObjectType.window),
          isTrue,
        );
        expect(
          innerFacts.areaContainsObject(_at(1, 0), ObjectType.window),
          isTrue,
        );
        expect(
          innerFacts.areaContainsObject(_at(1, 1), ObjectType.window),
          isTrue,
        );
      });

      test('an outer edge object counts only for the area it borders', () {
        expect(
          outerFacts.areaContainsObject(_at(0, 0), ObjectType.window),
          isTrue,
        );
        expect(
          outerFacts.areaContainsObject(_at(0, 1), ObjectType.window),
          isTrue,
        );
        expect(
          outerFacts.areaContainsObject(_at(1, 0), ObjectType.window),
          isFalse,
        );
        expect(
          outerFacts.areaContainsObject(_at(1, 1), ObjectType.window),
          isFalse,
        );
      });

      test('a vertical edge object belongs to its row and to no column', () {
        final lineFacts = GridFacts(
          _puzzleFromRows(
            ['BK', 'BK'],
            edgeObjects: {
              const CellEdge.vertical(nextColumnIndex: 0, rowIndex: 0):
                  ObjectType.window,
            },
          ),
        );

        expect(
          lineFacts.rowContainsObject(_at(1, 0), ObjectType.window),
          isTrue,
        );
        expect(
          lineFacts.rowContainsObject(_at(0, 1), ObjectType.window),
          isFalse,
        );
        expect(
          lineFacts.columnContainsObject(_at(0, 0), ObjectType.window),
          isFalse,
        );
        expect(
          lineFacts.columnContainsObject(_at(1, 0), ObjectType.window),
          isFalse,
        );
      });

      test('a horizontal edge object belongs to its column and to no row', () {
        final lineFacts = GridFacts(
          _puzzleFromRows(
            ['BB', 'KK'],
            edgeObjects: {
              const CellEdge.horizontal(columnIndex: 0, nextRowIndex: 0):
                  ObjectType.window,
            },
          ),
        );

        expect(
          lineFacts.columnContainsObject(_at(0, 1), ObjectType.window),
          isTrue,
        );
        expect(
          lineFacts.columnContainsObject(_at(1, 0), ObjectType.window),
          isFalse,
        );
        expect(
          lineFacts.rowContainsObject(_at(0, 0), ObjectType.window),
          isFalse,
        );
        expect(
          lineFacts.rowContainsObject(_at(1, 1), ObjectType.window),
          isFalse,
        );
      });

      test('area edges holding a window still count as area edges and area corners', () {
        expect(facts.areaEdgeSidesAt(_at(0, 0)), {
          CardinalDirection.north,
          CardinalDirection.west,
          CardinalDirection.east,
        });
        expect(facts.areaEdgeSidesAt(_at(1, 0)), {
          CardinalDirection.north,
          CardinalDirection.west,
          CardinalDirection.east,
        });
        expect(facts.isAreaCorner(_at(0, 0)), isTrue);
        expect(facts.isAreaCorner(_at(1, 0)), isTrue);
        expect(
          const AtAreaEdgeCondition(isUnique: false, isNegated: false).evaluate(
            owner: owner,
            cell: _at(0, 0),
            gridFacts: facts,
            options: const {},
          ),
          Truth.yes,
        );
        expect(
          const InAreaCornerCondition(
            isUnique: false,
            isNegated: false,
          ).evaluate(
            owner: owner,
            cell: _at(0, 0),
            gridFacts: facts,
            options: const {},
          ),
          Truth.yes,
        );
      });

      test('WithObjects, RowWith, and ColumnWith conditions evaluate border '
          'objects accurately', () {
        Truth evaluate(
          Condition condition,
          GridFacts gridFacts,
          CellPosition cell,
        ) => condition.evaluate(
          owner: owner,
          cell: cell,
          gridFacts: gridFacts,
          options: const {},
        );
        const withObjects = WithObjectsCondition(
          objectTypes: {ObjectType.window},
          isUnique: false,
          isNegated: false,
        );
        const rowWith = RowWithCondition(
          objectTypes: {ObjectType.window},
          isUnique: false,
          isNegated: false,
        );
        const columnWith = ColumnWithCondition(
          objectTypes: {ObjectType.window},
          isUnique: false,
          isNegated: false,
        );

        expect(evaluate(withObjects, outerFacts, _at(0, 1)), Truth.yes);
        expect(evaluate(withObjects, outerFacts, _at(1, 1)), Truth.no);
        expect(evaluate(rowWith, innerFacts, _at(0, 0)), Truth.yes);
        expect(evaluate(rowWith, outerFacts, _at(0, 0)), Truth.no);
        expect(evaluate(columnWith, outerFacts, _at(0, 1)), Truth.yes);
        expect(evaluate(columnWith, innerFacts, _at(0, 0)), Truth.no);
      });
    });
  });
}
