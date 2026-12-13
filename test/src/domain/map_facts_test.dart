import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

const _bedroom = RoomDefinition(
  id: 1,
  name: 'Schlafzimmer',
  texture: RoomTexture('bretter_eiche'),
);
const _kitchen = RoomDefinition(
  id: 2,
  name: 'Küche',
  texture: RoomTexture('bretter_eiche'),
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
              'B' => Cell(roomDefinitionId: _bedroom.id),
              'K' => Cell(roomDefinitionId: _kitchen.id),
              _ => Cell.empty,
            },
  ],
  roomDefinitions: const [_bedroom, _kitchen],
  borderObjects: borderObjects,
  characters: const [],
  status: PuzzleStatus.unchecked,
);

Cell _bedPart(
  int partIndex, {
  CardinalDirection orientation = CardinalDirection.south,
  int roomDefinitionId = 1,
}) => Cell(
  roomDefinitionId: roomDefinitionId,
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
          'room', () {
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
        'standing on a bed is not beside an adjacent bed in another room',
        () {
          final facts = MapFacts(
            _puzzleFromRows(
              ['BK', 'BK'],
              cellOverrides: {
                _at(0, 0): _bedPart(0, roomDefinitionId: _bedroom.id),
                _at(0, 1): _bedPart(1, roomDefinitionId: _bedroom.id),
                _at(1, 0): _bedPart(0, roomDefinitionId: _kitchen.id),
                _at(1, 1): _bedPart(1, roomDefinitionId: _kitchen.id),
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
                roomDefinitionId: _bedroom.id,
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
                  ObjectType.window,
            },
          ),
        );

        expect(facts.isInFrontOfObject(_at(0, 0), ObjectType.window), isTrue);
        expect(facts.isInFrontOfObject(_at(1, 0), ObjectType.window), isTrue);
        expect(facts.isInFrontOfObject(_at(2, 0), ObjectType.window), isFalse);
        expect(facts.isInFrontOfObject(_at(0, 1), ObjectType.window), isFalse);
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

    group('given border objects on inner and outer walls', () {
      const innerWindow = BorderEdge.vertical(nextColumnIndex: 1, rowIndex: 0);
      const outerWindow = BorderEdge.horizontal(
        columnIndex: 0,
        nextRowIndex: 0,
      );
      const owner = Character(
        id: 0,
        name: 'Anton',
        gender: Gender.man,
        skin: Skin.defaultSkin,
        isVictim: false,
      );
      final facts = MapFacts(
        _puzzleFromRows(
          ['BK', 'BK'],
          borderObjects: {
            innerWindow: ObjectType.window,
            outerWindow: ObjectType.window,
          },
        ),
      );
      final innerFacts = MapFacts(
        _puzzleFromRows(
          ['BK', 'BK'],
          borderObjects: {innerWindow: ObjectType.window},
        ),
      );
      final outerFacts = MapFacts(
        _puzzleFromRows(
          ['BK', 'BK'],
          borderObjects: {outerWindow: ObjectType.window},
        ),
      );

      test('borderEdgesOfObject returns only edges of that type', () {
        expect(
          facts.borderEdgesOfObject(ObjectType.window),
          unorderedEquals([innerWindow, outerWindow]),
        );
        expect(facts.borderEdgesOfObject(ObjectType.flower), isEmpty);
      });

      test('an inner border object counts for both adjacent rooms', () {
        expect(
          innerFacts.roomContainsObject(_at(0, 0), ObjectType.window),
          isTrue,
        );
        expect(
          innerFacts.roomContainsObject(_at(0, 1), ObjectType.window),
          isTrue,
        );
        expect(
          innerFacts.roomContainsObject(_at(1, 0), ObjectType.window),
          isTrue,
        );
        expect(
          innerFacts.roomContainsObject(_at(1, 1), ObjectType.window),
          isTrue,
        );
      });

      test('an outer border object counts only for the room it borders', () {
        expect(
          outerFacts.roomContainsObject(_at(0, 0), ObjectType.window),
          isTrue,
        );
        expect(
          outerFacts.roomContainsObject(_at(0, 1), ObjectType.window),
          isTrue,
        );
        expect(
          outerFacts.roomContainsObject(_at(1, 0), ObjectType.window),
          isFalse,
        );
        expect(
          outerFacts.roomContainsObject(_at(1, 1), ObjectType.window),
          isFalse,
        );
      });

      test('a vertical border object belongs to its row and to no column', () {
        final lineFacts = MapFacts(
          _puzzleFromRows(
            ['BK', 'BK'],
            borderObjects: {
              const BorderEdge.vertical(nextColumnIndex: 0, rowIndex: 0):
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

      test(
        'a horizontal border object belongs to its column and to no row',
        () {
          final lineFacts = MapFacts(
            _puzzleFromRows(
              ['BB', 'KK'],
              borderObjects: {
                const BorderEdge.horizontal(columnIndex: 0, nextRowIndex: 0):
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
        },
      );

      test('walls holding a window still count as walls and corners', () {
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
      });

      test('WithObjects, RowWith, and ColumnWith conditions evaluate border '
          'objects accurately', () {
        Truth evaluate(
          Condition condition,
          MapFacts mapFacts,
          CellPosition cell,
        ) => condition.evaluate(
          owner: owner,
          cell: cell,
          mapFacts: mapFacts,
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
