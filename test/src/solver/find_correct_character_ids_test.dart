import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/solver/index.dart';

import 'build_test_puzzle.dart';

const _topLeft = CellPosition(column: 0, row: 0);
const _middle = CellPosition(column: 1, row: 1);
const _bottomRight = CellPosition(column: 2, row: 2);

void main() {
  group('findCorrectCharacterIds', () {
    Puzzle puzzleOf(List<Character> characters) => buildTestPuzzle(
      roomRows: ['aab', 'aab', 'ccc'],
      characters: characters,
    );

    test('given every clue holds, then everyone is correct', () {
      final puzzle = puzzleOf([anton(inRowClue(1)), bianka(), otto]);

      final correct = findCorrectCharacterIds(puzzle, {
        antonId: _middle,
        biankaId: _bottomRight,
        ottoId: _topLeft,
      });

      expect(correct, {antonId, biankaId, ottoId});
    });

    test('given a clue fails, then only its owner is incorrect', () {
      final puzzle = puzzleOf([anton(inRowClue(0)), bianka(), otto]);

      final correct = findCorrectCharacterIds(puzzle, {
        antonId: _middle,
        biankaId: _bottomRight,
        ottoId: _topLeft,
      });

      expect(correct, {biankaId, ottoId});
    });

    test('given a unique condition also holds for another person, then both '
        'are incorrect', () {
      final puzzle = buildTestPuzzle(
        roomRows: ['aab', 'aab', 'ccc'],
        objects: {_middle: ObjectType.flower, _bottomRight: ObjectType.flower},
        characters: [
          anton(onObjectClue(ObjectType.flower, isUnique: true)),
          bianka(),
          otto,
        ],
      );

      final correct = findCorrectCharacterIds(puzzle, {
        antonId: _middle,
        biankaId: _bottomRight,
        ottoId: _topLeft,
      });

      expect(correct, {ottoId});
    });

    test('given two people share a row, then both are incorrect', () {
      final puzzle = puzzleOf([anton(), bianka(), otto]);

      final correct = findCorrectCharacterIds(puzzle, {
        antonId: _middle,
        biankaId: const CellPosition(column: 2, row: 1),
        ottoId: _topLeft,
      });

      expect(correct, {ottoId});
    });

    test('given the referenced person and an extra person share the owner\'s '
        'room, then the owner is correct', () {
      final puzzle = buildTestPuzzle(
        roomRows: ['aaaaa', 'aaaaa', 'aaaaa', 'bbbbb', 'bbbbb'],
        characters: [
          anton(
            Clue([
              AloneWithCondition(
                persons: const [NamedPerson(biankaId)],
                isNegated: true,
              ),
            ]),
          ),
          bianka(),
          carla(),
          dora(),
          otto,
        ],
      );

      final correct = findCorrectCharacterIds(puzzle, {
        antonId: const CellPosition(column: 0, row: 0),
        biankaId: const CellPosition(column: 1, row: 1),
        carlaId: const CellPosition(column: 2, row: 2),
        ottoId: const CellPosition(column: 3, row: 3),
        doraId: const CellPosition(column: 4, row: 4),
      });

      expect(correct, {antonId, biankaId, carlaId, ottoId, doraId});
    });

    test('given only the referenced person shares the owner\'s room, then '
        'the owner is incorrect', () {
      final puzzle = buildTestPuzzle(
        roomRows: ['aaaaa', 'aaaaa', 'bbbbb', 'bbbbb', 'bbbbb'],
        characters: [
          anton(
            Clue([
              AloneWithCondition(
                persons: const [NamedPerson(biankaId)],
                isNegated: true,
              ),
            ]),
          ),
          bianka(),
          carla(),
          otto,
        ],
      );

      final correct = findCorrectCharacterIds(puzzle, {
        antonId: const CellPosition(column: 0, row: 0),
        biankaId: const CellPosition(column: 1, row: 1),
        carlaId: const CellPosition(column: 2, row: 2),
        ottoId: const CellPosition(column: 3, row: 3),
      });

      expect(correct, {biankaId, carlaId, ottoId});
    });

    group('given the puzzle has a unique solution', () {
      test('when every person is on their solution cell, then everyone is '
          'correct', () {
        final puzzle = puzzleOf([anton(inRowClue(1)), bianka(), otto]).copyWith(
          status: PuzzleStatus.valid,
          solution: () => const Solution({
            antonId: _middle,
            biankaId: _bottomRight,
            ottoId: _topLeft,
          }),
        );

        final correct = findCorrectCharacterIds(puzzle, {
          antonId: _middle,
          biankaId: _bottomRight,
          ottoId: _topLeft,
        });

        expect(correct, {antonId, biankaId, ottoId});
      });

      test('when two persons are swapped and one clue still holds in the wrong '
          'cell, then both swapped persons are incorrect', () {
        final puzzle = puzzleOf([anton(inRowClue(1)), bianka(), otto]).copyWith(
          status: PuzzleStatus.valid,
          solution: () => const Solution({
            antonId: _middle,
            biankaId: _bottomRight,
            ottoId: _topLeft,
          }),
        );

        final correct = findCorrectCharacterIds(puzzle, {
          antonId: _bottomRight,
          biankaId: _middle,
          ottoId: _topLeft,
        });

        expect(correct, {ottoId});
      });

      test('when a person is on their solution cell but another misplaced '
          'person breaks their relational clue, then the correctly placed '
          'person is still correct', () {
        final puzzle =
            puzzleOf([
              anton(directionClue(CardinalDirection.south, biankaId)),
              bianka(),
              otto,
            ]).copyWith(
              status: PuzzleStatus.valid,
              solution: () => const Solution({
                antonId: _middle,
                biankaId: _topLeft,
                ottoId: _bottomRight,
              }),
            );

        final correct = findCorrectCharacterIds(puzzle, {
          antonId: _middle,
          biankaId: _bottomRight,
          ottoId: _topLeft,
        });

        expect(correct, {antonId});
      });

      test('when a person is not placed, then they are incorrect', () {
        final puzzle = puzzleOf([anton(inRowClue(1)), bianka(), otto]).copyWith(
          status: PuzzleStatus.valid,
          solution: () => const Solution({
            antonId: _middle,
            biankaId: _bottomRight,
            ottoId: _topLeft,
          }),
        );

        final correct = findCorrectCharacterIds(puzzle, {
          antonId: _middle,
          ottoId: _topLeft,
        });

        expect(correct, {antonId, ottoId});
      });
    });
  });
}
