import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/solver/index.dart';

import 'build_test_puzzle.dart';

const _topLeft = CellPosition(column: 0, row: 0);
const _middle = CellPosition(column: 1, row: 1);
const _bottomRight = CellPosition(column: 2, row: 2);

void main() {
  group('findCorrectCharacterIds', () {
    Puzzle puzzleOf(List<Character> characters) => buildTestPuzzle(
      areaRows: ['aab', 'aab', 'ccc'],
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
        areaRows: ['aab', 'aab', 'ccc'],
        objects: {_middle: ObjectType.chair, _bottomRight: ObjectType.chair},
        characters: [
          anton(onObjectClue(ObjectType.chair, isUnique: true)),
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
  });
}
