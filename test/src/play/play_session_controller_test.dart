import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/map/index.dart';
import 'package:murdoku_crafter/src/play/index.dart';

import '../solver/build_test_puzzle.dart';
import 'solved_test_puzzle.dart';

const _topLeft = CellPosition(column: 0, row: 0);
const _topRight = CellPosition(column: 3, row: 0);
const _middle = CellPosition(column: 1, row: 1);
const _emptyCell = CellPosition(column: 3, row: 1);
const _table = CellPosition(column: 2, row: 2);
const _bottomLeft = CellPosition(column: 0, row: 2);

final _puzzle = buildTestPuzzle(
  roomRows: ['aaaa', 'aab.', 'aaaa'],
  objects: {_table: ObjectType.cactus},
  characters: [anton(), bianka(), otto],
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

      test('when the eraser is used on a cell with candidate marks, then all '
          'candidate marks are removed at once', () {
        controller
          ..selectTool(const PlayCharacterTool(antonId))
          ..tapCell(_middle)
          ..selectTool(const PlayCharacterTool(biankaId))
          ..tapCell(_middle)
          ..selectTool(const PlayEraserTool())
          ..tapCell(_middle);

        expect(controller.candidateMarks, isEmpty);
      });

      test('when the eraser is used on a cell with both an exclusion mark and '
          'candidate marks, then the exclusion mark is removed first and all '
          'candidate marks on the next tap', () {
        controller
          ..selectTool(const PlayCharacterTool(antonId))
          ..tapCell(_middle)
          ..selectTool(const PlayCharacterTool(biankaId))
          ..tapCell(_middle)
          ..selectTool(const ExclusionTool())
          ..tapCell(_middle)
          ..selectTool(const PlayEraserTool())
          ..tapCell(_middle);

        expect(controller.exclusionMarks, isEmpty);
        expect(controller.candidateMarks, {
          _middle: [anton(), bianka()],
        });

        controller.tapCell(_middle);

        expect(controller.candidateMarks, isEmpty);
      });
    });

    group('cursor preview', () {
      group('given a character is selected', () {
        test('when a markable cell is hovered, then their candidate mark is '
            'previewed, never their placement', () {
          expect(
            controller.cursorPreviewAt(_middle),
            CursorPreview({
              _middle: CellCursorPreview(
                placed: {const CandidateInitialVisual(antonId)},
              ),
            }),
          );
        });

        test('when a cell already holding their candidate mark is hovered, '
            'then taking it back is previewed', () {
          controller.tapCell(_middle);

          expect(
            controller.cursorPreviewAt(_middle),
            CursorPreview({
              _middle: CellCursorPreview(
                erased: {const CandidateInitialVisual(antonId)},
              ),
            }),
          );
        });

        test('when a non-occupiable cell is hovered, then nothing is '
            'previewed', () {
          expect(controller.cursorPreviewAt(_table), CursorPreview.none);
        });

        test('when an empty cell is hovered, then nothing is previewed', () {
          expect(controller.cursorPreviewAt(_emptyCell), CursorPreview.none);
        });
      });

      group('given a character is placed', () {
        setUp(() => placeAt(antonId, _topLeft));

        test('when their own cell is hovered, then nothing is previewed', () {
          expect(controller.cursorPreviewAt(_topLeft), CursorPreview.none);
        });

        test('when a blocked cell is hovered, then nothing is previewed', () {
          expect(controller.cursorPreviewAt(_topRight), CursorPreview.none);
        });
      });
      group('given the exclusion tool is selected', () {
        setUp(() => controller.selectTool(const ExclusionTool()));

        test('when a free cell is hovered, then the exclusion mark is '
            'previewed', () {
          expect(
            controller.cursorPreviewAt(_topRight),
            CursorPreview({
              _topRight: CellCursorPreview(
                placed: {const ExclusionIconVisual()},
              ),
            }),
          );
        });

        test('when a cell already holding an exclusion mark is hovered, '
            'then taking it back is previewed', () {
          controller.tapCell(_topRight);

          expect(
            controller.cursorPreviewAt(_topRight),
            CursorPreview({
              _topRight: CellCursorPreview(
                erased: {const ExclusionIconVisual()},
              ),
            }),
          );
        });

        test('when a cell with a placed person is hovered, then nothing is '
            'previewed', () {
          placeAt(antonId, _topLeft);

          expect(controller.cursorPreviewAt(_topLeft), CursorPreview.none);
        });
      });

      group('given the eraser is selected', () {
        setUp(() => controller.selectTool(const PlayEraserTool()));

        test('when a cell with a placed person is hovered, then their removal '
            'is previewed', () {
          placeAt(antonId, _topLeft);
          controller.selectTool(const PlayEraserTool());

          expect(
            controller.cursorPreviewAt(_topLeft),
            CursorPreview({
              _topLeft: CellCursorPreview(
                erased: {const PersonTokenVisual(antonId)},
              ),
            }),
          );
        });

        test('when a cell with an exclusion mark is hovered, then its '
            'removal is previewed', () {
          controller
            ..selectTool(const ExclusionTool())
            ..tapCell(_topRight)
            ..selectTool(const PlayEraserTool());

          expect(
            controller.cursorPreviewAt(_topRight),
            CursorPreview({
              _topRight: CellCursorPreview(
                erased: {const ExclusionIconVisual()},
              ),
            }),
          );
        });

        test('when a cell with a placed person and an exclusion mark is '
            'hovered, then both removals are previewed', () {
          controller
            ..selectTool(const ExclusionTool())
            ..tapCell(_middle)
            ..selectTool(const PlayCharacterTool(antonId))
            ..holdCell(_middle)
            ..selectTool(const PlayEraserTool());

          expect(
            controller.cursorPreviewAt(_middle),
            CursorPreview({
              _middle: CellCursorPreview(
                erased: {
                  const PersonTokenVisual(antonId),
                  const ExclusionIconVisual(),
                },
              ),
            }),
          );
        });

        test('when a cell holding only candidate marks is hovered, then '
            'removing all of them is previewed', () {
          controller
            ..selectTool(const PlayCharacterTool(antonId))
            ..tapCell(_middle)
            ..selectTool(const PlayCharacterTool(biankaId))
            ..tapCell(_middle)
            ..selectTool(const PlayEraserTool());

          expect(
            controller.cursorPreviewAt(_middle),
            CursorPreview({
              _middle: CellCursorPreview(
                erased: {
                  const CandidateInitialVisual(antonId),
                  const CandidateInitialVisual(biankaId),
                },
              ),
            }),
          );
        });

        test('when a cell holding an exclusion mark and candidate marks is '
            'hovered, then only removing the exclusion mark is previewed', () {
          controller
            ..selectTool(const PlayCharacterTool(biankaId))
            ..tapCell(_middle)
            ..selectTool(const ExclusionTool())
            ..tapCell(_middle)
            ..selectTool(const PlayEraserTool());

          expect(
            controller.cursorPreviewAt(_middle),
            CursorPreview({
              _middle: CellCursorPreview(erased: {const ExclusionIconVisual()}),
            }),
          );
        });

        test('when a blocked cell is hovered, then nothing is previewed', () {
          placeAt(antonId, _topLeft);
          controller.selectTool(const PlayEraserTool());

          expect(controller.cursorPreviewAt(_topRight), CursorPreview.none);
        });
      });
    });

    group('given a valid puzzle', () {
      setUp(() {
        controller = PlaySessionController(puzzle: solvedTestPuzzle);
        notificationCount = 0;
        controller.addListener(() => notificationCount++);
      });

      void placeAll({
        required CellPosition antonCell,
        required CellPosition biankaCell,
      }) {
        placeAt(antonId, antonCell);
        placeAt(biankaId, biankaCell);
        placeAt(ottoId, ottoSolvedCell);
      }

      test('then it cannot be submitted', () {
        expect(controller.canSubmit, isFalse);
      });

      test('given not every character is placed, then it cannot be '
          'submitted', () {
        placeAt(antonId, antonSolvedCell);
        placeAt(ottoId, ottoSolvedCell);

        expect(controller.canSubmit, isFalse);
      });

      group('given every character is placed correctly', () {
        setUp(
          () => placeAll(
            antonCell: antonSolvedCell,
            biankaCell: biankaSolvedCell,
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
                CharacterVerdict(
                  character: anton(inRowClue(1)),
                  isCorrect: true,
                ),
                CharacterVerdict(
                  character: bianka(inRowClue(2)),
                  isCorrect: true,
                ),
                const CharacterVerdict(character: otto, isCorrect: true),
              ],
              murderer: anton(inRowClue(1)),
            ),
          );
          expect(controller.submissionResult?.isCorrect, isTrue);
          expect(controller.canSubmit, isFalse);
          expect(notificationCount, 1);
        });
      });

      group('given a wrong submission', () {
        setUp(() {
          placeAll(antonCell: biankaSolvedCell, biankaCell: antonSolvedCell);
          controller.submit();
        });

        test('then each misplaced character is incorrect and no murderer '
            'is revealed', () {
          expect(
            controller.submissionResult,
            SubmissionResult(
              verdicts: [
                CharacterVerdict(
                  character: anton(inRowClue(1)),
                  isCorrect: false,
                ),
                CharacterVerdict(
                  character: bianka(inRowClue(2)),
                  isCorrect: false,
                ),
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
            ..tapCell(ottoSolvedCell);
          placeAt(antonId, const CellPosition(column: 2, row: 0));

          expect(controller.placements, hasLength(3));
        });

        test('then no cell is previewed', () {
          controller.selectTool(const PlayEraserTool());

          expect(
            controller.cursorPreviewAt(ottoSolvedCell),
            CursorPreview.none,
          );
        });

        test('when the player keeps trying, then the result is gone and '
            'the placements stay', () {
          notificationCount = 0;

          controller.keepTrying();

          expect(controller.submissionResult, isNull);
          expect(controller.placements, {
            biankaSolvedCell: anton(inRowClue(1)),
            antonSolvedCell: bianka(inRowClue(2)),
            ottoSolvedCell: otto,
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

      test('when two persons are swapped and one misplaced person still '
          'satisfies their clue, then both swapped persons are incorrect', () {
        final puzzle =
            buildTestPuzzle(
              roomRows: ['aab', 'aab', 'ccc'],
              characters: [anton(inRowClue(1)), bianka(), otto],
            ).copyWith(
              status: PuzzleStatus.valid,
              solution: () => const Solution({
                antonId: antonSolvedCell,
                biankaId: biankaSolvedCell,
                ottoId: ottoSolvedCell,
              }),
            );
        controller = PlaySessionController(puzzle: puzzle);
        placeAll(antonCell: biankaSolvedCell, biankaCell: antonSolvedCell);

        controller.submit();

        expect(
          controller.submissionResult,
          SubmissionResult(
            verdicts: [
              CharacterVerdict(
                character: anton(inRowClue(1)),
                isCorrect: false,
              ),
              CharacterVerdict(character: bianka(), isCorrect: false),
              const CharacterVerdict(character: otto, isCorrect: true),
            ],
            murderer: null,
          ),
        );
      });
    });
  });
}
