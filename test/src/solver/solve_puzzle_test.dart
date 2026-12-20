import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/persistence/index.dart';
import 'package:murdoku_crafter/src/solver/index.dart';

import 'build_test_puzzle.dart';
import 'segments_as_text.dart';

const _fullSizeLength = 12;
const _topLeft = CellPosition(column: 0, row: 0);
const _topRight = CellPosition(column: 1, row: 0);
const _bottomLeft = CellPosition(column: 0, row: 1);
const _bottomRight = CellPosition(column: 1, row: 1);

final _tablesOffDiagonal = {
  _topRight: ObjectType.cactus,
  _bottomLeft: ObjectType.cactus,
};

const _diagonal3By3Rows = ['abb', 'bbb', 'bbb'];
const _middle = CellPosition(column: 1, row: 1);
const _bottomRight3By3 = CellPosition(column: 2, row: 2);
final _tablesOff3By3Diagonal = {
  CellPosition(column: 1, row: 0): ObjectType.cactus,
  CellPosition(column: 2, row: 0): ObjectType.cactus,
  CellPosition(column: 0, row: 1): ObjectType.cactus,
  CellPosition(column: 2, row: 1): ObjectType.cactus,
  CellPosition(column: 0, row: 2): ObjectType.cactus,
  CellPosition(column: 1, row: 2): ObjectType.cactus,
};

final _fullSizeCast = [
  for (var id = 0; id < _fullSizeLength - 1; id++)
    Character(
      id: id,
      name: 'Person $id',
      gender: id.isEven ? Gender.man : Gender.woman,
      skin: Skin.defaultSkin,
      isVictim: false,
    ),
  const Character(
    id: _fullSizeLength - 1,
    name: 'Otto',
    gender: Gender.man,
    skin: Skin.defaultSkin,
    isVictim: true,
  ),
];

Future<SolverResult> _solve(Puzzle puzzle) async {
  final result = await solvePuzzle(puzzle);
  if (result == null) fail('Expected a SolverResult');
  return result;
}

Future<SolverResult> _solveWithAntonOnDiagonal(Clue clue) => _solve(
  buildTestPuzzle(
    roomRows: ['aa', 'aa'],
    objects: _tablesOffDiagonal,
    characters: [anton(clue), otto],
  ),
);

