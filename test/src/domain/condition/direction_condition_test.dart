import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

import '../../solver/build_test_puzzle.dart';

void main() {
  group('DirectionCondition', () {
    final mapFacts = MapFacts(
      buildTestPuzzle(
        roomRows: ['aaaaa', 'aaaaa', 'aaaaa', 'aaaaa', 'aaaaa'],
        characters: [anton(), bianka(), carla(), dora(), otto],
      ),
    );
    const ownerCell = CellPosition(column: 2, row: 2);
    const northCell = CellPosition(column: 1, row: 0);
    const southCell = CellPosition(column: 1, row: 4);

    Truth evaluateCondition({
      required PersonReference person,
      Set<CellPosition>? antonCells,
      Set<CellPosition>? biankaCells,
      Set<CellPosition>? carlaCells,
      Set<CellPosition>? doraCells,
      Set<CellPosition>? ottoCells,
    }) =>
        DirectionCondition(
          directions: const {CardinalDirection.north},
          person: person,
          isUnique: false,
        ).evaluate(
          owner: anton(),
          cell: ownerCell,
          mapFacts: mapFacts,
          options: {
            antonId: ?antonCells,
            biankaId: ?biankaCells,
            carlaId: ?carlaCells,
            doraId: ?doraCells,
            ottoId: ?ottoCells,
          },
        );

    group('given the clue names a woman', () {
      test('given a woman is south of the owner, then the clue holds', () {
        expect(
          evaluateCondition(
            person: const AnyPersonOfGender(Gender.woman),
            biankaCells: {southCell},
          ),
          Truth.yes,
        );
      });

      test('given every woman is north of the owner, then the clue fails', () {
        expect(
          evaluateCondition(
            person: const AnyPersonOfGender(Gender.woman),
            biankaCells: {northCell},
            carlaCells: {northCell},
            doraCells: {northCell},
          ),
          Truth.no,
        );
      });

      test('given a woman could be north or south of the owner, then the '
          'clue is undecided', () {
        expect(
          evaluateCondition(
            person: const AnyPersonOfGender(Gender.woman),
            biankaCells: {northCell, southCell},
            carlaCells: {northCell},
            doraCells: {northCell},
          ),
          Truth.unknown,
        );
      });
    });

    group('given the clue names a man', () {
      test('given the victim is south of the owner, then the clue holds', () {
        expect(
          evaluateCondition(
            person: const AnyPersonOfGender(Gender.man),
            ottoCells: {southCell},
          ),
          Truth.yes,
        );
      });

      test('given only the owner could be south of himself, then the clue '
          'fails', () {
        expect(
          evaluateCondition(
            person: const AnyPersonOfGender(Gender.man),
            antonCells: {southCell},
            ottoCells: {northCell},
          ),
          Truth.no,
        );
      });
    });

    group('given the clue references a bed', () {
      Puzzle puzzleWithCells(Map<CellPosition, Cell> cellOverrides) {
        final base = buildTestPuzzle(
          roomRows: ['aaaa', 'aaaa', 'aaaa', 'aaaa'],
          characters: [anton(), otto],
        );
        return base.copyWith(
          cells: [
            for (final position in base.positions)
              cellOverrides[position] ?? base.cellAt(position),
          ],
        );
      }

      Cell bedPart(
        int partIndex, {
        CardinalDirection orientation = CardinalDirection.south,
      }) => Cell(
        roomDefinitionId: 0,
        roomId: 0,
        objectType: ObjectType.bed,
        objectOrientation: orientation,
        objectPartIndex: partIndex,
      );

      Truth evaluateBedDirection({
        required MapFacts facts,
        required CellPosition cell,
        required Set<CardinalDirection> directions,
      }) =>
          DirectionCondition(
            directions: directions,
            objectType: ObjectType.bed,
            isUnique: false,
          ).evaluate(
            owner: anton(),
            cell: cell,
            mapFacts: facts,
            options: const {},
          );

      test('given the owner stands on a bed, then they are not in any '
          'direction of that same bed', () {
        const verticalHead = CellPosition(column: 1, row: 1);
        const verticalFoot = CellPosition(column: 1, row: 2);
        final verticalFacts = MapFacts(
          puzzleWithCells({verticalHead: bedPart(0), verticalFoot: bedPart(1)}),
        );
        const horizontalHead = CellPosition(column: 1, row: 1);
        const horizontalFoot = CellPosition(column: 2, row: 1);
        final horizontalFacts = MapFacts(
          puzzleWithCells({
            horizontalHead: bedPart(0, orientation: CardinalDirection.east),
            horizontalFoot: bedPart(1, orientation: CardinalDirection.east),
          }),
        );

        expect(
          evaluateBedDirection(
            facts: verticalFacts,
            cell: verticalHead,
            directions: const {CardinalDirection.north},
          ),
          Truth.no,
        );
        expect(
          evaluateBedDirection(
            facts: verticalFacts,
            cell: verticalFoot,
            directions: const {CardinalDirection.south},
          ),
          Truth.no,
        );
        expect(
          evaluateBedDirection(
            facts: horizontalFacts,
            cell: horizontalHead,
            directions: const {CardinalDirection.west},
          ),
          Truth.no,
        );
        expect(
          evaluateBedDirection(
            facts: horizontalFacts,
            cell: horizontalFoot,
            directions: const {CardinalDirection.east},
          ),
          Truth.no,
        );
      });

      test('given the owner stands on one bed and another bed lies in that '
          'direction, then the clue holds', () {
        const firstHead = CellPosition(column: 0, row: 0);
        const firstFoot = CellPosition(column: 0, row: 1);
        const secondHead = CellPosition(column: 2, row: 2);
        const secondFoot = CellPosition(column: 2, row: 3);
        final facts = MapFacts(
          puzzleWithCells({
            firstHead: bedPart(0),
            firstFoot: bedPart(1),
            secondHead: bedPart(0),
            secondFoot: bedPart(1),
          }),
        );

        expect(
          evaluateBedDirection(
            facts: facts,
            cell: firstHead,
            directions: const {CardinalDirection.north, CardinalDirection.west},
          ),
          Truth.yes,
        );
        expect(
          evaluateBedDirection(
            facts: facts,
            cell: secondFoot,
            directions: const {CardinalDirection.south, CardinalDirection.east},
          ),
          Truth.yes,
        );
      });

      test('given the owner stands off a bed, then either half can satisfy '
          'the direction', () {
        const head = CellPosition(column: 1, row: 1);
        const foot = CellPosition(column: 1, row: 2);
        final facts = MapFacts(
          puzzleWithCells({head: bedPart(0), foot: bedPart(1)}),
        );

        expect(
          evaluateBedDirection(
            facts: facts,
            cell: const CellPosition(column: 0, row: 1),
            directions: const {CardinalDirection.north, CardinalDirection.west},
          ),
          Truth.yes,
        );
        expect(
          evaluateBedDirection(
            facts: facts,
            cell: const CellPosition(column: 0, row: 2),
            directions: const {CardinalDirection.south, CardinalDirection.west},
          ),
          Truth.yes,
        );
        expect(
          evaluateBedDirection(
            facts: facts,
            cell: const CellPosition(column: 1, row: 0),
            directions: const {CardinalDirection.south},
          ),
          Truth.no,
        );
      });

      test(
        'given an incomplete bed, then evaluation completes without error',
        () {
          const brokenHead = CellPosition(column: 1, row: 1);
          final missingPartner = MapFacts(
            puzzleWithCells({brokenHead: bedPart(0)}),
          );
          final missingMetadata = MapFacts(
            puzzleWithCells({
              brokenHead: const Cell(
                roomDefinitionId: 0,
                roomId: 0,
                objectType: ObjectType.bed,
              ),
            }),
          );

          expect(
            evaluateBedDirection(
              facts: missingPartner,
              cell: brokenHead,
              directions: const {CardinalDirection.north},
            ),
            Truth.no,
          );
          expect(
            evaluateBedDirection(
              facts: missingPartner,
              cell: const CellPosition(column: 1, row: 0),
              directions: const {CardinalDirection.north},
            ),
            Truth.yes,
          );
          expect(
            evaluateBedDirection(
              facts: missingMetadata,
              cell: brokenHead,
              directions: const {CardinalDirection.south},
            ),
            Truth.no,
          );
          expect(
            evaluateBedDirection(
              facts: missingMetadata,
              cell: const CellPosition(column: 1, row: 2),
              directions: const {CardinalDirection.south},
            ),
            Truth.yes,
          );
        },
      );
    });

    group('given the clue references a border object', () {
      Truth evaluateBorderDirection({
        required MapFacts facts,
        required CellPosition cell,
        required ObjectType objectType,
        required Set<CardinalDirection> directions,
      }) =>
          DirectionCondition(
            directions: directions,
            objectType: objectType,
            isUnique: false,
          ).evaluate(
            owner: anton(),
            cell: cell,
            mapFacts: facts,
            options: const {},
          );

      test('given a horizontal inner border object, then cells on either side '
          'including those directly in front satisfy strict directions from '
          'its midpoint', () {
        final base = buildTestPuzzle(
          roomRows: ['aaa', 'aaa', 'bbb', 'bbb'],
          characters: [anton(), otto],
        );
        final facts = MapFacts(
          base.copyWith(
            borderObjects: {
              const BorderEdge.horizontal(columnIndex: 1, nextRowIndex: 2):
                  ObjectType.window,
            },
          ),
        );

        expect(
          evaluateBorderDirection(
            facts: facts,
            cell: const CellPosition(column: 1, row: 1),
            objectType: ObjectType.window,
            directions: const {CardinalDirection.north},
          ),
          Truth.yes,
        );
        expect(
          evaluateBorderDirection(
            facts: facts,
            cell: const CellPosition(column: 1, row: 1),
            objectType: ObjectType.window,
            directions: const {CardinalDirection.west},
          ),
          Truth.no,
        );
        expect(
          evaluateBorderDirection(
            facts: facts,
            cell: const CellPosition(column: 1, row: 1),
            objectType: ObjectType.window,
            directions: const {CardinalDirection.east},
          ),
          Truth.no,
        );
        expect(
          evaluateBorderDirection(
            facts: facts,
            cell: const CellPosition(column: 1, row: 2),
            objectType: ObjectType.window,
            directions: const {CardinalDirection.south},
          ),
          Truth.yes,
        );
        expect(
          evaluateBorderDirection(
            facts: facts,
            cell: const CellPosition(column: 2, row: 1),
            objectType: ObjectType.window,
            directions: const {CardinalDirection.north, CardinalDirection.east},
          ),
          Truth.yes,
        );
        expect(
          evaluateBorderDirection(
            facts: facts,
            cell: const CellPosition(column: 0, row: 2),
            objectType: ObjectType.window,
            directions: const {CardinalDirection.south, CardinalDirection.west},
          ),
          Truth.yes,
        );
        expect(
          evaluateBorderDirection(
            facts: facts,
            cell: const CellPosition(column: 1, row: 1),
            objectType: ObjectType.window,
            directions: const {CardinalDirection.north, CardinalDirection.east},
          ),
          Truth.no,
        );
      });

      test('given a vertical inner border object, then cells on either side '
          'including those directly in front satisfy strict directions from '
          'its midpoint', () {
        final base = buildTestPuzzle(
          roomRows: ['aabb', 'aabb', 'aabb'],
          characters: [anton(), otto],
        );
        final facts = MapFacts(
          base.copyWith(
            borderObjects: {
              const BorderEdge.vertical(nextColumnIndex: 2, rowIndex: 1):
                  ObjectType.window,
            },
          ),
        );

        expect(
          evaluateBorderDirection(
            facts: facts,
            cell: const CellPosition(column: 1, row: 1),
            objectType: ObjectType.window,
            directions: const {CardinalDirection.west},
          ),
          Truth.yes,
        );
        expect(
          evaluateBorderDirection(
            facts: facts,
            cell: const CellPosition(column: 1, row: 1),
            objectType: ObjectType.window,
            directions: const {CardinalDirection.north},
          ),
          Truth.no,
        );
        expect(
          evaluateBorderDirection(
            facts: facts,
            cell: const CellPosition(column: 2, row: 1),
            objectType: ObjectType.window,
            directions: const {CardinalDirection.east},
          ),
          Truth.yes,
        );
        expect(
          evaluateBorderDirection(
            facts: facts,
            cell: const CellPosition(column: 1, row: 0),
            objectType: ObjectType.window,
            directions: const {CardinalDirection.north, CardinalDirection.west},
          ),
          Truth.yes,
        );
        expect(
          evaluateBorderDirection(
            facts: facts,
            cell: const CellPosition(column: 2, row: 2),
            objectType: ObjectType.window,
            directions: const {CardinalDirection.south, CardinalDirection.east},
          ),
          Truth.yes,
        );
      });

      test('given outer border objects, then cells inside the map are strictly '
          'in the inward direction from them', () {
        final base = buildTestPuzzle(
          roomRows: ['aaa', 'aaa', 'aaa'],
          characters: [anton(), otto],
        );
        final facts = MapFacts(
          base.copyWith(
            borderObjects: {
              const BorderEdge.horizontal(columnIndex: 1, nextRowIndex: 0):
                  ObjectType.window,
            },
          ),
        );
        final verticalFacts = MapFacts(
          base.copyWith(
            borderObjects: {
              const BorderEdge.vertical(nextColumnIndex: 0, rowIndex: 1):
                  ObjectType.window,
            },
          ),
        );

        expect(
          evaluateBorderDirection(
            facts: facts,
            cell: const CellPosition(column: 1, row: 0),
            objectType: ObjectType.window,
            directions: const {CardinalDirection.south},
          ),
          Truth.yes,
        );
        expect(
          evaluateBorderDirection(
            facts: facts,
            cell: const CellPosition(column: 1, row: 0),
            objectType: ObjectType.window,
            directions: const {CardinalDirection.north},
          ),
          Truth.no,
        );
        expect(
          evaluateBorderDirection(
            facts: facts,
            cell: const CellPosition(column: 2, row: 0),
            objectType: ObjectType.window,
            directions: const {CardinalDirection.south, CardinalDirection.east},
          ),
          Truth.yes,
        );
        expect(
          evaluateBorderDirection(
            facts: verticalFacts,
            cell: const CellPosition(column: 0, row: 1),
            objectType: ObjectType.window,
            directions: const {CardinalDirection.east},
          ),
          Truth.yes,
        );
        expect(
          evaluateBorderDirection(
            facts: verticalFacts,
            cell: const CellPosition(column: 0, row: 1),
            objectType: ObjectType.window,
            directions: const {CardinalDirection.west},
          ),
          Truth.no,
        );
        expect(
          evaluateBorderDirection(
            facts: verticalFacts,
            cell: const CellPosition(column: 0, row: 0),
            objectType: ObjectType.window,
            directions: const {CardinalDirection.north, CardinalDirection.east},
          ),
          Truth.yes,
        );
      });

      test('given multiple border objects of the same type, then the clue '
          'holds if any of them is in that direction', () {
        final base = buildTestPuzzle(
          roomRows: ['aaa', 'aaa', 'aaa'],
          characters: [anton(), otto],
        );
        final facts = MapFacts(
          base.copyWith(
            borderObjects: {
              const BorderEdge.horizontal(columnIndex: 0, nextRowIndex: 0):
                  ObjectType.window,
              const BorderEdge.horizontal(columnIndex: 2, nextRowIndex: 3):
                  ObjectType.window,
            },
          ),
        );

        expect(
          evaluateBorderDirection(
            facts: facts,
            cell: const CellPosition(column: 1, row: 1),
            objectType: ObjectType.window,
            directions: const {CardinalDirection.north, CardinalDirection.west},
          ),
          Truth.yes,
        );
        expect(
          evaluateBorderDirection(
            facts: facts,
            cell: const CellPosition(column: 1, row: 1),
            objectType: ObjectType.window,
            directions: const {CardinalDirection.south, CardinalDirection.east},
          ),
          Truth.yes,
        );
      });
    });
  });
}
