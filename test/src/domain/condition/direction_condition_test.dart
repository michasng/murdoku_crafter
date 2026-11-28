import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';

import '../../solver/build_test_puzzle.dart';

void main() {
  group('DirectionCondition', () {
    final mapFacts = MapFacts(
      buildTestPuzzle(
        areaRows: ['aaaaa', 'aaaaa', 'aaaaa', 'aaaaa', 'aaaaa'],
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
  });
}
