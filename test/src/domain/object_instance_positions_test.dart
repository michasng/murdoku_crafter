import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

import '../multi_cell_variant_of.dart';

Puzzle _puzzleWithCells({
  required int columnCount,
  required int rowCount,
  required Map<CellPosition, Cell> overrides,
}) => Puzzle(
  id: 'puzzle-1',
  name: 'Villa',
  columnCount: columnCount,
  rowCount: rowCount,
  cells: [
    for (var row = 0; row < rowCount; row++)
      for (var column = 0; column < columnCount; column++)
        overrides[CellPosition(column: column, row: row)] ??
            const Cell(roomDefinitionId: 0, roomId: 0),
  ],
  roomDefinitions: const [
    RoomDefinition(
      id: 0,
      name: 'Schlafzimmer',
      texture: RoomTexture('bretter_eiche'),
    ),
    RoomDefinition(id: 1, name: 'Flur', texture: RoomTexture('sand')),
  ],
  characters: const [],
  status: PuzzleStatus.unchecked,
);

void main() {
  group('objectInstancePositions', () {
    test('given a cell without an object, then it returns empty', () {
      final puzzle = _puzzleWithCells(
        columnCount: 2,
        rowCount: 2,
        overrides: const {},
      );

      expect(
        objectInstancePositions(puzzle, const CellPosition(column: 0, row: 0)),
        isEmpty,
      );
    });

    test('given a single-cell object, then it returns only that cell', () {
      const position = CellPosition(column: 1, row: 0);
      final puzzle = _puzzleWithCells(
        columnCount: 2,
        rowCount: 2,
        overrides: {
          position: const Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.flower,
          ),
        },
      );

      expect(objectInstancePositions(puzzle, position), {position});
    });

    test('given two adjacent large chests, then each part resolves only its '
        'own chest', () {
      final largeChest = multiCellVariantOf(ObjectType.chest);
      Cell part(int partIndex) => Cell(
        roomDefinitionId: 0,
        roomId: 0,
        objectType: ObjectType.chest,
        objectVariant: largeChest,
        objectOrientation: ObjectType.defaultOrientation,
        objectPartIndex: partIndex,
      );
      const positions = [
        CellPosition(column: 0, row: 0),
        CellPosition(column: 1, row: 0),
        CellPosition(column: 2, row: 0),
        CellPosition(column: 3, row: 0),
      ];
      final puzzle = _puzzleWithCells(
        columnCount: 4,
        rowCount: 1,
        overrides: {
          positions[0]: part(0),
          positions[1]: part(1),
          positions[2]: part(0),
          positions[3]: part(1),
        },
      );

      expect(objectInstancePositions(puzzle, positions[1]), {
        positions[0],
        positions[1],
      });
      expect(objectInstancePositions(puzzle, positions[2]), {
        positions[2],
        positions[3],
      });
    });

    test('given a bed, then querying either half returns both cells', () {
      const head = CellPosition(column: 1, row: 0);
      const foot = CellPosition(column: 1, row: 1);
      final puzzle = _puzzleWithCells(
        columnCount: 3,
        rowCount: 3,
        overrides: {
          head: const Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.south,
            objectPartIndex: 0,
          ),
          foot: const Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.south,
            objectPartIndex: 1,
          ),
        },
      );

      expect(objectInstancePositions(puzzle, head), {head, foot});
      expect(objectInstancePositions(puzzle, foot), {head, foot});
    });

    test(
      'given two beds side by side, then each resolves only its own cells',
      () {
        const leftHead = CellPosition(column: 0, row: 0);
        const leftFoot = CellPosition(column: 0, row: 1);
        const rightHead = CellPosition(column: 1, row: 0);
        const rightFoot = CellPosition(column: 1, row: 1);
        final puzzle = _puzzleWithCells(
          columnCount: 2,
          rowCount: 2,
          overrides: {
            leftHead: const Cell(
              roomDefinitionId: 0,
              roomId: 0,
              objectType: ObjectType.bed,
              objectOrientation: CardinalDirection.south,
              objectPartIndex: 0,
            ),
            leftFoot: const Cell(
              roomDefinitionId: 0,
              roomId: 0,
              objectType: ObjectType.bed,
              objectOrientation: CardinalDirection.south,
              objectPartIndex: 1,
            ),
            rightHead: const Cell(
              roomDefinitionId: 0,
              roomId: 0,
              objectType: ObjectType.bed,
              objectOrientation: CardinalDirection.south,
              objectPartIndex: 0,
            ),
            rightFoot: const Cell(
              roomDefinitionId: 0,
              roomId: 0,
              objectType: ObjectType.bed,
              objectOrientation: CardinalDirection.south,
              objectPartIndex: 1,
            ),
          },
        );

        expect(objectInstancePositions(puzzle, leftFoot), {leftHead, leftFoot});
        expect(objectInstancePositions(puzzle, rightHead), {
          rightHead,
          rightFoot,
        });
      },
    );

    test(
      'given two beds end to end, then each resolves only its own cells',
      () {
        const topHead = CellPosition(column: 0, row: 0);
        const topFoot = CellPosition(column: 0, row: 1);
        const bottomHead = CellPosition(column: 0, row: 2);
        const bottomFoot = CellPosition(column: 0, row: 3);
        final puzzle = _puzzleWithCells(
          columnCount: 1,
          rowCount: 4,
          overrides: {
            topHead: const Cell(
              roomDefinitionId: 0,
              roomId: 0,
              objectType: ObjectType.bed,
              objectOrientation: CardinalDirection.south,
              objectPartIndex: 0,
            ),
            topFoot: const Cell(
              roomDefinitionId: 0,
              roomId: 0,
              objectType: ObjectType.bed,
              objectOrientation: CardinalDirection.south,
              objectPartIndex: 1,
            ),
            bottomHead: const Cell(
              roomDefinitionId: 0,
              roomId: 0,
              objectType: ObjectType.bed,
              objectOrientation: CardinalDirection.south,
              objectPartIndex: 0,
            ),
            bottomFoot: const Cell(
              roomDefinitionId: 0,
              roomId: 0,
              objectType: ObjectType.bed,
              objectOrientation: CardinalDirection.south,
              objectPartIndex: 1,
            ),
          },
        );

        expect(objectInstancePositions(puzzle, topFoot), {topHead, topFoot});
        expect(objectInstancePositions(puzzle, bottomHead), {
          bottomHead,
          bottomFoot,
        });
      },
    );

    test('given a broken single-cell bed, then it returns only that cell', () {
      const orphanHead = CellPosition(column: 0, row: 0);
      final puzzle = _puzzleWithCells(
        columnCount: 2,
        rowCount: 2,
        overrides: {
          orphanHead: const Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.south,
            objectPartIndex: 0,
          ),
        },
      );

      expect(objectInstancePositions(puzzle, orphanHead), {orphanHead});
    });

    test('given a bed whose partner cell is in another room, then it returns '
        'only the queried cell', () {
      const head = CellPosition(column: 0, row: 0);
      const foot = CellPosition(column: 0, row: 1);
      final puzzle = _puzzleWithCells(
        columnCount: 1,
        rowCount: 2,
        overrides: {
          head: const Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.south,
            objectPartIndex: 0,
          ),
          foot: const Cell(
            roomDefinitionId: 1,
            roomId: 1,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.south,
            objectPartIndex: 1,
          ),
        },
      );

      expect(objectInstancePositions(puzzle, head), {head});
    });
  });
}
