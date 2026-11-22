import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/solver/index.dart';

import 'build_test_puzzle.dart';

const _fullSizeLength = 12;
const _topLeft = CellPosition(column: 0, row: 0);
const _topRight = CellPosition(column: 1, row: 0);
const _bottomLeft = CellPosition(column: 0, row: 1);
const _bottomRight = CellPosition(column: 1, row: 1);

final _tablesOffDiagonal = {
  _topRight: ObjectType.table,
  _bottomLeft: ObjectType.table,
};

const _diagonal3By3Rows = ['abb', 'bbb', 'bbb'];
const _middle = CellPosition(column: 1, row: 1);
const _bottomRight3By3 = CellPosition(column: 2, row: 2);
final _tablesOff3By3Diagonal = {
  CellPosition(column: 1, row: 0): ObjectType.table,
  CellPosition(column: 2, row: 0): ObjectType.table,
  CellPosition(column: 0, row: 1): ObjectType.table,
  CellPosition(column: 2, row: 1): ObjectType.table,
  CellPosition(column: 0, row: 2): ObjectType.table,
  CellPosition(column: 1, row: 2): ObjectType.table,
};

final _fullSizeCast = [
  for (var id = 0; id < _fullSizeLength - 1; id++)
    Character(
      id: id,
      name: 'Figur $id',
      avatar: Avatar.standard,
      isVictim: false,
    ),
  const Character(
    id: _fullSizeLength - 1,
    name: 'Otto',
    avatar: Avatar.standard,
    isVictim: true,
  ),
];

SolverResult _solveWithAntonOnDiagonal(Clue clue) => solvePuzzle(
  buildTestPuzzle(
    areaRows: ['aa', 'aa'],
    objects: _tablesOffDiagonal,
    characters: [anton(clue), otto],
  ),
);

SolverResult _solve3By3Diagonal({Clue? antonClue, Clue? biankaClue}) =>
    solvePuzzle(
      buildTestPuzzle(
        areaRows: _diagonal3By3Rows,
        objects: _tablesOff3By3Diagonal,
        characters: [anton(antonClue), bianka(biankaClue), otto],
      ),
    );

Solution _solution({
  required CellPosition anton,
  required CellPosition otto,
  CellPosition? bianka,
}) => Solution({antonId: anton, ottoId: otto, biankaId: ?bianka});

