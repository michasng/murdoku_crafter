import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';

const _bedroom = AreaDefinition(
  id: 1,
  name: 'Schlafzimmer',
  texture: AreaTexture.woodPlanks,
);
const _kitchen = AreaDefinition(
  id: 2,
  name: 'Küche',
  texture: AreaTexture.woodPlanks,
);

/// A puzzle drawn from [rows]: `B` is the bedroom, `K` the kitchen and `.` an
/// empty cell. Optional [cellOverrides] replace individual cells.
Puzzle _puzzleFromRows(
  List<String> rows, {
  Map<CellPosition, Cell> cellOverrides = const {},
  Map<BorderEdge, ObjectType> borderObjects = const {},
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
              'B' => Cell(areaDefinitionId: _bedroom.id),
              'K' => Cell(areaDefinitionId: _kitchen.id),
              _ => Cell.empty,
            },
  ],
  areaDefinitions: const [_bedroom, _kitchen],
  borderObjects: borderObjects,
  characters: const [],
  status: PuzzleStatus.unchecked,
);

Cell _bedPart(
  int partIndex, {
  CardinalDirection orientation = CardinalDirection.south,
  int areaDefinitionId = 1,
}) => Cell(
  areaDefinitionId: areaDefinitionId,
  objectType: ObjectType.bed,
  objectOrientation: orientation,
  objectPartIndex: partIndex,
);

CellPosition _at(int column, int row) => CellPosition(column: column, row: row);

