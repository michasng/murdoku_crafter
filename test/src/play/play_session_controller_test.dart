import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/play/index.dart';

import '../solver/build_test_puzzle.dart';

const _topLeft = CellPosition(column: 0, row: 0);
const _topRight = CellPosition(column: 3, row: 0);
const _middle = CellPosition(column: 1, row: 1);
const _emptyCell = CellPosition(column: 3, row: 1);
const _table = CellPosition(column: 2, row: 2);
const _bottomLeft = CellPosition(column: 0, row: 2);

/// A 4 by 3 map with one empty cell and one table.
final _puzzle = buildTestPuzzle(
  areaRows: ['aaaa', 'aab.', 'aaaa'],
  objects: {_table: ObjectType.table},
  characters: [anton(), bianka(), otto],
);

const _antonSolvedCell = CellPosition(column: 1, row: 1);
const _biankaSolvedCell = CellPosition(column: 2, row: 2);
const _ottoSolvedCell = CellPosition(column: 0, row: 0);

/// A valid 3 by 3 puzzle whose solution puts Otto and Anton alone in the
/// top left area.
final _solvedPuzzle =
    buildTestPuzzle(
      areaRows: ['aab', 'aab', 'ccc'],
      characters: [anton(), bianka(), otto],
    ).copyWith(
      status: PuzzleStatus.valid,
      solution: () => const Solution({
        antonId: _antonSolvedCell,
        biankaId: _biankaSolvedCell,
        ottoId: _ottoSolvedCell,
      }),
    );