void main() {
  group('solvePuzzle', () {
    test('given a room without clues, then it has two different solutions', () {
      final puzzle = buildTestPuzzle(
        areaRows: ['aa', 'aa'],
        characters: [anton(), otto],
      );

      final result = solvePuzzle(puzzle);

      expect(result.status, SolverStatus.multiple);
      expect(result.solutions, hasLength(2));
      expect(result.solutions.toSet(), hasLength(2));
      expect(
        result.solutions,
        everyElement(
          isIn([
            _solution(anton: _topLeft, otto: _bottomRight),
            _solution(anton: _bottomRight, otto: _topLeft),
            _solution(anton: _topRight, otto: _bottomLeft),
            _solution(anton: _bottomLeft, otto: _topRight),
          ]),
        ),
      );
    });

    test('given the two characters can only be in different areas, then it '
        'has no solution', () {
      final puzzle = buildTestPuzzle(
        areaRows: ['ab', 'ab'],
        characters: [anton(), otto],
      );

      final result = solvePuzzle(puzzle);

      expect(result.status, SolverStatus.none);
      expect(result.solutions, isEmpty);
    });

    test('given only a non-occupiable object breaks the symmetry, then the '
        'two remaining placements are the solutions', () {
      final result = solvePuzzle(
        buildTestPuzzle(
          areaRows: ['aa', 'aa'],
          objects: _tablesOffDiagonal,
          characters: [anton(), otto],
        ),
      );

      expect(result.status, SolverStatus.multiple);
      expect(result.solutions.toSet(), {
        _solution(anton: _topLeft, otto: _bottomRight),
        _solution(anton: _bottomRight, otto: _topLeft),
      });
    });

    group('given Anton is on a chair', () {
      test('then the only solution puts him on it', () {
        final result = solvePuzzle(
          buildTestPuzzle(
            areaRows: ['aa', 'aa'],
            objects: {..._tablesOffDiagonal, _topLeft: ObjectType.chair},
            characters: [
              anton(OnClue(objectType: ObjectType.chair, isOnlyPerson: false)),
              otto,
            ],
          ),
        );

        expect(result.status, SolverStatus.unique);
        expect(result.solutions, [
          _solution(anton: _topLeft, otto: _bottomRight),
        ]);
      });

      test('as the only person, then nobody else is on a chair', () {
        final result = solvePuzzle(
          buildTestPuzzle(
            areaRows: ['aa', 'aa'],
            objects: {
              _topLeft: ObjectType.chair,
              _topRight: ObjectType.chair,
              _bottomRight: ObjectType.chair,
            },
            characters: [
              anton(OnClue(objectType: ObjectType.chair, isOnlyPerson: true)),
              otto,
            ],
          ),
        );

        expect(result.status, SolverStatus.unique);
        expect(result.solutions, [
          _solution(anton: _topRight, otto: _bottomLeft),
        ]);
      });
    });

    test('given Anton is in row 2, then he is placed in it', () {
      final result = _solveWithAntonOnDiagonal(const InRowClue(row: 1));

      expect(result.solutions, [
        _solution(anton: _bottomRight, otto: _topLeft),
      ]);
    });

    test('given Anton is in column 1, then he is placed in it', () {
      final result = _solveWithAntonOnDiagonal(const InColumnClue(column: 0));

      expect(result.solutions, [
        _solution(anton: _topLeft, otto: _bottomRight),
      ]);
    });

    group('given Anton is in a direction of Otto', () {
      for (final (direction, antonPosition, ottoPosition) in [
        (CardinalDirection.north, _topLeft, _bottomRight),
        (CardinalDirection.south, _bottomRight, _topLeft),
        (CardinalDirection.west, _topLeft, _bottomRight),
        (CardinalDirection.east, _bottomRight, _topLeft),
      ]) {
        test('when it is ${direction.germanName}, then he is placed there', () {
          final result = _solveWithAntonOnDiagonal(
            DirectionClue(
              direction: direction,
              characterId: ottoId,
              isOnlyPerson: false,
            ),
          );

          expect(result.solutions, [
            _solution(anton: antonPosition, otto: ottoPosition),
          ]);
        });
      }

      test('as the only person, then nobody else is in that direction', () {
        final result = _solve3By3Diagonal(
          antonClue: const DirectionClue(
            direction: CardinalDirection.north,
            characterId: ottoId,
            isOnlyPerson: true,
          ),
        );

        expect(result.status, SolverStatus.unique);
        expect(result.solutions, [
          _solution(anton: _topLeft, otto: _middle, bianka: _bottomRight3By3),
        ]);
      });

      test('not as the only person, then others may be there too', () {
        final result = _solve3By3Diagonal(
          antonClue: const DirectionClue(
            direction: CardinalDirection.north,
            characterId: ottoId,
            isOnlyPerson: false,
          ),
        );

        expect(result.status, SolverStatus.multiple);
      });
    });

    group('given Anton is beside a plant', () {
      const plantRows = ['.aa', 'aaa'];
      final plant = {CellPosition(column: 2, row: 1): ObjectType.plant};

      test('then he is directly beside it', () {
        final result = solvePuzzle(
          buildTestPuzzle(
            areaRows: ['..a', 'aaa'],
            objects: {
              const CellPosition(column: 1, row: 1): ObjectType.table,
              ...plant,
            },
            characters: [
              anton(
                const BesideClue(
                  objectType: ObjectType.plant,
                  isOnlyPerson: false,
                ),
              ),
              otto,
            ],
          ),
        );

        expect(result.solutions, [
          _solution(
            anton: const CellPosition(column: 2, row: 0),
            otto: _bottomLeft,
          ),
        ]);
      });

      test('in another area, then it has no solution', () {
        final result = solvePuzzle(
          buildTestPuzzle(
            areaRows: ['ba', 'aa'],
            objects: {_topLeft: ObjectType.plant},
            characters: [
              anton(
                const BesideClue(
                  objectType: ObjectType.plant,
                  isOnlyPerson: false,
                ),
              ),
              otto,
            ],
          ),
        );

        expect(result.status, SolverStatus.none);
      });

      test('as the only person, then nobody else is beside a plant', () {
        final result = solvePuzzle(
          buildTestPuzzle(
            areaRows: plantRows,
            objects: plant,
            characters: [
              anton(
                const BesideClue(
                  objectType: ObjectType.plant,
                  isOnlyPerson: true,
                ),
              ),
              otto,
            ],
          ),
        );

        expect(result.solutions, [
          _solution(
            anton: const CellPosition(column: 2, row: 0),
            otto: _bottomLeft,
          ),
        ]);
      });
    });

    test(
      'given no clues, then the victim is alone with exactly one suspect',
      () {
        final result = _solve3By3Diagonal();

        expect(result.status, SolverStatus.multiple);
        expect(
          result.solutions,
          everyElement(
            isIn([
              _solution(
                anton: _topLeft,
                otto: _middle,
                bianka: _bottomRight3By3,
              ),
              _solution(
                anton: _topLeft,
                otto: _bottomRight3By3,
                bianka: _middle,
              ),
              _solution(
                bianka: _topLeft,
                otto: _middle,
                anton: _bottomRight3By3,
              ),
              _solution(
                bianka: _topLeft,
                otto: _bottomRight3By3,
                anton: _middle,
              ),
            ]),
          ),
        );
      },
    );

    test('given Anton is alone, then he is the only one in his area', () {
      final result = _solve3By3Diagonal(antonClue: const AloneClue());

      expect(result.solutions.toSet(), {
        _solution(anton: _topLeft, otto: _middle, bianka: _bottomRight3By3),
        _solution(anton: _topLeft, otto: _bottomRight3By3, bianka: _middle),
      });
    });

    test('given Anton and Bianka are both alone, then it has no solution', () {
      final result = _solve3By3Diagonal(
        antonClue: const AloneClue(),
        biankaClue: const AloneClue(),
      );

      expect(result.status, SolverStatus.none);
    });

    test(
      'given Anton is alone with Otto, then nobody else is in their area',
      () {
        final result = _solve3By3Diagonal(
          antonClue: const AloneWithClue(characterId: ottoId),
        );

        expect(result.solutions.toSet(), {
          _solution(anton: _middle, otto: _bottomRight3By3, bianka: _topLeft),
          _solution(anton: _bottomRight3By3, otto: _middle, bianka: _topLeft),
        });
      },
    );

    test('given Anton is alone with Bianka, then the victim is alone and it '
        'has no solution', () {
      final result = _solve3By3Diagonal(
        antonClue: const AloneWithClue(characterId: biankaId),
      );

      expect(result.status, SolverStatus.none);
    });

    group('deduction', () {
      void expectSolvedWithoutGuessBy(SolverResult result, String ruleName) {
        expect(result.status, SolverStatus.unique);
        expect(
          result.steps.map((step) => step.kind),
          isNot(contains(SolverStepKind.guess)),
        );
        expect(
          result.steps
              .where((step) => step.kind == SolverStepKind.deduction)
              .map((step) => step.ruleName),
          contains(ruleName),
        );
      }

      test('given Anton is north of Otto, then clue filtering solves it', () {
        final result = _solveWithAntonOnDiagonal(
          const DirectionClue(
            direction: CardinalDirection.north,
            characterId: ottoId,
            isOnlyPerson: false,
          ),
        );

        expectSolvedWithoutGuessBy(result, 'Hinweis');
        expect(result.solutions, [
          _solution(anton: _topLeft, otto: _bottomRight),
        ]);
      });
      test('given Anton is the only person on a chair, then the only-person '
          'rule solves it', () {
        final result = solvePuzzle(
          buildTestPuzzle(
            areaRows: ['aa', 'aa'],
            objects: {
              _topLeft: ObjectType.chair,
              _topRight: ObjectType.chair,
              _bottomRight: ObjectType.chair,
            },
            characters: [
              anton(OnClue(objectType: ObjectType.chair, isOnlyPerson: true)),
              otto,
            ],
          ),
        );

        expectSolvedWithoutGuessBy(result, 'Einzige Person');
      });
      test('given Anton is alone, then the alone rule solves it', () {
        final result = solvePuzzle(
          buildTestPuzzle(
            areaRows: ['aab', 'aab'],
            objects: {_topLeft: ObjectType.chair},
            characters: [
              anton(const AloneClue()),
              bianka(OnClue(objectType: ObjectType.chair, isOnlyPerson: false)),
            ],
          ),
        );

        expectSolvedWithoutGuessBy(result, 'Allein');
        expect(result.solutions, [
          Solution({
            antonId: const CellPosition(column: 2, row: 1),
            biankaId: _topLeft,
          }),
        ]);
      });
      test('given Anton is alone with Bianka, then the alone-with rule '
          'solves it', () {
        final result = solvePuzzle(
          buildTestPuzzle(
            areaRows: ['aab', 'aab', 'aab'],
            objects: {_bottomLeft: ObjectType.chair},
            characters: [
              anton(const AloneWithClue(characterId: biankaId)),
              bianka(OnClue(objectType: ObjectType.chair, isOnlyPerson: false)),
              carla(const InRowClue(row: 0)),
            ],
          ),
        );

        expectSolvedWithoutGuessBy(result, 'Allein mit');
        expect(result.solutions, [
          Solution({
            antonId: const CellPosition(column: 1, row: 2),
            biankaId: _bottomLeft,
            carlaId: const CellPosition(column: 2, row: 0),
          }),
        ]);
      });
      test('given only one area can hold a suspect, then the victim rule '
          'puts the victim there', () {
        final result = solvePuzzle(
          buildTestPuzzle(
            areaRows: ['abb', 'abb'],
            objects: {_topRight: ObjectType.chair},
            characters: [
              anton(OnClue(objectType: ObjectType.chair, isOnlyPerson: false)),
              otto,
            ],
          ),
        );

        expectSolvedWithoutGuessBy(result, 'Opfer und Mörder');
        expect(result.solutions, [
          _solution(
            anton: _topRight,
            otto: const CellPosition(column: 2, row: 1),
          ),
        ]);
      });

      test('given a full-size map with one area, then the victim rule finds '
          'no solution without guessing', () {
        final result = solvePuzzle(
          buildTestPuzzle(
            areaRows: List.filled(_fullSizeLength, 'a' * _fullSizeLength),
            characters: _fullSizeCast,
          ),
        );

        expect(result.status, SolverStatus.none);
        expect(
          result.steps.map((step) => step.kind),
          isNot(contains(SolverStepKind.guess)),
        );
      });
      test(
        'given Anton has a single cell left, then placing him solves it',
        () {
          final result = _solveWithAntonOnDiagonal(const InRowClue(row: 1));

          expectSolvedWithoutGuessBy(result, 'Einzige Möglichkeit');
        },
      );
      test('given every option of Anton blocks the same cell, then blocking '
          'it for everyone else solves it', () {
        final result = solvePuzzle(
          buildTestPuzzle(
            areaRows: ['aaa', 'aaa'],
            objects: {
              _topLeft: ObjectType.chair,
              _bottomRight: ObjectType.chair,
            },
            characters: [
              anton(OnClue(objectType: ObjectType.chair, isOnlyPerson: false)),
              bianka(const InColumnClue(column: 1)),
            ],
          ),
        );

        expectSolvedWithoutGuessBy(result, 'Gemeinsam gesperrt');
        expect(result.solutions, [
          Solution({antonId: _topLeft, biankaId: _bottomRight}),
        ]);
      });
      group('given Anton and Bianka can only use rows 1 and 2', () {
        const lineRows = ['a.aa.a', '.a.a..', '.a....'];
        final lineObjects = {
          _topLeft: ObjectType.chair,
          const CellPosition(column: 3, row: 0): ObjectType.plant,
          const CellPosition(column: 5, row: 0): ObjectType.carpet,
          _middle: ObjectType.chair,
          const CellPosition(column: 1, row: 2): ObjectType.carpet,
        };
        final lineCharacters = [
          anton(OnClue(objectType: ObjectType.chair, isOnlyPerson: false)),
          bianka(
            const BesideClue(objectType: ObjectType.plant, isOnlyPerson: false),
          ),
          carla(OnClue(objectType: ObjectType.carpet, isOnlyPerson: false)),
        ];
        final lineSolution = Solution({
          antonId: _topLeft,
          biankaId: const CellPosition(column: 3, row: 1),
          carlaId: const CellPosition(column: 1, row: 2),
        });

        test('when there are as many rows as characters, then Carla being '
            'the only one for row 3 solves it', () {
          final result = solvePuzzle(
            buildTestPuzzle(
              areaRows: lineRows,
              objects: lineObjects,
              characters: lineCharacters,
            ),
          );

          expectSolvedWithoutGuessBy(result, 'Einzige Figur für Zeile');
          expect(result.solutions, [lineSolution]);
        });

        test('when there are more rows than characters, then closing rows 1 '
            'and 2 to Carla solves it', () {
          final result = solvePuzzle(
            buildTestPuzzle(
              areaRows: [...lineRows, '....a.'],
              objects: lineObjects,
              characters: lineCharacters,
            ),
          );

          expectSolvedWithoutGuessBy(result, 'Gruppe in Zeilen');
          expect(result.solutions, [lineSolution]);
        });
      });
    });

    group('steps', () {
      test('given a guess is needed, then the character with the fewest '
          'options is guessed first', () {
        final result = solvePuzzle(
          buildTestPuzzle(
            areaRows: ['aa', 'aa'],
            objects: {
              _topLeft: ObjectType.chair,
              _bottomRight: ObjectType.chair,
            },
            characters: [
              otto,
              anton(OnClue(objectType: ObjectType.chair, isOnlyPerson: false)),
            ],
          ),
        );

        final firstGuess = result.steps.firstWhere(
          (step) => step.kind == SolverStepKind.guess,
        );
        expect(firstGuess.characterId, antonId);
        expect(firstGuess.description, 'Annahme: Anton auf Feld (1,1)');
      });

      test('given several solutions, then the search stops at the second', () {
        final result = _solve3By3Diagonal();

        expect(result.solutions, hasLength(2));
        expect(result.steps.last.kind, SolverStepKind.solution);
        expect(result.steps.last.description, 'Lösung 2 gefunden');
      });

      test('given a wrong guess, then it is taken back', () {
        final result = _solve3By3Diagonal(
          antonClue: const DirectionClue(
            direction: CardinalDirection.north,
            characterId: ottoId,
            isOnlyPerson: true,
          ),
        );

        final kinds = result.steps.map((step) => step.kind);
        expect(kinds, contains(SolverStepKind.undo));
        expect(
          result.steps
              .where((step) => step.kind == SolverStepKind.undo)
              .first
              .description,
          startsWith('Annahme zurückgenommen: '),
        );
      });

      test('given no solution, then a contradiction is recorded', () {
        final result = solvePuzzle(
          buildTestPuzzle(areaRows: ['ab', 'ab'], characters: [anton(), otto]),
        );

        expect(
          result.steps.map((step) => step.kind),
          contains(SolverStepKind.contradiction),
        );
        expect(
          result.steps
              .firstWhere((step) => step.kind == SolverStepKind.contradiction)
              .description,
          contains('hat kein mögliches Feld mehr'),
        );
      });

      test('given a clue rules out cells, then a deduction is recorded with '
          'the remaining options', () {
        final result = _solveWithAntonOnDiagonal(const InRowClue(row: 1));

        final deduction = result.steps.firstWhere(
          (step) => step.characterId == antonId,
        );
        expect(deduction.kind, SolverStepKind.deduction);
        expect(deduction.description, 'Anton: nur Feld (2,2) möglich');
        expect(deduction.optionsByCharacterId[antonId], {_bottomRight});
      });
      test('given deductions, then each names its rule, character and the '
          'cells it rules out', () {
        final result = _solveWithAntonOnDiagonal(
          const DirectionClue(
            direction: CardinalDirection.north,
            characterId: ottoId,
            isOnlyPerson: false,
          ),
        );

        final deductions = result.steps
            .where((step) => step.kind == SolverStepKind.deduction)
            .toList();
        expect(deductions.first.ruleName, 'Hinweis');
        expect(deductions.first.characterId, antonId);
        expect(deductions.first.cells, {_bottomRight});
        expect(deductions.first.description, 'Anton: nur Feld (1,1) möglich');
        expect(deductions[1].ruleName, 'Hinweis');
        expect(deductions[1].characterId, ottoId);
        expect(deductions[1].cells, {_topLeft});
        expect(deductions[1].description, 'Otto: nur Feld (2,2) möglich');
      });
    });

    test(
      'given a full-size map without clues, then two solutions are found',
      () {
        final puzzle = buildTestPuzzle(
          areaRows: [
            for (final area in 'abcdef'.split('')) ...[
              area * _fullSizeLength,
              area * _fullSizeLength,
            ],
          ],
          characters: _fullSizeCast,
        );

        final result = solvePuzzle(puzzle);

        expect(result.status, SolverStatus.multiple);
      },
    );
  });
}