void main() {
  group('MapFacts', () {
    group('given a single room', () {
      final facts = MapFacts(_puzzleFromRows(['BB', 'BB']));

      test('a corner cell has walls only on the map edge', () {
        expect(facts.wallSidesAt(_at(0, 0)), {
          CardinalDirection.north,
          CardinalDirection.west,
        });
      });

      test('a cell with a neighbor on every side has no walls', () {
        final inner = MapFacts(_puzzleFromRows(['BBB', 'BBB', 'BBB']));

        expect(inner.wallSidesAt(_at(1, 1)), isEmpty);
      });
    });

    group('given a corner check', () {
      test('walls on two perpendicular sides make a corner', () {
        final facts = MapFacts(_puzzleFromRows(['BB', 'BB']));

        expect(facts.isCorner(_at(0, 0)), isTrue);
      });

      test('walls on three sides make a corner', () {
        final facts = MapFacts(_puzzleFromRows(['BB']));

        expect(facts.isCorner(_at(0, 0)), isTrue);
      });

      test('walls on two opposite sides do not make a corner', () {
        final facts = MapFacts(_puzzleFromRows(['B', 'B', 'B']));

        expect(facts.isCorner(_at(0, 1)), isFalse);
      });

      test('a wall on a single side does not make a corner', () {
        final facts = MapFacts(_puzzleFromRows(['BBB', 'BBB']));

        expect(facts.isCorner(_at(1, 0)), isFalse);
      });
    });

    group('given two rooms side by side', () {
      final facts = MapFacts(_puzzleFromRows(['BK']));

      test('the side facing the other room is a wall', () {
        expect(facts.wallSidesAt(_at(0, 0)), contains(CardinalDirection.east));
        expect(facts.wallSidesAt(_at(1, 0)), contains(CardinalDirection.west));
      });
    });

    group('given an irregular map', () {
      final facts = MapFacts(_puzzleFromRows(['BB.', 'BKB', '.BB']));

      test('a side facing an empty cell is a wall', () {
        expect(facts.wallSidesAt(_at(1, 0)), {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.south,
        });
      });

      test('a lone room cell inside another room is walled on every side', () {
        expect(facts.wallSidesAt(_at(1, 1)), CardinalDirection.values.toSet());
      });

      test('a cell of the same room keeps open sides toward its room', () {
        expect(facts.wallSidesAt(_at(0, 1)), {
          CardinalDirection.west,
          CardinalDirection.east,
          CardinalDirection.south,
        });
      });
    });

    group('given a room with a bed', () {
      test('both halves of the bed are occupiable', () {
        final facts = MapFacts(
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
          final facts = MapFacts(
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
        final facts = MapFacts(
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
        final sideBySide = MapFacts(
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
        final endToEnd = MapFacts(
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
          final facts = MapFacts(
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
        final missingPartner = MapFacts(
          _puzzleFromRows(
            ['BB', 'BB'],
            cellOverrides: {_at(0, 0): _bedPart(0)},
          ),
        );
        final missingMetadata = MapFacts(
          _puzzleFromRows(
            ['BB', 'BB'],
            cellOverrides: {
              _at(0, 0): Cell(
                areaDefinitionId: _bedroom.id,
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

    group('given border objects', () {
      test('given a border object on an inner wall, when checking cells, '
          'then both adjacent cells are in front of it', () {
        final facts = MapFacts(
          _puzzleFromRows(
            ['BKK', 'BKK'],
            borderObjects: {
              const BorderEdge.vertical(nextColumnIndex: 1, rowIndex: 0):
                  ObjectType.door,
            },
          ),
        );

        expect(facts.isInFrontOfObject(_at(0, 0), ObjectType.door), isTrue);
        expect(facts.isInFrontOfObject(_at(1, 0), ObjectType.door), isTrue);
        expect(facts.isInFrontOfObject(_at(2, 0), ObjectType.door), isFalse);
        expect(facts.isInFrontOfObject(_at(0, 1), ObjectType.door), isFalse);
        expect(facts.isInFrontOfObject(_at(0, 0), ObjectType.window), isFalse);
      });

      test('given a border object on an outer wall, when checking cells, '
          'then only the single touching cell is in front of it', () {
        final facts = MapFacts(
          _puzzleFromRows(
            ['BB', 'BB'],
            borderObjects: {
              const BorderEdge.horizontal(columnIndex: 1, nextRowIndex: 0):
                  ObjectType.window,
              const BorderEdge.horizontal(columnIndex: 0, nextRowIndex: 2):
                  ObjectType.door,
            },
          ),
        );

        expect(facts.isInFrontOfObject(_at(1, 0), ObjectType.window), isTrue);
        expect(facts.isInFrontOfObject(_at(0, 0), ObjectType.window), isFalse);
        expect(facts.isInFrontOfObject(_at(1, 1), ObjectType.window), isFalse);
        expect(facts.isInFrontOfObject(_at(0, 1), ObjectType.door), isTrue);
        expect(facts.isInFrontOfObject(_at(0, 0), ObjectType.door), isFalse);
      });
    });

    group('given border objects on inner and outer walls', () {
      const innerDoor = BorderEdge.vertical(nextColumnIndex: 1, rowIndex: 0);
      const outerWindow = BorderEdge.horizontal(
        columnIndex: 0,
        nextRowIndex: 0,
      );
      final facts = MapFacts(
        _puzzleFromRows(
          ['BK', 'BK'],
          borderObjects: {
            innerDoor: ObjectType.door,
            outerWindow: ObjectType.window,
          },
        ),
      );

      test('borderEdgesOfObject returns only edges of that type', () {
        expect(facts.borderEdgesOfObject(ObjectType.door), [innerDoor]);
        expect(facts.borderEdgesOfObject(ObjectType.window), [outerWindow]);
        expect(facts.borderEdgesOfObject(ObjectType.chair), isEmpty);
      });

      test('an inner border object counts for both adjacent areas', () {
        expect(facts.areaContainsObject(_at(0, 0), ObjectType.door), isTrue);
        expect(facts.areaContainsObject(_at(0, 1), ObjectType.door), isTrue);
        expect(facts.areaContainsObject(_at(1, 0), ObjectType.door), isTrue);
        expect(facts.areaContainsObject(_at(1, 1), ObjectType.door), isTrue);
      });

      test('an outer border object counts only for the area it borders', () {
        expect(facts.areaContainsObject(_at(0, 0), ObjectType.window), isTrue);
        expect(facts.areaContainsObject(_at(0, 1), ObjectType.window), isTrue);
        expect(facts.areaContainsObject(_at(1, 0), ObjectType.window), isFalse);
        expect(facts.areaContainsObject(_at(1, 1), ObjectType.window), isFalse);
      });

      test('a vertical border object belongs to its row and to no column', () {
        final lineFacts = MapFacts(
          _puzzleFromRows(
            ['BK', 'BK'],
            borderObjects: {
              const BorderEdge.vertical(nextColumnIndex: 0, rowIndex: 0):
                  ObjectType.window,
              const BorderEdge.vertical(nextColumnIndex: 1, rowIndex: 1):
                  ObjectType.door,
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

        expect(lineFacts.rowContainsObject(_at(0, 1), ObjectType.door), isTrue);
        expect(
          lineFacts.rowContainsObject(_at(1, 0), ObjectType.door),
          isFalse,
        );
        expect(
          lineFacts.columnContainsObject(_at(0, 1), ObjectType.door),
          isFalse,
        );
        expect(
          lineFacts.columnContainsObject(_at(1, 1), ObjectType.door),
          isFalse,
        );
      });

      test(
        'a horizontal border object belongs to its column and to no row',
        () {
          final lineFacts = MapFacts(
            _puzzleFromRows(
              ['BB', 'KK'],
              borderObjects: {
                const BorderEdge.horizontal(columnIndex: 0, nextRowIndex: 0):
                    ObjectType.window,
                const BorderEdge.horizontal(columnIndex: 1, nextRowIndex: 1):
                    ObjectType.door,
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
            lineFacts.columnContainsObject(_at(1, 0), ObjectType.door),
            isTrue,
          );
          expect(
            lineFacts.columnContainsObject(_at(0, 1), ObjectType.door),
            isFalse,
          );
          expect(
            lineFacts.rowContainsObject(_at(1, 0), ObjectType.door),
            isFalse,
          );
          expect(
            lineFacts.rowContainsObject(_at(1, 1), ObjectType.door),
            isFalse,
          );
        },
      );

      test(
        'walls holding a window or door still count as walls and corners',
        () {
          expect(facts.wallSidesAt(_at(0, 0)), {
            CardinalDirection.north,
            CardinalDirection.west,
            CardinalDirection.east,
          });
          expect(facts.wallSidesAt(_at(1, 0)), {
            CardinalDirection.north,
            CardinalDirection.west,
            CardinalDirection.east,
          });
          expect(facts.isCorner(_at(0, 0)), isTrue);
          expect(facts.isCorner(_at(1, 0)), isTrue);

          const owner = Character(
            id: 0,
            name: 'Anton',
            gender: Gender.man,
            avatar: Avatar.standard,
            isVictim: false,
          );
          expect(
            const AtWallCondition(isUnique: false, isNegated: false).evaluate(
              owner: owner,
              cell: _at(0, 0),
              mapFacts: facts,
              options: const {},
            ),
            Truth.yes,
          );
          expect(
            const InCornerCondition(isUnique: false, isNegated: false).evaluate(
              owner: owner,
              cell: _at(0, 0),
              mapFacts: facts,
              options: const {},
            ),
            Truth.yes,
          );
        },
      );

      test('WithObjects, RowWith, and ColumnWith conditions evaluate border '
          'objects accurately', () {
        const owner = Character(
          id: 0,
          name: 'Anton',
          gender: Gender.man,
          avatar: Avatar.standard,
          isVictim: false,
        );

        expect(
          const WithObjectsCondition(
            objectTypes: {ObjectType.door, ObjectType.window},
            isUnique: false,
            isNegated: false,
          ).evaluate(
            owner: owner,
            cell: _at(0, 1),
            mapFacts: facts,
            options: const {},
          ),
          Truth.yes,
        );
        expect(
          const WithObjectsCondition(
            objectTypes: {ObjectType.door, ObjectType.window},
            isUnique: false,
            isNegated: false,
          ).evaluate(
            owner: owner,
            cell: _at(1, 1),
            mapFacts: facts,
            options: const {},
          ),
          Truth.no,
        );
        expect(
          const RowWithCondition(
            objectTypes: {ObjectType.door},
            isUnique: false,
            isNegated: false,
          ).evaluate(
            owner: owner,
            cell: _at(0, 0),
            mapFacts: facts,
            options: const {},
          ),
          Truth.yes,
        );
        expect(
          const RowWithCondition(
            objectTypes: {ObjectType.window},
            isUnique: false,
            isNegated: false,
          ).evaluate(
            owner: owner,
            cell: _at(0, 0),
            mapFacts: facts,
            options: const {},
          ),
          Truth.no,
        );
        expect(
          const ColumnWithCondition(
            objectTypes: {ObjectType.window},
            isUnique: false,
            isNegated: false,
          ).evaluate(
            owner: owner,
            cell: _at(0, 1),
            mapFacts: facts,
            options: const {},
          ),
          Truth.yes,
        );
        expect(
          const ColumnWithCondition(
            objectTypes: {ObjectType.door},
            isUnique: false,
            isNegated: false,
          ).evaluate(
            owner: owner,
            cell: _at(0, 0),
            mapFacts: facts,
            options: const {},
          ),
          Truth.no,
        );
      });
    });
  });
}