void main() {
  group('PlaySessionController', () {
    late PlaySessionController controller;
    late int notificationCount;

    setUp(() {
      controller = PlaySessionController(puzzle: _puzzle);
      notificationCount = 0;
      controller.addListener(() => notificationCount++);
    });

    void placeAt(int characterId, CellPosition position) {
      controller
        ..selectTool(PlayCharacterTool(characterId))
        ..holdCell(position);
    }

    test('then the first character is the selected tool', () {
      expect(controller.selectedTool, const PlayCharacterTool(antonId));
    });

    test('when a tool is selected, then it is the selected tool', () {
      controller.selectTool(const ExclusionTool());

      expect(controller.selectedTool, const ExclusionTool());
      expect(notificationCount, 1);
    });

    group('given a character is selected', () {
      test('when a cell is tapped, then it shows its candidate mark', () {
        controller.tapCell(_middle);

        expect(controller.candidateMarks, {
          _middle: [anton()],
        });
        expect(notificationCount, 1);
      });

      test('when a cell is tapped twice, then its candidate mark is gone', () {
        controller
          ..tapCell(_middle)
          ..tapCell(_middle);

        expect(controller.candidateMarks, isEmpty);
      });

      test('when another character marks the same cell, then both show', () {
        controller
          ..selectTool(const PlayCharacterTool(biankaId))
          ..tapCell(_middle)
          ..selectTool(const PlayCharacterTool(antonId))
          ..tapCell(_middle);

        expect(controller.candidateMarks, {
          _middle: [anton(), bianka()],
        });
      });

      test(
        'when a non-occupiable object is tapped, then nothing is marked',
        () {
          controller.tapCell(_table);

          expect(controller.candidateMarks, isEmpty);
          expect(notificationCount, 0);
        },
      );

      test('when a cell is held, then the character is placed there', () {
        controller.holdCell(_middle);

        expect(controller.placements, {_middle: anton()});
        expect(notificationCount, 1);
      });
    });

    group('given a character is placed', () {
      setUp(() => placeAt(antonId, _topLeft));

      test('then the other cells of its row and column are blocked', () {
        expect(controller.blockedCells, {
          const CellPosition(column: 1, row: 0),
          const CellPosition(column: 2, row: 0),
          _topRight,
          const CellPosition(column: 0, row: 1),
          _bottomLeft,
        });
      });

      test('when it is placed elsewhere, then it moves', () {
        controller.holdCell(_middle);

        expect(controller.placements, {_middle: anton()});
      });

      test('when it is placed on a cell blocked only by itself, then it '
          'moves', () {
        controller.holdCell(_topRight);

        expect(controller.placements, {_topRight: anton()});
      });

      test('when another character is placed on its cell, then it is '
          'refused', () {
        placeAt(biankaId, _topLeft);

        expect(controller.placements, {_topLeft: anton()});
      });

      test('when another character is placed on a blocked cell, then it is '
          'refused', () {
        placeAt(biankaId, _topRight);

        expect(controller.placements, {_topLeft: anton()});
      });

      test('when a blocked cell is tapped, then nothing is marked', () {
        controller.selectTool(const PlayCharacterTool(biankaId));
        notificationCount = 0;

        controller.tapCell(_topRight);
        controller.selectTool(const ExclusionTool());
        controller.tapCell(_topRight);

        expect(controller.candidateMarks, isEmpty);
        expect(controller.exclusionMarks, isEmpty);
        expect(notificationCount, 1);
      });

      test('when the eraser is used on it, then it is removed', () {
        controller
          ..selectTool(const PlayEraserTool())
          ..tapCell(_topLeft);

        expect(controller.placements, isEmpty);
        expect(controller.blockedCells, isEmpty);
      });

      test('when the eraser is used on a blocked cell, then it stays '
          'blocked', () {
        controller
          ..selectTool(const PlayEraserTool())
          ..tapCell(_topRight);

        expect(controller.placements, {_topLeft: anton()});
        expect(controller.blockedCells, contains(_topRight));
      });
    });

    test('when a character is placed, then candidate marks in its row, '
        'column and cell are removed', () {
      controller
        ..tapCell(_topRight)
        ..tapCell(_middle)
        ..selectTool(const PlayCharacterTool(biankaId))
        ..tapCell(_topLeft);

      placeAt(antonId, _topLeft);

      expect(controller.candidateMarks, {
        _middle: [anton()],
      });
    });

    group('when a character is placed on', () {
      for (final (description, position) in [
        ('a non-occupiable object', _table),
        ('an empty cell', _emptyCell),
      ]) {
        test('$description, then it is refused', () {
          placeAt(antonId, position);

          expect(controller.placements, isEmpty);
        });
      }
    });

    group('given the exclusion tool is selected', () {
      setUp(() => controller.selectTool(const ExclusionTool()));

      test('when a cell is tapped, then it shows an exclusion mark', () {
        controller.tapCell(_topRight);

        expect(controller.exclusionMarks, {_topRight});
      });

      test('when a cell is tapped twice, then its exclusion mark is gone', () {
        controller
          ..tapCell(_topRight)
          ..tapCell(_topRight);

        expect(controller.exclusionMarks, isEmpty);
      });

      test('when an empty cell is tapped, then nothing is marked', () {
        controller.tapCell(_emptyCell);

        expect(controller.exclusionMarks, isEmpty);
      });

      group('given a marked cell becomes blocked', () {
        setUp(() {
          controller.tapCell(_topRight);
          placeAt(antonId, _topLeft);
        });

        test('then its mark is hidden', () {
          expect(controller.exclusionMarks, isEmpty);
        });

        test('when the placement is erased, then its mark comes back', () {
          controller
            ..selectTool(const PlayEraserTool())
            ..tapCell(_topLeft);

          expect(controller.exclusionMarks, {_topRight});
        });
      });

      test('when the eraser is used on a marked cell, then the mark is '
          'removed', () {
        controller
          ..tapCell(_topRight)
          ..selectTool(const PlayEraserTool())
          ..tapCell(_topRight);

        expect(controller.exclusionMarks, isEmpty);
      });
    });

    group('given a valid puzzle', () {
      setUp(() {
        controller = PlaySessionController(puzzle: _solvedPuzzle);
        notificationCount = 0;
        controller.addListener(() => notificationCount++);
      });

      void placeAll({
        required CellPosition antonCell,
        required CellPosition biankaCell,
      }) {
        placeAt(antonId, antonCell);
        placeAt(biankaId, biankaCell);
        placeAt(ottoId, _ottoSolvedCell);
      }

      test('then it cannot be submitted', () {
        expect(controller.canSubmit, isFalse);
      });

      test('given not every character is placed, then it cannot be '
          'submitted', () {
        placeAt(antonId, _antonSolvedCell);
        placeAt(ottoId, _ottoSolvedCell);

        expect(controller.canSubmit, isFalse);
      });

      group('given every character is placed correctly', () {
        setUp(
          () => placeAll(
            antonCell: _antonSolvedCell,
            biankaCell: _biankaSolvedCell,
          ),
        );

        test('then it can be submitted', () {
          expect(controller.canSubmit, isTrue);
        });

        test('when it is submitted, then every character is correct and '
            'the murderer is revealed', () {
          notificationCount = 0;

          controller.submit();

          expect(
            controller.submissionResult,
            SubmissionResult(
              verdicts: [
                CharacterVerdict(character: anton(), isCorrect: true),
                CharacterVerdict(character: bianka(), isCorrect: true),
                const CharacterVerdict(character: otto, isCorrect: true),
              ],
              murderer: anton(),
            ),
          );
          expect(controller.submissionResult?.isCorrect, isTrue);
          expect(controller.canSubmit, isFalse);
          expect(notificationCount, 1);
        });
      });

      group('given a wrong submission', () {
        setUp(() {
          placeAll(antonCell: _biankaSolvedCell, biankaCell: _antonSolvedCell);
          controller.submit();
        });

        test('then each misplaced character is incorrect and no murderer '
            'is revealed', () {
          expect(
            controller.submissionResult,
            SubmissionResult(
              verdicts: [
                CharacterVerdict(character: anton(), isCorrect: false),
                CharacterVerdict(character: bianka(), isCorrect: false),
                const CharacterVerdict(character: otto, isCorrect: true),
              ],
              murderer: null,
            ),
          );
          expect(controller.submissionResult?.isCorrect, isFalse);
        });

        test('then the map cannot be changed', () {
          controller
            ..selectTool(const PlayEraserTool())
            ..tapCell(_ottoSolvedCell);
          placeAt(antonId, const CellPosition(column: 2, row: 0));

          expect(controller.placements, hasLength(3));
        });

        test('when the player keeps trying, then the result is gone and '
            'the placements stay', () {
          notificationCount = 0;

          controller.keepTrying();

          expect(controller.submissionResult, isNull);
          expect(controller.placements, {
            _biankaSolvedCell: anton(),
            _antonSolvedCell: bianka(),
            _ottoSolvedCell: otto,
          });
          expect(notificationCount, 1);
        });

        test('when the player starts over, then the result and placements are '
            'gone', () {
          controller.startOver();

          expect(controller.submissionResult, isNull);
          expect(controller.placements, isEmpty);
          expect(controller.selectedTool, const PlayCharacterTool(antonId));
        });
      });
    });
  });
}