Future<SolverResult> _solve3By3Diagonal({
  Clue antonClue = Clue.none,
  Clue biankaClue = Clue.none,
}) => _solve(
  buildTestPuzzle(
    roomRows: _diagonal3By3Rows,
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
    test(
      'given a room without clues, then it has two different solutions',
      () async {
        final puzzle = buildTestPuzzle(
          roomRows: ['aa', 'aa'],
          characters: [anton(), otto],
        );

        final result = await _solve(puzzle);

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
      },
    );

    test('given the two characters can only be in different rooms, then it '
        'has no solution', () async {
      final puzzle = buildTestPuzzle(
        roomRows: ['ab', 'ab'],
        characters: [anton(), otto],
      );

      final result = await _solve(puzzle);

      expect(result.status, SolverStatus.none);
      expect(result.solutions, isEmpty);
    });

    test('given only a non-occupiable object breaks the symmetry, then the '
        'two remaining placements are the solutions', () async {
      final result = await _solve(
        buildTestPuzzle(
          roomRows: ['aa', 'aa'],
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

    test(
      'given Anton was not in the top row, then he is in the bottom row',
      () async {
        final result = await _solveWithAntonOnDiagonal(
          const Clue([InRowCondition(row: 0, isNegated: true)]),
        );

        expect(result.status, SolverStatus.unique);
        expect(
          result.solutions.single,
          _solution(anton: _bottomRight, otto: _topLeft),
        );
      },
    );

    test(
      'given Anton was in the top row, then he is in the top left',
      () async {
        final result = await _solveWithAntonOnDiagonal(
          const Clue([InRowCondition(row: 0, isNegated: false)]),
        );

        expect(result.status, SolverStatus.unique);
        expect(
          result.solutions.single,
          _solution(anton: _topLeft, otto: _bottomRight),
        );
      },
    );

    group('given Anton is on a chair', () {
      test('then the only solution puts him on it', () async {
        final result = await _solve(
          buildTestPuzzle(
            roomRows: ['aa', 'aa'],
            objects: {..._tablesOffDiagonal, _topLeft: ObjectType.flower},
            characters: [anton(onObjectClue(ObjectType.flower)), otto],
          ),
        );

        expect(result.status, SolverStatus.unique);
        expect(result.solutions, [
          _solution(anton: _topLeft, otto: _bottomRight),
        ]);
      });

      test('as the only person, then nobody else is on a chair', () async {
        final result = await _solve(
          buildTestPuzzle(
            roomRows: ['aa', 'aa'],
            objects: {
              _topLeft: ObjectType.flower,
              _topRight: ObjectType.flower,
              _bottomRight: ObjectType.flower,
            },
            characters: [
              anton(onObjectClue(ObjectType.flower, isUnique: true)),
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

    group('given Anton is at a wall on the 3x3 map', () {
      final wallCells = {_topLeft, _bottomRight3By3};

      test('then he is not in the middle', () async {
        final result = await _solve3By3Diagonal(
          antonClue: const Clue([
            AtWallCondition(isUnique: false, isNegated: false),
          ]),
        );

        expect(result.solutions, isNotEmpty);
        expect(
          result.solutions.map(
            (solution) => solution.positionsByCharacterId[antonId],
          ),
          everyElement(isIn(wallCells)),
        );
      });

      test('negated, then he is in the middle', () async {
        final result = await _solve3By3Diagonal(
          antonClue: const Clue([
            AtWallCondition(isUnique: false, isNegated: true),
          ]),
        );

        expect(result.solutions, isNotEmpty);
        expect(
          result.solutions.map(
            (solution) => solution.positionsByCharacterId[antonId],
          ),
          everyElement(_middle),
        );
      });

      test('as the only person, then nobody else is at a wall', () async {
        final result = await _solve3By3Diagonal(
          antonClue: const Clue([
            AtWallCondition(isUnique: true, isNegated: false),
          ]),
        );

        expect(result.status, SolverStatus.none);
      });

      test(
        'negated as the only person, then everybody else is at a wall',
        () async {
          final result = await _solve3By3Diagonal(
            antonClue: const Clue([
              AtWallCondition(isUnique: true, isNegated: true),
            ]),
          );

          expect(result.solutions, isNotEmpty);
          expect(
            result.solutions.map(
              (solution) => solution.positionsByCharacterId[antonId],
            ),
            everyElement(_middle),
          );
        },
      );
    });

    group('given Anton is in a corner on the 3x3 map', () {
      test('then he is not in the middle', () async {
        final result = await _solve3By3Diagonal(
          antonClue: const Clue([
            InCornerCondition(isUnique: false, isNegated: false),
          ]),
        );

        expect(result.solutions, isNotEmpty);
        expect(
          result.solutions.map(
            (solution) => solution.positionsByCharacterId[antonId],
          ),
          everyElement(isNot(_middle)),
        );
      });

      test('negated, then he is in the middle', () async {
        final result = await _solve3By3Diagonal(
          antonClue: const Clue([
            InCornerCondition(isUnique: false, isNegated: true),
          ]),
        );

        expect(result.solutions, isNotEmpty);
        expect(
          result.solutions.map(
            (solution) => solution.positionsByCharacterId[antonId],
          ),
          everyElement(_middle),
        );
      });

      test('as the only person, then nobody else is in a corner', () async {
        final result = await _solve3By3Diagonal(
          antonClue: const Clue([
            InCornerCondition(isUnique: true, isNegated: false),
          ]),
        );

        expect(result.status, SolverStatus.none);
      });
    });

    test('given Anton is in row 2, then he is placed in it', () async {
      final result = await _solveWithAntonOnDiagonal(inRowClue(1));

      expect(result.solutions, [
        _solution(anton: _bottomRight, otto: _topLeft),
      ]);
    });

    test('given Anton is in column 1, then he is placed in it', () async {
      final result = await _solveWithAntonOnDiagonal(inColumnClue(0));

      expect(result.solutions, [
        _solution(anton: _topLeft, otto: _bottomRight),
      ]);
    });

    test(
      'given Anton has two conditions, then both must hold together',
      () async {
        final result = await _solveWithAntonOnDiagonal(
          const Clue([
            InRowCondition(row: 1, isNegated: false),
            InColumnCondition(column: 0, isNegated: false),
          ]),
        );

        expect(result.status, SolverStatus.none);
      },
    );

    group('given Anton is in a direction of Otto', () {
      for (final (direction, antonPosition, ottoPosition) in [
        (CardinalDirection.north, _topLeft, _bottomRight),
        (CardinalDirection.south, _bottomRight, _topLeft),
        (CardinalDirection.west, _topLeft, _bottomRight),
        (CardinalDirection.east, _bottomRight, _topLeft),
      ]) {
        test(
          'when it is ${direction.germanName}, then he is placed there',
          () async {
            final result = await _solveWithAntonOnDiagonal(
              directionClue(direction, ottoId),
            );

            expect(result.solutions, [
              _solution(anton: antonPosition, otto: ottoPosition),
            ]);
          },
        );
      }

      test(
        'as the only person, then nobody else is in that direction',
        () async {
          final result = await _solve3By3Diagonal(
            antonClue: directionClue(
              CardinalDirection.north,
              ottoId,
              isUnique: true,
            ),
          );

          expect(result.status, SolverStatus.unique);
          expect(result.solutions, [
            _solution(anton: _topLeft, otto: _middle, bianka: _bottomRight3By3),
          ]);
        },
      );

      test('not as the only person, then others may be there too', () async {
        final result = await _solve3By3Diagonal(
          antonClue: directionClue(CardinalDirection.north, ottoId),
        );

        expect(result.status, SolverStatus.multiple);
      });
    });

    group('given Anton is in a direction of a suspect', () {
      test('when the other suspect is the only one, then he is north of '
          'them', () async {
        final result = await _solve3By3Diagonal(
          antonClue: directionToSuspectClue(CardinalDirection.north),
        );

        expect(result.solutions, isNotEmpty);
        for (final solution in result.solutions) {
          final anton = solution.positionsByCharacterId[antonId];
          final bianka = solution.positionsByCharacterId[biankaId];
          expect(anton?.row, lessThan(bianka?.row ?? 0));
        }
      });

      test(
        'when nobody but the victim is left, then it is impossible',
        () async {
          final result = await _solveWithAntonOnDiagonal(
            directionToSuspectClue(CardinalDirection.north),
          );

          expect(result.status, SolverStatus.none);
        },
      );
    });

    group('given Anton is alone with a suspect', () {
      for (final (description, isNegated) in [('not', true), ('', false)]) {
        test('when $description alone with them, then the other suspect '
            '${isNegated ? 'is elsewhere' : 'shares the room'}', () async {
          final result = await _solve(
            buildTestPuzzle(
              roomRows: ['aabb', 'aabb', 'ccdd', 'ccdd'],
              characters: [
                anton(
                  Clue([
                    AloneWithCondition(
                      persons: const [AnySuspect()],
                      isNegated: isNegated,
                    ),
                  ]),
                ),
                bianka(),
                carla(),
                otto,
              ],
            ),
          );

          String quadrantOf(Solution solution, int characterId) {
            final cell = solution.positionsByCharacterId[characterId];
            return '${(cell?.row ?? 0) ~/ 2}${(cell?.column ?? 0) ~/ 2}';
          }

          expect(result.solutions, isNotEmpty);
          for (final solution in result.solutions) {
            final sharing = [biankaId, carlaId]
                .where(
                  (id) =>
                      quadrantOf(solution, id) == quadrantOf(solution, antonId),
                )
                .length;
            expect(sharing, isNegated ? 0 : 1);
          }
        });
      }
    });

    group('given Anton is in a direction of a man', () {
      test('when the victim is the only other man, then he is north of '
          'him', () async {
        final result = await _solveWithAntonOnDiagonal(
          directionToGenderClue(CardinalDirection.north, Gender.man),
        );

        expect(result.solutions, isNotEmpty);
        for (final solution in result.solutions) {
          final anton = solution.positionsByCharacterId[antonId];
          final otto = solution.positionsByCharacterId[ottoId];
          expect(anton?.row, lessThan(otto?.row ?? 0));
        }
      });
    });

    group('given Anton is alone with a woman', () {
      for (final (description, isNegated) in [('not', true), ('', false)]) {
        test('when $description alone with her, then exactly one woman '
            '${isNegated ? 'does not share' : 'shares'} his room', () async {
          final result = await _solve(
            buildTestPuzzle(
              roomRows: ['aabb', 'aabb', 'ccdd', 'ccdd'],
              characters: [
                anton(aloneWithGenderClue(Gender.woman, isNegated: isNegated)),
                bianka(),
                carla(),
                otto,
              ],
            ),
          );

          String quadrantOf(Solution solution, int characterId) {
            final cell = solution.positionsByCharacterId[characterId];
            return '${(cell?.row ?? 0) ~/ 2}${(cell?.column ?? 0) ~/ 2}';
          }

          expect(result.solutions, isNotEmpty);
          for (final solution in result.solutions) {
            final sharers = [
              for (final id in [biankaId, carlaId, ottoId])
                if (quadrantOf(solution, id) == quadrantOf(solution, antonId))
                  id,
            ];
            final sharesRoomWithExactlyOneWoman =
                sharers.length == 1 && sharers.single != ottoId;
            expect(sharesRoomWithExactlyOneWoman, isNegated ? isFalse : isTrue);
          }
        });
      }
    });

    group('given Anton is in a combined direction of Otto', () {
      test('then both axes must hold', () async {
        final result = await _solveWithAntonOnDiagonal(
          Clue([
            DirectionCondition(
              directions: {CardinalDirection.north, CardinalDirection.west},
              person: const NamedPerson(ottoId),
              isUnique: false,
            ),
          ]),
        );

        expect(result.solutions, [
          _solution(anton: _topLeft, otto: _bottomRight),
        ]);
      });
    });

    group('given Anton is in a direction of a plant', () {
      final plantAtCenter = {
        const CellPosition(column: 1, row: 1): ObjectType.craftingTable,
      };
      const topRight3By3 = CellPosition(column: 2, row: 0);

      Future<List<CellPosition?>> antonPositions(Clue clue) async => [
        for (final solution in (await _solve(
          buildTestPuzzle(
            roomRows: ['aaa', 'aaa', 'aaa'],
            objects: plantAtCenter,
            characters: [anton(clue), otto],
          ),
        )).solutions)
          solution.positionsByCharacterId[antonId],
      ];

      test('combined, then he is in that corner only', () async {
        final positions = await antonPositions(
          objectDirectionClue({
            CardinalDirection.north,
            CardinalDirection.east,
          }, ObjectType.craftingTable),
        );

        expect(positions.toSet(), {topRight3By3});
      });

      test('single, then he is only below it', () async {
        final positions = await antonPositions(
          objectDirectionClue({
            CardinalDirection.south,
          }, ObjectType.craftingTable),
        );

        expect(positions.map((position) => position?.row), everyElement(2));
      });

      test('as the only person, then nobody else is there', () async {
        final result = await _solve(
          buildTestPuzzle(
            roomRows: ['aaa', 'aaa', 'aaa'],
            objects: plantAtCenter,
            characters: [
              anton(
                objectDirectionClue(
                  {CardinalDirection.north, CardinalDirection.east},
                  ObjectType.craftingTable,
                  isUnique: true,
                ),
              ),
              bianka(
                objectDirectionClue({
                  CardinalDirection.north,
                  CardinalDirection.east,
                }, ObjectType.craftingTable),
              ),
              otto,
            ],
          ),
        );

        expect(result.status, SolverStatus.none);
      });

      test('without any plant on the map, then it has no solution', () async {
        final result = await _solve(
          buildTestPuzzle(
            roomRows: ['aa', 'aa'],
            characters: [
              anton(
                objectDirectionClue({
                  CardinalDirection.north,
                }, ObjectType.craftingTable),
              ),
              otto,
            ],
          ),
        );

        expect(result.status, SolverStatus.none);
      });
    });

    group('given Anton is beside a plant', () {
      const plantRows = ['.aa', 'aaa'];
      final plant = {CellPosition(column: 2, row: 1): ObjectType.craftingTable};

      test('then he is directly beside it', () async {
        final result = await _solve(
          buildTestPuzzle(
            roomRows: ['..a', 'aaa'],
            objects: {
              const CellPosition(column: 1, row: 1): ObjectType.cactus,
              ...plant,
            },
            characters: [
              anton(besideObjectClue(ObjectType.craftingTable)),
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

      test('in another room, then it has no solution', () async {
        final result = await _solve(
          buildTestPuzzle(
            roomRows: ['ba', 'aa'],
            objects: {_topLeft: ObjectType.craftingTable},
            characters: [
              anton(besideObjectClue(ObjectType.craftingTable)),
              otto,
            ],
          ),
        );

        expect(result.status, SolverStatus.none);
      });

      test('as the only person, then nobody else is beside a plant', () async {
        final result = await _solve(
          buildTestPuzzle(
            roomRows: plantRows,
            objects: plant,
            characters: [
              anton(besideObjectClue(ObjectType.craftingTable, isUnique: true)),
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

    group('given Anton is in front of a border object', () {
      test(
        'as the only person in front of a door, then nobody else is in front '
        'of a door',
        () async {
          final puzzle =
              buildTestPuzzle(
                roomRows: ['aa', 'ba'],
                characters: [
                  anton(
                    Clue([
                      InFrontOfCondition(
                        objectTypes: const {ObjectType.window},
                        isUnique: true,
                        isNegated: false,
                      ),
                    ]),
                  ),
                  otto,
                ],
              ).copyWith(
                borderObjects: {
                  const BorderEdge.horizontal(columnIndex: 0, nextRowIndex: 1):
                      ObjectType.window,
                },
              );

          final result = await _solve(puzzle);

          expect(result.solutions, [
            _solution(anton: _topLeft, otto: _bottomRight),
          ]);
        },
      );
    });

    group('given conditions with flags and several selections', () {
      const rows = ['aa', 'aa'];
      final chairAndCarpet = {
        ..._tablesOffDiagonal,
        _topLeft: ObjectType.flower,
        _bottomRight: ObjectType.rail,
      };

      Future<List<Solution>> solutionsOf(
        Clue clue, {
        Map<CellPosition, ObjectType>? objects,
      }) async => (await _solve(
        buildTestPuzzle(
          roomRows: rows,
          objects: objects ?? chairAndCarpet,
          characters: [anton(clue), otto],
        ),
      )).solutions;

      test('on one of several, then any of them is allowed', () async {
        final solutions = await solutionsOf(
          Clue([
            OnCondition(
              objectTypes: {ObjectType.flower, ObjectType.rail},
              isUnique: false,
              isNegated: false,
            ),
            const InColumnCondition(column: 1, isNegated: false),
          ]),
        );

        expect(solutions, [_solution(anton: _bottomRight, otto: _topLeft)]);
      });

      test('on none of several, then it has no solution', () async {
        final solutions = await solutionsOf(
          Clue([
            OnCondition(
              objectTypes: {ObjectType.flower, ObjectType.rail},
              isUnique: false,
              isNegated: true,
            ),
          ]),
        );

        expect(solutions, isEmpty);
      });

      test('not on a chair, then he is on the other cell', () async {
        final solutions = await solutionsOf(
          Clue([
            OnCondition(
              objectTypes: {ObjectType.flower},
              isUnique: false,
              isNegated: true,
            ),
          ]),
        );

        expect(solutions, [_solution(anton: _bottomRight, otto: _topLeft)]);
      });

      test(
        'as the only one not on a chair, then everyone else is on one',
        () async {
          final solutions = await solutionsOf(
            Clue([
              OnCondition(
                objectTypes: {ObjectType.flower},
                isUnique: true,
                isNegated: true,
              ),
            ]),
          );

          expect(solutions, [_solution(anton: _bottomRight, otto: _topLeft)]);
        },
      );

      group('beside several object types', () {
        final objects = {
          const CellPosition(column: 1, row: 0): ObjectType.cactus,
          const CellPosition(column: 2, row: 0): ObjectType.craftingTable,
          const CellPosition(column: 1, row: 1): ObjectType.cactus,
        };

        Future<SolverResult> solveBeside({
          required Set<ObjectType> objectTypes,
          required bool isNegated,
          required int column,
        }) => _solve(
          buildTestPuzzle(
            roomRows: ['aaa', 'aaa'],
            objects: objects,
            characters: [
              anton(
                Clue([
                  BesideCondition(
                    objectTypes: objectTypes,
                    isUnique: false,
                    isNegated: isNegated,
                  ),
                  InColumnCondition(column: column, isNegated: false),
                ]),
              ),
              otto,
            ],
          ),
        );

        test('then all of them must be beside', () async {
          const both = {ObjectType.cactus, ObjectType.craftingTable};

          expect(
            (await solveBeside(
              objectTypes: both,
              isNegated: false,
              column: 2,
            )).status,
            isNot(SolverStatus.none),
          );
          expect(
            (await solveBeside(
              objectTypes: both,
              isNegated: false,
              column: 0,
            )).status,
            SolverStatus.none,
          );
        });

        test('negated, then none of them may be beside', () async {
          const both = {ObjectType.cactus, ObjectType.craftingTable};

          expect(
            (await solveBeside(
              objectTypes: both,
              isNegated: true,
              column: 0,
            )).status,
            SolverStatus.none,
          );
          expect(
            (await solveBeside(
              objectTypes: {ObjectType.craftingTable},
              isNegated: true,
              column: 0,
            )).status,
            isNot(SolverStatus.none),
          );
        });
      });

      group('row and column with object types', () {
        final objects = {
          const CellPosition(column: 1, row: 0): ObjectType.cactus,
          const CellPosition(column: 2, row: 0): ObjectType.craftingTable,
          const CellPosition(column: 0, row: 1): ObjectType.cactus,
        };
        const both = {ObjectType.cactus, ObjectType.craftingTable};

        Future<SolverResult> solveWith(List<Condition> conditions) => _solve(
          buildTestPuzzle(
            roomRows: ['aaa', 'aaa'],
            objects: objects,
            characters: [anton(Clue(conditions)), otto],
          ),
        );

        test('then the row holds all of them', () async {
          final result = await solveWith([
            const RowWithCondition(
              objectTypes: both,
              isUnique: false,
              isNegated: false,
            ),
          ]);

          expect(
            result.solutions
                .map((solution) => solution.positionsByCharacterId[antonId])
                .toSet(),
            {const CellPosition(column: 0, row: 0)},
          );
        });

        test('negated, then the column holds none of them', () async {
          final result = await solveWith([
            const ColumnWithCondition(
              objectTypes: {ObjectType.craftingTable},
              isUnique: false,
              isNegated: true,
            ),
            const InRowCondition(row: 1, isNegated: false),
          ]);

          expect(
            result.solutions
                .map((solution) => solution.positionsByCharacterId[antonId])
                .toSet(),
            {const CellPosition(column: 1, row: 1)},
          );
        });

        test('as the only person, then the clue still holds', () async {
          final result = await solveWith([
            const RowWithCondition(
              objectTypes: both,
              isUnique: true,
              isNegated: false,
            ),
          ]);

          expect(
            result.solutions
                .map((solution) => solution.positionsByCharacterId[antonId])
                .toSet(),
            {const CellPosition(column: 0, row: 0)},
          );
        });
      });

      group('with objects', () {
        Future<List<Solution>> solveWithObjects({
          required bool isUnique,
          required bool isNegated,
          ObjectType objectType = ObjectType.cactus,
        }) async => (await _solve(
          buildTestPuzzle(
            roomRows: ['aa', 'aa'],
            objects: {_topRight: ObjectType.cactus},
            characters: [
              anton(
                Clue([
                  WithObjectsCondition(
                    objectTypes: {objectType},
                    isUnique: isUnique,
                    isNegated: isNegated,
                  ),
                ]),
              ),
              otto,
            ],
          ),
        )).solutions;

        test('then the room must contain the object', () async {
          expect(await solveWithObjects(isUnique: false, isNegated: false), [
            _solution(anton: _topLeft, otto: _bottomRight),
            _solution(anton: _bottomRight, otto: _topLeft),
          ]);
        });

        test('negated, then the room must not contain it', () async {
          expect(
            await solveWithObjects(isUnique: false, isNegated: true),
            isEmpty,
          );
          expect(
            await solveWithObjects(
              isUnique: false,
              isNegated: true,
              objectType: ObjectType.craftingTable,
            ),
            hasLength(2),
          );
        });

        test(
          'as the only person, then nobody else is in such a room',
          () async {
            expect(
              await solveWithObjects(isUnique: true, isNegated: false),
              isEmpty,
            );
          },
        );
      });

      test('negated alone with several persons, then one of them may be '
          'absent', () async {
        final result = await _solve(
          buildTestPuzzle(
            roomRows: ['aabb', 'aabb', 'ccdd', 'ccdd'],
            characters: [
              anton(
                Clue([
                  AloneWithCondition(
                    persons: const [
                      NamedPerson(biankaId),
                      NamedPerson(carlaId),
                    ],
                    isNegated: true,
                  ),
                  const InRowCondition(row: 0, isNegated: false),
                  const InColumnCondition(column: 0, isNegated: false),
                ]),
              ),
              bianka(rowColumnClue(1, 1)),
              carla(rowColumnClue(2, 2)),
              otto,
            ],
          ),
        );

        expect(result.solutions, [
          const Solution({
            antonId: _topLeft,
            biankaId: CellPosition(column: 1, row: 1),
            carlaId: CellPosition(column: 2, row: 2),
            ottoId: CellPosition(column: 3, row: 3),
          }),
        ]);
      });

      test('negated alone with a person, then an extra person may share the '
          'room', () async {
        final result = await _solve(
          buildTestPuzzle(
            roomRows: ['aaaaa', 'aaaaa', 'aaaaa', 'bbbbb', 'bbbbb'],
            characters: [
              anton(
                Clue([
                  AloneWithCondition(
                    persons: const [NamedPerson(biankaId)],
                    isNegated: true,
                  ),
                  const InRowCondition(row: 0, isNegated: false),
                  const InColumnCondition(column: 0, isNegated: false),
                ]),
              ),
              bianka(rowColumnClue(1, 1)),
              carla(rowColumnClue(2, 2)),
              dora(rowColumnClue(4, 4)),
              otto,
            ],
          ),
        );

        expect(result.solutions, [
          const Solution({
            antonId: CellPosition(column: 0, row: 0),
            biankaId: CellPosition(column: 1, row: 1),
            carlaId: CellPosition(column: 2, row: 2),
            ottoId: CellPosition(column: 3, row: 3),
            doraId: CellPosition(column: 4, row: 4),
          }),
        ]);
      });

      test(
        'in a row and not in a column, then only the rest is left',
        () async {
          final solutions = await solutionsOf(
            const Clue([
              InRowCondition(row: 1, isNegated: false),
              InColumnCondition(column: 0, isNegated: true),
            ]),
          );

          expect(solutions, [_solution(anton: _bottomRight, otto: _topLeft)]);
        },
      );
    });

    test(
      'given a clue repeats a condition kind, then every condition must hold',
      () async {
        final result = await _solve3By3Diagonal(
          antonClue: Clue([
            DirectionCondition(
              directions: const {CardinalDirection.south},
              person: const NamedPerson(biankaId),
              isUnique: false,
            ),
            DirectionCondition(
              directions: const {CardinalDirection.north},
              person: const NamedPerson(ottoId),
              isUnique: false,
            ),
          ]),
        );

        expect(result.status, SolverStatus.unique);
        expect(result.solutions, [
          _solution(bianka: _topLeft, anton: _middle, otto: _bottomRight3By3),
        ]);
      },
    );

    test(
      'given no clues, then the victim is alone with exactly one suspect',
      () async {
        final result = await _solve3By3Diagonal();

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

    test('given Anton is alone, then he is the only one in his room', () async {
      final result = await _solve3By3Diagonal(antonClue: aloneClue());

      expect(result.solutions.toSet(), {
        _solution(anton: _topLeft, otto: _middle, bianka: _bottomRight3By3),
        _solution(anton: _topLeft, otto: _bottomRight3By3, bianka: _middle),
      });
    });

    group('alone with a number of persons', () {
      Clue countClue(
        int count, {
        bool isUnique = false,
        bool isNegated = false,
      }) => Clue([
        AloneWithCountCondition(
          count: count,
          isUnique: isUnique,
          isNegated: isNegated,
        ),
      ]);

      final antonWithOtto = {
        _solution(anton: _middle, otto: _bottomRight3By3, bianka: _topLeft),
        _solution(anton: _bottomRight3By3, otto: _middle, bianka: _topLeft),
      };

      test('given Anton is alone with one person, then one other shares '
          'his room', () async {
        final result = await _solve3By3Diagonal(antonClue: countClue(1));

        expect(result.solutions.toSet(), antonWithOtto);
      });

      test(
        'given Anton is alone with two persons, then it has no solution',
        () async {
          final result = await _solve3By3Diagonal(antonClue: countClue(2));

          expect(result.status, SolverStatus.none);
        },
      );

      test('given Anton is not alone with one person, then he is '
          'alone or with two', () async {
        final result = await _solve3By3Diagonal(
          antonClue: countClue(1, isNegated: true),
        );

        expect(result.solutions.toSet(), {
          _solution(anton: _topLeft, otto: _middle, bianka: _bottomRight3By3),
          _solution(anton: _topLeft, otto: _bottomRight3By3, bianka: _middle),
        });
      });

      test('given Anton is not alone, then somebody shares his room', () async {
        final result = await _solve3By3Diagonal(
          antonClue: countClue(0, isNegated: true),
        );

        expect(result.solutions.toSet(), antonWithOtto);
      });

      test('given Anton is the only person alone, then he is alone and '
          'nobody else is', () async {
        final result = await _solve3By3Diagonal(
          antonClue: countClue(0, isUnique: true),
        );

        expect(result.solutions.toSet(), {
          _solution(anton: _topLeft, otto: _middle, bianka: _bottomRight3By3),
          _solution(anton: _topLeft, otto: _bottomRight3By3, bianka: _middle),
        });
      });
    });

    test(
      'given Anton and Bianka are both alone, then it has no solution',
      () async {
        final result = await _solve3By3Diagonal(
          antonClue: aloneClue(),
          biankaClue: aloneClue(),
        );

        expect(result.status, SolverStatus.none);
      },
    );

    test(
      'given Anton is alone with Otto, then nobody else is in their room',
      () async {
        final result = await _solve3By3Diagonal(
          antonClue: aloneWithClue(ottoId),
        );

        expect(result.solutions.toSet(), {
          _solution(anton: _middle, otto: _bottomRight3By3, bianka: _topLeft),
          _solution(anton: _bottomRight3By3, otto: _middle, bianka: _topLeft),
        });
      },
    );

    test('given Anton is alone with Bianka, then the victim is alone and it '
        'has no solution', () async {
      final result = await _solve3By3Diagonal(
        antonClue: aloneWithClue(biankaId),
      );

      expect(result.status, SolverStatus.none);
    });

    group('deduction', () {
      void expectSolvedWithoutGuessBy(
        SolverResult result,
        String subtitleFragment,
      ) {
        expect(result.status, SolverStatus.unique);
        expect(
          result.steps.map((step) => step.kind),
          isNot(contains(SolverStepKind.guess)),
        );
        expect(
          result.steps
              .where((step) => step.kind == SolverStepKind.deduction)
              .map((step) => segmentsAsText(step.subtitle)),
          contains(contains(subtitleFragment)),
        );
      }

      test(
        'given Anton is north of Otto, then clue filtering solves it',
        () async {
          final result = await _solveWithAntonOnDiagonal(
            directionClue(CardinalDirection.north, ottoId),
          );

          expectSolvedWithoutGuessBy(result, 'Hinweis von');
          expect(result.solutions, [
            _solution(anton: _topLeft, otto: _bottomRight),
          ]);
        },
      );
      test('given Anton is the only person on a chair, then the only-person '
          'rule solves it', () async {
        final result = await _solve(
          buildTestPuzzle(
            roomRows: ['aa', 'aa'],
            objects: {
              _topLeft: ObjectType.flower,
              _topRight: ObjectType.flower,
              _bottomRight: ObjectType.flower,
            },
            characters: [
              anton(onObjectClue(ObjectType.flower, isUnique: true)),
              otto,
            ],
          ),
        );

        expectSolvedWithoutGuessBy(result, 'Niemand außer Anton');
      });
      test(
        'given a unique condition rules out cells for multiple persons, '
        'then it emits one multi-person step counting its weight once',
        () async {
          final result = await _solve(
            buildTestPuzzle(
              roomRows: ['aaa', 'aaa', 'aaa'],
              objects: {
                const CellPosition(column: 0, row: 0): ObjectType.flower,
                const CellPosition(column: 1, row: 0): ObjectType.flower,
                const CellPosition(column: 2, row: 0): ObjectType.flower,
                const CellPosition(column: 0, row: 1): ObjectType.flower,
                const CellPosition(column: 1, row: 1): ObjectType.flower,
                const CellPosition(column: 1, row: 2): ObjectType.flower,
                const CellPosition(column: 2, row: 2): ObjectType.flower,
              },
              characters: [
                anton(onObjectClue(ObjectType.flower, isUnique: true)),
                bianka(inColumnClue(0)),
                carla(),
              ],
            ),
          );

          expect(result.status, SolverStatus.unique);
          final uniqueSteps = result.steps
              .where(
                (step) =>
                    segmentsAsText(step.subtitle)
                        .contains('Niemand außer Anton'),
              )
              .toList();
          expect(uniqueSteps, hasLength(1));
          expect(uniqueSteps.single.characterId, isNull);
          expect(uniqueSteps.single.excludedCellsByCharacterId.keys, {
            biankaId,
            carlaId,
          });
          expect(uniqueSteps.single.difficultyWeight, 2);
        },
      );
      test('given Anton is alone, then the clue rule solves it', () async {
        final result = await _solve(
          buildTestPuzzle(
            roomRows: ['aab', 'aab'],
            objects: {_topLeft: ObjectType.flower},
            characters: [
              anton(aloneClue()),
              bianka(onObjectClue(ObjectType.flower)),
            ],
          ),
        );

        expectSolvedWithoutGuessBy(result, 'Hinweis von');
        expect(result.solutions, [
          Solution({
            antonId: const CellPosition(column: 2, row: 1),
            biankaId: _topLeft,
          }),
        ]);
      });
      test('given Anton is alone with Bianka, then the clue rule '
          'solves it', () async {
        final result = await _solve(
          buildTestPuzzle(
            roomRows: ['aab', 'aab', 'aab'],
            objects: {_bottomLeft: ObjectType.flower},
            characters: [
              anton(aloneWithClue(biankaId)),
              bianka(onObjectClue(ObjectType.flower)),
              carla(inRowClue(0)),
            ],
          ),
        );

        expectSolvedWithoutGuessBy(result, 'Hinweis von');
        expect(result.solutions, [
          Solution({
            antonId: const CellPosition(column: 1, row: 2),
            biankaId: _bottomLeft,
            carlaId: const CellPosition(column: 2, row: 0),
          }),
        ]);
      });

      test('given a direction clue referencing a named person, then inverse '
          'propagation solves it without hypothesis or guess', () async {
        final result = await _solve(
          buildTestPuzzle(
            roomRows: ['aaa', 'bbb', 'bbb'],
            characters: [
              anton(
                Clue([
                  const InRowCondition(row: 1, isNegated: false),
                  const InColumnCondition(column: 1, isNegated: false),
                  DirectionCondition(
                    directions: const {
                      CardinalDirection.south,
                      CardinalDirection.east,
                    },
                    person: const NamedPerson(biankaId),
                    isUnique: false,
                  ),
                ]),
              ),
              bianka(),
              otto,
            ],
          ),
        );

        expect(result.status, SolverStatus.unique);
        expect(
          result.steps.map((step) => step.kind),
          isNot(
            anyElement(isIn([SolverStepKind.hypothesis, SolverStepKind.guess])),
          ),
        );
        expectSolvedWithoutGuessBy(
          result,
          'Auf diesen Feldern für Bianka gäbe es kein passendes Feld für '
          'Anton.',
        );
        expect(result.solutions, [
          _solution(anton: _middle, bianka: _topLeft, otto: _bottomRight3By3),
        ]);
      });

      test(
        'given an alone-with group forced into a room, then relational '
        'propagation excludes third persons without hypothesis or guess',
        () async {
          final result = await _solve(
            buildTestPuzzle(
              roomRows: ['aaab', 'aaab', 'aaab', 'bbbb'],
              characters: [
                anton(
                  Clue([
                    const AloneWithCondition(
                      persons: [NamedPerson(biankaId)],
                      isNegated: false,
                    ),
                    const InRowCondition(row: 0, isNegated: false),
                    const InColumnCondition(column: 0, isNegated: false),
                  ]),
                ),
                bianka(rowColumnClue(1, 1)),
                carla(inColumnClue(2)),
                otto,
              ],
            ),
          );

          expect(result.status, SolverStatus.unique);
          expect(
            result.steps.map((step) => step.kind),
            isNot(
              anyElement(
                isIn([SolverStepKind.hypothesis, SolverStepKind.guess]),
              ),
            ),
          );
          expectSolvedWithoutGuessBy(
            result,
            'Anton und Bianka müssen in der a sein, also kann keine andere '
            'Person in diesem Raum sein.',
          );
          expect(result.solutions, [
            const Solution({
              antonId: CellPosition(column: 0, row: 0),
              biankaId: CellPosition(column: 1, row: 1),
              carlaId: CellPosition(column: 2, row: 3),
              ottoId: CellPosition(column: 3, row: 2),
            }),
          ]);
        },
      );

      test(
        'given a third person forced into a room, then relational propagation '
        'excludes the alone-with group without hypothesis or guess',
        () async {
          final result = await _solve(
            buildTestPuzzle(
              roomRows: ['aaaa', 'aaaa', 'bbbb', 'bbbb'],
              characters: [
                anton(
                  Clue([
                    const AloneWithCondition(
                      persons: [NamedPerson(biankaId)],
                      isNegated: false,
                    ),
                    const InColumnCondition(column: 0, isNegated: false),
                    DirectionCondition(
                      directions: const {CardinalDirection.north},
                      person: const NamedPerson(biankaId),
                      isUnique: false,
                    ),
                  ]),
                ),
                bianka(inColumnClue(1)),
                carla(rowColumnClue(0, 2)),
                otto,
              ],
            ),
          );

          expect(result.status, SolverStatus.unique);
          expect(
            result.steps.map((step) => step.kind),
            isNot(
              anyElement(
                isIn([SolverStepKind.hypothesis, SolverStepKind.guess]),
              ),
            ),
          );
          expectSolvedWithoutGuessBy(
            result,
            'Carla muss in der a sein, also können Anton und Bianka nicht in '
            'diesem Raum sein.',
          );
          expect(result.solutions, [
            const Solution({
              antonId: CellPosition(column: 0, row: 2),
              biankaId: CellPosition(column: 1, row: 3),
              carlaId: CellPosition(column: 2, row: 0),
              ottoId: CellPosition(column: 3, row: 1),
            }),
          ]);
        },
      );
      test('given Anton is alone with a woman, then the clue rule solves '
          'it with the gendered clue text', () async {
        final result = await _solve(
          buildTestPuzzle(
            roomRows: ['aab', 'aab', 'aab'],
            objects: {
              _bottomLeft: ObjectType.flower,
              const CellPosition(column: 2, row: 1): ObjectType.cactus,
              const CellPosition(column: 2, row: 2): ObjectType.cactus,
            },
            characters: [
              anton(aloneWithGenderClue(Gender.woman)),
              bianka(onObjectClue(ObjectType.flower)),
              carla(inRowClue(0)),
            ],
          ),
        );

        expectSolvedWithoutGuessBy(result, 'Hinweis von');
        expect(
          result.steps
              .where((step) => step.kind == SolverStepKind.deduction)
              .map((step) => segmentsAsText(step.title)),
          contains(contains('allein mit einer Frau')),
        );
        expect(result.solutions, [
          Solution({
            antonId: const CellPosition(column: 1, row: 2),
            biankaId: _bottomLeft,
            carlaId: const CellPosition(column: 2, row: 0),
          }),
        ]);
      });
      test('given only one room can hold a suspect, then the victim clue '
          'puts the victim there', () async {
        final result = await _solve(
          buildTestPuzzle(
            roomRows: ['abb', 'abb'],
            objects: {_topRight: ObjectType.flower},
            characters: [anton(onObjectClue(ObjectType.flower)), otto],
          ),
        );

        expectSolvedWithoutGuessBy(result, 'Hinweis von');
        expect(result.solutions, [
          _solution(
            anton: _topRight,
            otto: const CellPosition(column: 2, row: 1),
          ),
        ]);
      });

      test('given a full-size map with one room, then the victim rule finds '
          'no solution without guessing', () async {
        final result = await _solve(
          buildTestPuzzle(
            roomRows: List.filled(_fullSizeLength, 'a' * _fullSizeLength),
            characters: _fullSizeCast,
          ),
        );

        expect(result.status, SolverStatus.none);
        expect(
          result.steps.map((step) => step.kind),
          isNot(contains(SolverStepKind.guess)),
        );
      });
      test('given Anton has a single cell left, then his placement is its own '
          'step and so is Otto\'s that follows from it', () async {
        final result = await _solveWithAntonOnDiagonal(inRowClue(1));

        expect(result.status, SolverStatus.unique);
        expect(
          result.steps
              .where((step) => step.kind == SolverStepKind.placement)
              .map((step) => step.characterId),
          [antonId, ottoId],
        );
      });
      test(
        'given a solved puzzle, then no step places more than one person',
        () async {
          final result = await _solve3By3Diagonal(antonClue: inRowClue(1));

          var placedBefore = 0;
          for (final step in result.steps) {
            final placed = step.optionsByCharacterId.values
                .where((cells) => cells.length == 1)
                .length;
            expect(placed - placedBefore, lessThanOrEqualTo(1));
            placedBefore = placed;
          }
        },
      );
      test('given every option of Anton blocks the same cell, then blocking '
          'it for everyone else solves it', () async {
        final result = await _solve(
          buildTestPuzzle(
            roomRows: ['aaa', 'aaa'],
            objects: {
              _topLeft: ObjectType.flower,
              _bottomRight: ObjectType.flower,
            },
            characters: [
              anton(onObjectClue(ObjectType.flower)),
              bianka(inColumnClue(1)),
            ],
          ),
        );

        expectSolvedWithoutGuessBy(
          result,
          'Diese Felder könnten nicht besetzt werden, egal wo Anton platziert '
          'wird.',
        );
        expect(result.solutions, [
          Solution({antonId: _topLeft, biankaId: _bottomRight}),
        ]);
      });
      group('given Anton and Bianka can only use rows 1 and 2', () {
        const lineRows = ['a.aa.a', '.a.a..', '.a....'];
        final lineObjects = {
          _topLeft: ObjectType.flower,
          const CellPosition(column: 3, row: 0): ObjectType.craftingTable,
          const CellPosition(column: 5, row: 0): ObjectType.rail,
          _middle: ObjectType.flower,
          const CellPosition(column: 1, row: 2): ObjectType.rail,
        };
        final lineCharacters = [
          anton(onObjectClue(ObjectType.flower)),
          bianka(besideObjectClue(ObjectType.craftingTable)),
          carla(onObjectClue(ObjectType.rail)),
        ];
        final lineSolution = Solution({
          antonId: _topLeft,
          biankaId: const CellPosition(column: 3, row: 1),
          carlaId: const CellPosition(column: 1, row: 2),
        });

        test('when there are as many rows as characters, then Carla being '
            'the only one for row 3 solves it', () async {
          final result = await _solve(
            buildTestPuzzle(
              roomRows: lineRows,
              objects: lineObjects,
              characters: lineCharacters,
            ),
          );

          expectSolvedWithoutGuessBy(result, 'Nur Carla kann in Zeile 3 sein.');
          expect(result.solutions, [lineSolution]);
        });

        test('when there are more rows than characters, then closing rows 1 '
            'and 2 to Carla solves it', () async {
          final result = await _solve(
            buildTestPuzzle(
              roomRows: [...lineRows, '....a.'],
              objects: lineObjects,
              characters: lineCharacters,
            ),
          );

          expectSolvedWithoutGuessBy(
            result,
            'Anton und Bianka sind 2 Personen in 2 Zeilen, also kann niemand '
            'anderes in diesen Zeilen sein.',
          );
          expect(result.solutions, [lineSolution]);
        });
      });
    });

    group('steps', () {
      test('given a guess is needed, then the character with the fewest '
          'options is guessed first', () async {
        final result = await _solve(
          buildTestPuzzle(
            roomRows: ['aa', 'aa'],
            objects: {
              _topLeft: ObjectType.flower,
              _bottomRight: ObjectType.flower,
            },
            characters: [otto, anton(onObjectClue(ObjectType.flower))],
          ),
        );

        final firstGuess = result.steps.firstWhere(
          (step) => step.kind == SolverStepKind.guess,
        );
        expect(firstGuess.characterId, antonId);
        expect(firstGuess.cells, {_topLeft});
        expect(segmentsAsText(firstGuess.title), 'Annahme für Anton');
      });

      test(
        'given several solutions, then the search stops at the second',
        () async {
          final result = await _solve3By3Diagonal();

          expect(result.solutions, hasLength(2));
          expect(result.steps.last.kind, SolverStepKind.solution);
          expect(segmentsAsText(result.steps.last.title), 'Lösung 2 gefunden');
        },
      );

      test('given the first solution is found, then its guess is taken '
          'back', () async {
        final result = await _solve3By3Diagonal();

        final kinds = result.steps.map((step) => step.kind);
        expect(kinds, contains(SolverStepKind.undo));
        expect(
          segmentsAsText(
            result.steps
                .where((step) => step.kind == SolverStepKind.undo)
                .first
                .title,
          ),
          'Annahme zurückgenommen',
        );
      });

      test('given no solution, then a contradiction is recorded', () async {
        final result = await _solve(
          buildTestPuzzle(roomRows: ['ab', 'ab'], characters: [anton(), otto]),
        );

        expect(
          result.steps.map((step) => step.kind),
          contains(SolverStepKind.contradiction),
        );
        expect(
          segmentsAsText(
            result.steps
                .firstWhere((step) => step.kind == SolverStepKind.contradiction)
                .subtitle,
          ),
          contains('hat kein mögliches Feld mehr'),
        );
      });

      test('given a clue rules out cells, then a deduction is recorded with '
          'the remaining options', () async {
        final result = await _solveWithAntonOnDiagonal(inRowClue(1));

        final deduction = result.steps.firstWhere(
          (step) => step.characterId == antonId,
        );
        expect(deduction.kind, SolverStepKind.deduction);
        expect(deduction.title, [
          const TextSegment.bold('Anton'),
          const TextSegment.plain(': Er war in '),
          const TextSegment.bold('Zeile 2'),
        ]);
        expect(deduction.optionsByCharacterId[antonId], {_bottomRight});
      });
      test('given deductions, then each names its character and the cells it '
          'rules out', () async {
        final result = await _solveWithAntonOnDiagonal(
          directionClue(CardinalDirection.north, ottoId),
        );

        final deductions = result.steps
            .where((step) => step.kind == SolverStepKind.deduction)
            .toList();
        expect(deductions.first.characterId, antonId);
        expect(deductions.first.cells, {_bottomRight});
        expect(
          segmentsAsText(deductions.first.title),
          startsWith('Anton: Er war '),
        );
        expect(deductions, hasLength(1));
      });
    });

    group('human log', () {
      final puzzleNeedingHypothesis = buildTestPuzzle(
        roomRows: ['aabb', 'aabb', 'bbaa', 'bbaa'],
        objects: {
          const CellPosition(column: 0, row: 0): ObjectType.flower,
          const CellPosition(column: 2, row: 0): ObjectType.flower,
          const CellPosition(column: 1, row: 1): ObjectType.rail,
          const CellPosition(column: 1, row: 2): ObjectType.rail,
          const CellPosition(column: 1, row: 3): ObjectType.rail,
          const CellPosition(column: 2, row: 2): ObjectType.torch,
          const CellPosition(column: 3, row: 1): ObjectType.torch,
          const CellPosition(column: 0, row: 1): ObjectType.cactus,
          const CellPosition(column: 0, row: 2): ObjectType.cactus,
          const CellPosition(column: 2, row: 1): ObjectType.cactus,
          const CellPosition(column: 2, row: 3): ObjectType.cactus,
          const CellPosition(column: 3, row: 2): ObjectType.cactus,
          const CellPosition(column: 3, row: 3): ObjectType.cactus,
        },
        characters: [
          anton(
            Clue([
              const InColumnCondition(column: 1, isNegated: false),
              OnCondition(
                objectTypes: const {ObjectType.rail},
                isUnique: false,
                isNegated: false,
              ),
            ]),
          ),
          bianka(
            Clue([
              const InRowCondition(row: 0, isNegated: false),
              OnCondition(
                objectTypes: const {ObjectType.flower},
                isUnique: false,
                isNegated: false,
              ),
            ]),
          ),
          carla(onObjectClue(ObjectType.torch)),
          otto,
        ],
      );

      test('given a unique puzzle, then no step text lists cell '
          'coordinates', () async {
        final steps = (await _solve(puzzleNeedingHypothesis)).steps;

        for (final step in steps) {
          expect(
            segmentsAsText([...step.title, ...step.subtitle]),
            isNot(matches(RegExp(r'\(\d+,\d+\)'))),
          );
        }
      });

      test('given a unique puzzle, then every person ends up placed', () async {
        final result = await _solve(puzzleNeedingHypothesis);

        expect(result.status, SolverStatus.unique);
        expect(
          result.steps.last.optionsByCharacterId.values,
          everyElement(hasLength(1)),
        );
      });

      test('given a unique puzzle, then every premise is an earlier step of '
          'the log', () async {
        final steps = (await _solve(puzzleNeedingHypothesis)).steps;

        for (final (index, step) in steps.indexed) {
          expect(steps.take(index), containsAll(step.premises));
        }
      });

      test('given a unique puzzle, then no deduction is a dead end', () async {
        final steps = (await _solve(puzzleNeedingHypothesis)).steps;

        for (final (index, step) in steps.indexed) {
          if (step.kind == SolverStepKind.placement) continue;
          expect(
            steps.skip(index + 1).any((later) => later.premises.contains(step)),
            isTrue,
            reason: segmentsAsText(step.title),
          );
        }
      });

      test('given deductions are not enough, then a hypothesis states its '
          'assumption and contradiction', () async {
        final result = await _solve(puzzleNeedingHypothesis);

        final hypothesis = result.steps.singleWhere(
          (step) => step.kind == SolverStepKind.hypothesis,
        );
        expect(segmentsAsText(hypothesis.title), 'Bianka war nicht hier');
        expect(
          segmentsAsText(hypothesis.subtitle),
          'Wenn Bianka hier stehen würde, hätte Otto kein mögliches Feld '
          'mehr.',
        );
        expect(hypothesis.title.first, const TextSegment.bold('Bianka'));
        expect(hypothesis.cells, {_topLeft});
        expect(hypothesis.premises, isNotEmpty);
      });

      test('given a puzzle needing a hypothesis, then it is harder than one '
          'solved by its clue alone', () async {
        final easy = await _solveWithAntonOnDiagonal(inRowClue(1));

        final hard = await _solve(puzzleNeedingHypothesis);

        expect(easy.difficulty, isPositive);
        expect(hard.difficulty, greaterThan(easy.difficulty ?? 0));
      });

      test('given a puzzle without a unique solution, then it has no '
          'difficulty', () async {
        final result = await _solveWithAntonOnDiagonal(Clue.none);

        expect(result.status, SolverStatus.multiple);
        expect(result.difficulty, isNull);
      });

      test('given the clue deduces everything, then no hypothesis is '
          'needed', () async {
        final result = await _solveWithAntonOnDiagonal(inRowClue(1));

        expect(
          result.steps.map((step) => step.kind),
          isNot(contains(SolverStepKind.hypothesis)),
        );
      });

      test('given a shared-blocking deduction reads a person with an unneeded '
          'prior deduction, then that unneeded premise is omitted while '
          'required transitive steps remain', () async {
        final puzzle = buildTestPuzzle(
          roomRows: ['aaa', 'bbb', 'bbb'],
          characters: [
            anton(
              const Clue([
                InRowCondition(row: 0, isNegated: false),
                InColumnCondition(column: 2, isNegated: true),
              ]),
            ),
            bianka(
              const Clue([
                InColumnCondition(column: 1, isNegated: false),
                InRowCondition(row: 2, isNegated: true),
              ]),
            ),
            otto,
          ],
        );

        final result = await _solve(puzzle);

        expect(result.status, SolverStatus.unique);
        final antonRowStep = result.steps.singleWhere(
          (step) =>
              step.characterId == antonId &&
              step.kind == SolverStepKind.deduction &&
              segmentsAsText(step.title).contains('Zeile 1'),
        );
        final antonNotColumn3Step = result.steps.singleWhere(
          (step) =>
              step.characterId == antonId &&
              step.kind == SolverStepKind.deduction &&
              segmentsAsText(step.title).contains('Spalte 3'),
        );
        final sharedBlockingBianka = result.steps.singleWhere(
          (step) =>
              step.characterId == biankaId &&
              segmentsAsText(step.title) == 'Ausgeschlossen durch Anton',
        );
        final biankaPlacement = result.steps.singleWhere(
          (step) =>
              step.characterId == biankaId &&
              step.kind == SolverStepKind.placement,
        );
        expect(sharedBlockingBianka.premises, [antonRowStep]);
        expect(
          sharedBlockingBianka.premises,
          isNot(contains(antonNotColumn3Step)),
        );
        expect(biankaPlacement.premises, contains(sharedBlockingBianka));
        expect(
          result.difficulty,
          result.steps.fold<int>(0, (sum, step) => sum + step.difficultyWeight),
        );
      });

      test('given a puzzle requiring room headcount bounds, then it solves '
          'purely by deduction without hypotheses or guesses', () async {
        final puzzle = buildTestPuzzle(
          roomRows: ['aaaaa', 'aaaaa', 'aaaaa', 'bbbbb', 'bbbbb'],
          objects: {
            const CellPosition(column: 0, row: 0): ObjectType.flower,
            const CellPosition(column: 0, row: 3): ObjectType.flower,
            const CellPosition(column: 1, row: 1): ObjectType.rail,
            const CellPosition(column: 1, row: 3): ObjectType.rail,
            const CellPosition(column: 4, row: 4): ObjectType.cactus,
          },
          characters: [
            anton(
              Clue([
                const InColumnCondition(column: 0, isNegated: false),
                OnCondition(
                  objectTypes: const {ObjectType.flower},
                  isUnique: false,
                  isNegated: false,
                ),
              ]),
            ),
            bianka(
              Clue([
                const InColumnCondition(column: 1, isNegated: false),
                OnCondition(
                  objectTypes: const {ObjectType.rail},
                  isUnique: false,
                  isNegated: false,
                ),
              ]),
            ),
            carla(
              Clue([
                const InColumnCondition(column: 2, isNegated: false),
                const DirectionCondition(
                  directions: {CardinalDirection.south},
                  person: NamedPerson(biankaId),
                  isUnique: false,
                ),
              ]),
            ),
            dora(rowColumnClue(4, 3)),
            otto,
          ],
        );

        final result = await _solve(puzzle);

        expect(result.status, SolverStatus.unique);
        expect(
          result.steps.map((step) => step.kind),
          isNot(
            anyElement(isIn([SolverStepKind.hypothesis, SolverStepKind.guess])),
          ),
        );
      });

      group('given the Caving puzzle', () {
        test(
          'solves uniquely purely by deduction without hypotheses or guesses',
          () async {
            const codec = PuzzleJsonCodec();
            final entry = codec.decodeEntry(
              id: 'caving',
              rawJson: _cavingPuzzleJson,
            );
            final puzzle = switch (entry) {
              DecodedUnreadablePuzzle(
                puzzle: final UpgradeablePuzzle upgradeable,
              ) =>
                codec.upgrade(upgradeable),
              _ => fail('Expected upgradeable puzzle, got $entry'),
            };

            final result = await _solve(puzzle);

            expect(result.status, SolverStatus.unique);
            expect(
              result.steps.where(
                (step) => step.kind == SolverStepKind.hypothesis,
              ),
              isEmpty,
            );
            expect(
              result.steps.where((step) => step.kind == SolverStepKind.guess),
              isEmpty,
            );
          },
        );
      });
    });

    test(
      'given a full-size map without clues, then two solutions are found',
      () async {
        final puzzle = buildTestPuzzle(
          roomRows: [
            for (final room in 'abcdef'.split('')) ...[
              room * _fullSizeLength,
              room * _fullSizeLength,
            ],
          ],
          characters: _fullSizeCast,
        );

        final result = await _solve(puzzle);

        expect(result.status, SolverStatus.multiple);
      },
    );

    group('in rooms', () {
      const westRoom = RoomReference(
        id: 0,
        name: 'Küche',
        gender: GrammaticalGender.feminine,
      );
      const eastRoom = RoomReference(
        id: 1,
        name: 'Bad',
        gender: GrammaticalGender.neuter,
      );

      Condition inRooms(
        Set<RoomReference> rooms, {
        bool isUnique = false,
        bool isNegated = false,
      }) => InRoomCondition(
        rooms: rooms,
        isUnique: isUnique,
        isNegated: isNegated,
      );

      Future<List<Solution>> solutionsOf({
        required Condition condition,
        required int column,
        Clue biankaClue = Clue.none,
      }) async => (await _solve(
        buildTestPuzzle(
          roomRows: ['aabb', 'aabb', 'aabb'],
          characters: [
            anton(
              Clue([
                condition,
                InColumnCondition(column: column, isNegated: false),
                const InRowCondition(row: 0, isNegated: false),
              ]),
            ),
            bianka(biankaClue),
            otto,
          ],
        ),
      )).solutions;

      test('in a room, then Anton is in it', () async {
        final solutions = await solutionsOf(
          condition: inRooms({eastRoom}),
          column: 2,
        );

        expect(solutions, isNotEmpty);
        expect(
          await solutionsOf(condition: inRooms({eastRoom}), column: 1),
          isEmpty,
        );
      });

      test('in one of several rooms, then any of them is allowed', () async {
        final condition = inRooms({westRoom, eastRoom});

        expect(await solutionsOf(condition: condition, column: 1), isNotEmpty);
        expect(await solutionsOf(condition: condition, column: 2), isNotEmpty);
      });

      test('not in a room, then Anton is in the other one', () async {
        final condition = inRooms({eastRoom}, isNegated: true);

        expect(await solutionsOf(condition: condition, column: 1), isNotEmpty);
        expect(await solutionsOf(condition: condition, column: 2), isEmpty);
      });

      test('not in any of several rooms, then it has no solution', () async {
        final condition = inRooms({westRoom, eastRoom}, isNegated: true);

        expect(await solutionsOf(condition: condition, column: 1), isEmpty);
        expect(await solutionsOf(condition: condition, column: 2), isEmpty);
      });

      test('as the only one in a room, then nobody else is in it', () async {
        final condition = inRooms({eastRoom}, isUnique: true);

        final solutions = await solutionsOf(condition: condition, column: 2);

        expect(solutions, isNotEmpty);
        expect(
          solutions.map(
            (solution) => solution.positionsByCharacterId[biankaId]?.column,
          ),
          everyElement(lessThan(2)),
        );
        expect(
          await solutionsOf(
            condition: condition,
            column: 2,
            biankaClue: Clue([
              inRooms({eastRoom}),
            ]),
          ),
          isEmpty,
        );
      });

      group('given two rooms of one definition', () {
        const firstRoom = RoomReference(
          id: 0,
          name: 'a 1',
          gender: GrammaticalGender.feminine,
        );

        Future<List<Solution>> solutionsWith(Clue biankaClue) async =>
            (await _solve(
              buildTestPuzzle(
                roomRows: ['aabaa', 'aabaa', 'aabaa'],
                characters: [
                  anton(
                    Clue([
                      inRooms({firstRoom}, isUnique: true),
                      const InRowCondition(row: 0, isNegated: false),
                    ]),
                  ),
                  bianka(biankaClue),
                  otto,
                ],
              ),
            )).solutions;

        test('as the only one in a room, then others may be in the other '
            'room', () async {
          final solutions = await solutionsWith(
            Clue([
              const InColumnCondition(column: 3, isNegated: false),
              const InRowCondition(row: 1, isNegated: false),
            ]),
          );

          expect(solutions, isNotEmpty);
        });

        test(
          'as the only one in a room, then others cannot be in it',
          () async {
            final solutions = await solutionsWith(
              Clue([
                const InColumnCondition(column: 0, isNegated: false),
                const InRowCondition(row: 1, isNegated: false),
              ]),
            );

            expect(solutions, isEmpty);
          },
        );
      });

      test(
        'as the only one not in a room, then everyone else is in it',
        () async {
          final condition = inRooms(
            {westRoom},
            isUnique: true,
            isNegated: true,
          );

          expect(
            await solutionsOf(condition: condition, column: 2),
            isNotEmpty,
          );
          expect(
            await solutionsOf(
              condition: condition,
              column: 2,
              biankaClue: Clue([
                inRooms({westRoom}, isNegated: true),
              ]),
            ),
            isEmpty,
          );
        },
      );
    });

    group('given a bed on the map', () {
      Puzzle puzzleWithBed({
        required Map<CellPosition, Cell> cellOverrides,
        required List<Character> characters,
      }) {
        final base = buildTestPuzzle(
          roomRows: ['aa', 'aa'],
          characters: characters,
        );
        return base.copyWith(
          cells: [
            for (final position in base.positions)
              cellOverrides[position] ?? base.cellAt(position),
          ],
        );
      }

      Cell bedPart(int partIndex) => Cell(
        roomDefinitionId: 0,
        roomId: 0,
        objectType: ObjectType.bed,
        objectOrientation: CardinalDirection.south,
        objectPartIndex: partIndex,
      );

      test('on a bed allows either half', () async {
        final result = await _solve(
          puzzleWithBed(
            cellOverrides: {_topLeft: bedPart(0), _bottomLeft: bedPart(1)},
            characters: [anton(onObjectClue(ObjectType.bed)), otto],
          ),
        );

        expect(result.solutions.toSet(), {
          _solution(anton: _topLeft, otto: _bottomRight),
          _solution(anton: _bottomLeft, otto: _topRight),
        });
      });

      test('beside a bed excludes standing on that same bed', () async {
        final result = await _solve(
          puzzleWithBed(
            cellOverrides: {_topLeft: bedPart(0), _bottomLeft: bedPart(1)},
            characters: [
              anton(
                Clue([
                  BesideCondition(
                    objectTypes: const {ObjectType.bed},
                    isUnique: false,
                    isNegated: false,
                  ),
                  const InRowCondition(row: 0, isNegated: false),
                ]),
              ),
              otto,
            ],
          ),
        );

        expect(result.solutions, [
          _solution(anton: _topRight, otto: _bottomLeft),
        ]);
      });

      test('north of a bed excludes standing on that same bed', () async {
        final result = await _solve(
          puzzleWithBed(
            cellOverrides: {_topLeft: bedPart(0), _bottomLeft: bedPart(1)},
            characters: [
              anton(
                objectDirectionClue(const {
                  CardinalDirection.north,
                }, ObjectType.bed),
              ),
              otto,
            ],
          ),
        );

        expect(result.solutions, [
          _solution(anton: _topRight, otto: _bottomLeft),
        ]);
      });

      test('an incomplete bed is solved without error', () async {
        final result = await _solve(
          puzzleWithBed(
            cellOverrides: {_topLeft: bedPart(0)},
            characters: [anton(onObjectClue(ObjectType.bed)), otto],
          ),
        );

        expect(result.solutions, [
          _solution(anton: _topLeft, otto: _bottomRight),
        ]);
      });
    });

    group('cancellation', () {
      test('given a cancelled token, then solving returns null', () async {
        final token = CancellationToken()..cancel();
        final puzzle = buildTestPuzzle(
          roomRows: ['aa', 'aa'],
          objects: _tablesOffDiagonal,
          characters: [anton(inRowClue(1)), otto],
        );

        final result = await solvePuzzle(puzzle, cancellationToken: token);

        expect(result, isNull);
      });
    });

    group('progress', () {
      test('given a unique puzzle, then progress is reported across search '
          'and solution path phases', () async {
        final updates = <SolverProgress>[];
        final puzzle = buildTestPuzzle(
          roomRows: ['aa', 'aa'],
          objects: _tablesOffDiagonal,
          characters: [anton(inRowClue(1)), otto],
        );

        final result = await solvePuzzle(puzzle, onProgress: updates.add);

        expect(result, isNotNull);
        final searchUpdates = updates
            .where((update) => update.phase == SolverPhase.searching)
            .toList();
        final pathUpdates = updates
            .where((update) => update.phase == SolverPhase.buildingSolutionPath)
            .toList();
        expect(searchUpdates, isNotEmpty);
        expect(pathUpdates, isNotEmpty);
        expect(updates.first.phase, SolverPhase.searching);
        expect(updates.last.phase, SolverPhase.buildingSolutionPath);
        expect(
          searchUpdates.every(
            (update) =>
                update.placedPersonCount == null &&
                update.totalPersonCount == null,
          ),
          isTrue,
        );
        expect(
          pathUpdates.every(
            (update) =>
                update.placedPersonCount != null &&
                update.totalPersonCount == puzzle.characters.length,
          ),
          isTrue,
        );
        expect(pathUpdates.last.placedPersonCount, puzzle.characters.length);
        expect(
          pathUpdates.last.positionsByCharacterId,
          result?.solutions.single.positionsByCharacterId,
        );
      });

      test('given a puzzle without a unique solution, then progress stays in '
          'the search phase', () async {
        final updates = <SolverProgress>[];
        final puzzle = buildTestPuzzle(
          roomRows: ['aa', 'aa'],
          characters: [anton(), otto],
        );

        final result = await solvePuzzle(puzzle, onProgress: updates.add);

        expect(result?.status, SolverStatus.multiple);
        expect(updates, isNotEmpty);
        expect(
          updates.every(
            (update) =>
                update.phase == SolverPhase.searching &&
                update.placedPersonCount == null &&
                update.totalPersonCount == null,
          ),
          isTrue,
        );
      });
    });

    group('diagnostics', () {
      test('given initial deduction leaves multiple candidates, then '
          'pre-hypothesis options are reported on early progress and on the '
          'final result', () async {
        final updates = <SolverProgress>[];
        final puzzle = buildTestPuzzle(
          roomRows: ['abb', 'bbb', 'bbb'],
          characters: [anton(rowColumnClue(0, 0)), bianka(), otto],
        );

        final result = await solvePuzzle(puzzle, onProgress: updates.add);

        final expectedOptions = {
          antonId: {const CellPosition(column: 0, row: 0)},
          biankaId: {
            const CellPosition(column: 1, row: 1),
            const CellPosition(column: 2, row: 1),
            const CellPosition(column: 1, row: 2),
            const CellPosition(column: 2, row: 2),
          },
          ottoId: {
            const CellPosition(column: 1, row: 1),
            const CellPosition(column: 2, row: 1),
            const CellPosition(column: 1, row: 2),
            const CellPosition(column: 2, row: 2),
          },
        };
        final snapshotUpdates = updates
            .where((update) => update.deducedOptionsByCharacterId != null)
            .toList();
        expect(snapshotUpdates, hasLength(1));
        expect(
          snapshotUpdates.single.deducedOptionsByCharacterId,
          expectedOptions,
        );
        expect(snapshotUpdates.single.positionsByCharacterId, {
          antonId: const CellPosition(column: 0, row: 0),
        });
        expect(result?.deducedOptionsByCharacterId, expectedOptions);
      });

      test('given initial deduction reaches a contradiction, then early '
          'progress and final result report an empty candidate set for the '
          'stuck person', () async {
        final updates = <SolverProgress>[];
        final puzzle = buildTestPuzzle(
          roomRows: ['aa', 'aa'],
          characters: [
            anton(
              Clue([
                const InRowCondition(row: 0, isNegated: false),
                const InRowCondition(row: 1, isNegated: false),
              ]),
            ),
            otto,
          ],
        );

        final result = await solvePuzzle(puzzle, onProgress: updates.add);

        final snapshotUpdates = updates
            .where((update) => update.deducedOptionsByCharacterId != null)
            .toList();
        expect(snapshotUpdates, hasLength(1));
        expect(
          snapshotUpdates.single.deducedOptionsByCharacterId?[antonId],
          isEmpty,
        );
        expect(result?.status, SolverStatus.none);
        expect(result?.deducedOptionsByCharacterId[antonId], isEmpty);
      });

      test('given a valid puzzle with an unused condition, then only the '
          'unused condition is reported as redundant', () async {
        final puzzle = buildTestPuzzle(
          roomRows: ['aa', 'aa'],
          objects: _tablesOffDiagonal,
          characters: [
            anton(
              Clue([
                const InRowCondition(row: 1, isNegated: false),
                const InColumnCondition(column: 1, isNegated: false),
              ]),
            ),
            otto,
          ],
        );

        final result = await _solve(puzzle);

        expect(result.status, SolverStatus.unique);
        expect(result.assumptionsRequired, isFalse);
        expect(result.redundantConditions, {
          const ConditionReference(characterId: antonId, conditionIndex: 1),
        });
      });

      test('given a valid puzzle where every condition is needed, then '
          'redundantConditions is empty', () async {
        final puzzle = buildTestPuzzle(
          roomRows: ['aa', 'aa'],
          characters: [anton(rowColumnClue(0, 0)), otto],
        );

        final result = await _solve(puzzle);

        expect(result.status, SolverStatus.unique);
        expect(result.assumptionsRequired, isFalse);
        expect(result.redundantConditions, isEmpty);
      });

      test('given a valid puzzle requiring a hypothesis, then '
          'assumptionsRequired is true and deduced options reflect the '
          'pre-hypothesis state', () async {
        final puzzle = buildTestPuzzle(
          roomRows: ['aabb', 'aabb', 'bbaa', 'bbaa'],
          objects: {
            const CellPosition(column: 0, row: 0): ObjectType.flower,
            const CellPosition(column: 2, row: 0): ObjectType.flower,
            const CellPosition(column: 1, row: 1): ObjectType.rail,
            const CellPosition(column: 1, row: 2): ObjectType.rail,
            const CellPosition(column: 1, row: 3): ObjectType.rail,
            const CellPosition(column: 2, row: 2): ObjectType.torch,
            const CellPosition(column: 3, row: 1): ObjectType.torch,
            const CellPosition(column: 0, row: 1): ObjectType.cactus,
            const CellPosition(column: 0, row: 2): ObjectType.cactus,
            const CellPosition(column: 2, row: 1): ObjectType.cactus,
            const CellPosition(column: 2, row: 3): ObjectType.cactus,
            const CellPosition(column: 3, row: 2): ObjectType.cactus,
            const CellPosition(column: 3, row: 3): ObjectType.cactus,
          },
          characters: [
            anton(
              Clue([
                const InColumnCondition(column: 1, isNegated: false),
                OnCondition(
                  objectTypes: const {ObjectType.rail},
                  isUnique: false,
                  isNegated: false,
                ),
              ]),
            ),
            bianka(
              Clue([
                const InRowCondition(row: 0, isNegated: false),
                OnCondition(
                  objectTypes: const {ObjectType.flower},
                  isUnique: false,
                  isNegated: false,
                ),
              ]),
            ),
            carla(onObjectClue(ObjectType.torch)),
            otto,
          ],
        );

        final result = await _solve(puzzle);

        expect(result.status, SolverStatus.unique);
        expect(result.assumptionsRequired, isTrue);
        expect(result.deducedOptionsByCharacterId[biankaId], {
          const CellPosition(column: 0, row: 0),
          const CellPosition(column: 2, row: 0),
        });
        expect(result.redundantConditions, isEmpty);
      });

      test('given a direct deduction contradiction on one person, then only '
          'the conflicting conditions are reported', () async {
        final puzzle = buildTestPuzzle(
          roomRows: ['abb', 'bbb', 'bbb'],
          characters: [
            anton(
              Clue([
                const InRowCondition(row: 0, isNegated: false),
                const InRowCondition(row: 1, isNegated: false),
              ]),
            ),
            bianka(inRowClue(2)),
            otto,
          ],
        );

        final result = await _solve(puzzle);

        expect(result.status, SolverStatus.none);
        expect(result.conflictingConditions, {
          const ConditionReference(characterId: antonId, conditionIndex: 0),
          const ConditionReference(characterId: antonId, conditionIndex: 1),
        });
      });

      test('given an indirect deduction contradiction across persons, then '
          'all conditions in the premise chain are reported', () async {
        final puzzle = buildTestPuzzle(
          roomRows: ['aabb', 'aabb', 'ccdd', 'ccdd'],
          characters: [
            anton(rowColumnClue(0, 0)),
            bianka(inRowClue(0)),
            carla(inRowClue(3)),
            otto,
          ],
        );

        final result = await _solve(puzzle);

        expect(result.status, SolverStatus.none);
        expect(result.conflictingConditions, {
          const ConditionReference(characterId: antonId, conditionIndex: 0),
          const ConditionReference(characterId: antonId, conditionIndex: 1),
          const ConditionReference(characterId: biankaId, conditionIndex: 0),
        });
      });

      test('given a puzzle proven impossible only via backtracking, then '
          'status is none and conflictingConditions is empty', () async {
        final puzzle = buildTestPuzzle(
          roomRows: ['aabb', 'aabb', 'ccdd', 'ccdd'],
          characters: [
            anton(aloneClue()),
            bianka(aloneClue()),
            carla(aloneClue()),
            otto,
          ],
        );

        final result = await _solve(puzzle);

        expect(result.status, SolverStatus.none);
        expect(result.conflictingConditions, isEmpty);
        expect(
          result.deducedOptionsByCharacterId.values,
          everyElement(isNotEmpty),
        );
      });
    });
  });
}

const _cavingPuzzleJson =
    '{"schemaVersion":4,"id":"957b4754c27910b4","name":"Caving",'
    '"palette":"slateBlueLinen","columnCount":9,"rowCount":9,"cells":['
    '{"roomDefinitionId":0,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":0,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":0,"objectType":null,"draftCharacterId":2},'
    '{"roomDefinitionId":0,"objectType":"ore","draftCharacterId":null},'
    '{"roomDefinitionId":0,"objectType":"ore","draftCharacterId":null},'
    '{"roomDefinitionId":3,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":3,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":3,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":3,"objectType":"chest","draftCharacterId":null},'
    '{"roomDefinitionId":0,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":0,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":0,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":0,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":0,"objectType":"ore","draftCharacterId":null},'
    '{"roomDefinitionId":3,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":3,"objectType":"torch","draftCharacterId":null},'
    '{"roomDefinitionId":3,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":3,"objectType":null,"draftCharacterId":8},'
    '{"roomDefinitionId":0,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":0,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":0,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":0,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":0,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":3,"objectType":"chest","draftCharacterId":null},'
    '{"roomDefinitionId":3,"objectType":null,"draftCharacterId":0},'
    '{"roomDefinitionId":3,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":3,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":0,"objectType":"torch","draftCharacterId":null},'
    '{"roomDefinitionId":0,"objectType":null,"draftCharacterId":1},'
    '{"roomDefinitionId":1,"objectType":"ore","objectVariant":"iron_ore","draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":"ore","objectVariant":"deepslate_gold_ore","draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":"ore","objectVariant":"deepslate_gold_ore","draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":3},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":5},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":7},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":"ore","objectVariant":"deepslate_lapis_ore","draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":"ore","objectVariant":"deepslate_lapis_ore","draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":"ore","objectVariant":"deepslate_diamond_ore","draftCharacterId":null},'
    '{"roomDefinitionId":2,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":2,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":2,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":2,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":"torch","draftCharacterId":4},'
    '{"roomDefinitionId":1,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":"ore","objectVariant":"diamond_ore","draftCharacterId":null},'
    '{"roomDefinitionId":1,"objectType":"ore","objectVariant":"diamond_ore","draftCharacterId":null},'
    '{"roomDefinitionId":2,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":2,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":2,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":2,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":2,"objectType":null,"draftCharacterId":6},'
    '{"roomDefinitionId":2,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":2,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":2,"objectType":null,"draftCharacterId":null},'
    '{"roomDefinitionId":2,"objectType":null,"draftCharacterId":null}'
    '],"roomDefinitions":['
    '{"id":0,"name":"Höhle","texture":"stein","gender":"feminine"},'
    '{"id":1,"name":"Tiefe","texture":"tiefenschiefer","gender":"feminine"},'
    '{"id":2,"name":"Grund","texture":"grundgestein","gender":"masculine"},'
    '{"id":3,"name":"Dungeon","texture":"bruchstein_bemoost","gender":"neuter"}'
    '],"characters":['
    '{"id":0,"name":"Alexandrine","gender":"woman","skin":"bunt","isVictim":false,"clue":[{"type":"beside","objectTypes":["chest"],"isUnique":false,"isNegated":false}]},'
    '{"id":1,"name":"Branko","gender":"man","skin":"minion","isVictim":false,"clue":[{"type":"aloneWith","persons":[2],"isNegated":false}]},'
    '{"id":2,"name":"Carmela","gender":"woman","skin":"tanjiro","isVictim":false,"clue":[{"type":"beside","objectTypes":["ore"],"isUnique":true,"isNegated":false}]},'
    '{"id":3,"name":"Donatello","gender":"man","skin":"perry_im_anzug","isVictim":false,"clue":[{"type":"direction","directions":["south"],"person":1,"isUnique":false}]},'
    '{"id":4,"name":"Ettina","gender":"woman","skin":"ari","isVictim":false,"clue":[{"type":"on","objectTypes":["torch"],"isUnique":true,"isNegated":false}]},'
    '{"id":5,"name":"Fulvius","gender":"man","skin":"beer","isVictim":false,"clue":[{"type":"direction","directions":["east"],"person":0,"isUnique":false}]},'
    '{"id":6,"name":"Geralde","gender":"woman","skin":"steve_kopfüber","isVictim":false,"clue":[{"type":"inRoom","rooms":[{"id":2,"name":"Grund","gender":"masculine"}],"isUnique":true,"isNegated":false}]},'
    '{"id":7,"name":"Hera","gender":"woman","skin":"girl_genshin_impact","isVictim":false,"clue":[{"type":"inCorner","isUnique":false,"isNegated":false}]},'
    '{"id":8,"name":"Otgunde","gender":"woman","skin":"ente","isVictim":true,"clue":[]}'
    '],"status":"valid","solution":['
    '{"characterId":0,"column":6,"row":2},'
    '{"characterId":1,"column":3,"row":3},'
    '{"characterId":2,"column":2,"row":0},'
    '{"characterId":3,"column":1,"row":4},'
    '{"characterId":4,"column":5,"row":7},'
    '{"characterId":5,"column":7,"row":5},'
    '{"characterId":6,"column":4,"row":8},'
    '{"characterId":7,"column":0,"row":6},'
    '{"characterId":8,"column":8,"row":1}'
    '],"difficulty":229}';
