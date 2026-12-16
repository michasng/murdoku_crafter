import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/solver/relational_propagation_rule.dart';
import 'package:murdoku_crafter/src/internal/solver/solver_context.dart';

import '../../solver/build_test_puzzle.dart';
import '../../solver/segments_as_text.dart';

void main() {
  group('RelationalPropagationRule', () {
    const rule = RelationalPropagationRule();

    group('given a direction clue referencing a named person', () {
      test(
        'excludes cells of the referenced person with no compatible owner cell',
        () {
          const topLeft = CellPosition(column: 0, row: 0);
          const middleCenter = CellPosition(column: 1, row: 1);
          const bottomRight = CellPosition(column: 2, row: 2);
          final context = SolverContext(
            buildTestPuzzle(
              roomRows: ['aaa', 'aaa', 'aaa'],
              characters: [
                anton(directionClue(CardinalDirection.south, biankaId)),
                bianka(),
              ],
            ),
          );

          final deductions = rule.deduce(context, {
            antonId: {middleCenter},
            biankaId: {topLeft, middleCenter, bottomRight},
          });

          expect(deductions, hasLength(1));
          expect(deductions.single.excludedCellsByCharacterId, {
            biankaId: {middleCenter, bottomRight},
          });
          expect(deductions.single.readCharacterIds, {antonId, biankaId});
          expect(
            segmentsAsText(deductions.single.title),
            'Anton: Er war südlich von Bianka',
          );
          expect(
            segmentsAsText(deductions.single.subtitle),
            'Auf diesen Feldern für Bianka gäbe es kein passendes Feld für Anton.',
          );
        },
      );

      test(
        'excludes cells sharing a row or column with every matching owner cell',
        () {
          const topCenter = CellPosition(column: 1, row: 0);
          const topLeft = CellPosition(column: 0, row: 0);
          const bottomCenter = CellPosition(column: 1, row: 2);
          final context = SolverContext(
            buildTestPuzzle(
              roomRows: ['aaa', 'aaa', 'aaa'],
              characters: [
                anton(directionClue(CardinalDirection.south, biankaId)),
                bianka(),
              ],
            ),
          );

          final deductions = rule.deduce(context, {
            antonId: {bottomCenter},
            biankaId: {topCenter, topLeft},
          });

          expect(deductions, hasLength(1));
          expect(deductions.single.excludedCellsByCharacterId, {
            biankaId: {topCenter},
          });
        },
      );

      test('handles combined directions such as northeast', () {
        const topRight = CellPosition(column: 2, row: 0);
        const bottomLeft = CellPosition(column: 0, row: 2);
        const bottomRight = CellPosition(column: 2, row: 2);
        final context = SolverContext(
          buildTestPuzzle(
            roomRows: ['aaa', 'aaa', 'aaa'],
            characters: [
              anton(
                Clue([
                  DirectionCondition(
                    directions: const {
                      CardinalDirection.north,
                      CardinalDirection.east,
                    },
                    person: const NamedPerson(biankaId),
                    isUnique: false,
                  ),
                ]),
              ),
              bianka(),
            ],
          ),
        );

        final deductions = rule.deduce(context, {
          antonId: {topRight},
          biankaId: {bottomLeft, bottomRight},
        });

        expect(deductions, hasLength(1));
        expect(deductions.single.excludedCellsByCharacterId, {
          biankaId: {bottomRight},
        });
      });

      test('returns empty when every referenced cell has a compatible owner '
          'cell', () {
        const topLeft = CellPosition(column: 0, row: 0);
        const bottomRight = CellPosition(column: 2, row: 2);
        final context = SolverContext(
          buildTestPuzzle(
            roomRows: ['aaa', 'aaa', 'aaa'],
            characters: [
              anton(directionClue(CardinalDirection.south, biankaId)),
              bianka(),
            ],
          ),
        );

        final deductions = rule.deduce(context, {
          antonId: {bottomRight},
          biankaId: {topLeft},
        });

        expect(deductions, isEmpty);
      });
    });

    group('given a direction clue not referencing a named person', () {
      test('ignores role-based person references', () {
        const topLeft = CellPosition(column: 0, row: 0);
        const bottomRight = CellPosition(column: 2, row: 2);
        final context = SolverContext(
          buildTestPuzzle(
            roomRows: ['aaa', 'aaa', 'aaa'],
            characters: [
              anton(directionToSuspectClue(CardinalDirection.south)),
              bianka(),
              otto,
            ],
          ),
        );

        final deductions = rule.deduce(context, {
          antonId: {topLeft},
          biankaId: {topLeft, bottomRight},
          ottoId: {topLeft, bottomRight},
        });

        expect(deductions, isEmpty);
      });

      test('ignores object-based direction clues', () {
        const topLeft = CellPosition(column: 0, row: 0);
        const bottomRight = CellPosition(column: 2, row: 2);
        final context = SolverContext(
          buildTestPuzzle(
            roomRows: ['aaa', 'aaa', 'aaa'],
            objects: {topLeft: ObjectType.flower},
            characters: [
              anton(
                objectDirectionClue({
                  CardinalDirection.south,
                }, ObjectType.flower),
              ),
              bianka(),
            ],
          ),
        );

        final deductions = rule.deduce(context, {
          antonId: {bottomRight},
          biankaId: {topLeft, bottomRight},
        });

        expect(deductions, isEmpty);
      });
    });

    group('given an affirmative alone-with clue referencing named persons', () {
      const roomACell1 = CellPosition(column: 0, row: 0);
      const roomACell2 = CellPosition(column: 1, row: 1);
      const roomBCell1 = CellPosition(column: 0, row: 2);
      const roomBCell2 = CellPosition(column: 1, row: 3);

      test(
        'restricts referenced persons and owner to rooms every member of the '
        'group can still occupy in one multi-person step',
        () {
          final context = SolverContext(
            buildTestPuzzle(
              roomRows: ['aaaa', 'aaaa', 'bbbb', 'bbbb'],
              characters: [
                anton(
                  Clue([
                    AloneWithCondition(
                      persons: const [
                        NamedPerson(biankaId),
                        NamedPerson(carlaId),
                      ],
                      isNegated: false,
                    ),
                  ]),
                ),
                bianka(),
                carla(),
                otto,
              ],
            ),
          );

          final deductions = rule.deduce(context, {
            antonId: {roomACell1, roomBCell1},
            biankaId: {roomACell2},
            carlaId: {roomACell1, roomBCell2},
            ottoId: {roomACell2, roomBCell2},
          });

          expect(deductions, hasLength(1));
          expect(deductions.single.excludedCellsByCharacterId, {
            antonId: {roomBCell1},
            carlaId: {roomBCell2},
          });
          expect(deductions.single.readCharacterIds, {
            antonId,
            biankaId,
            carlaId,
          });
          expect(
            segmentsAsText(deductions.single.title),
            'Anton: Er war allein mit Bianka und Carla',
          );
          expect(
            segmentsAsText(deductions.single.subtitle),
            'Anton, Bianka und Carla müssen im selben Raum sein.',
          );
        },
      );

      test(
        'excludes a room for owner and referenced persons in one multi-person '
        'step when an unmentioned third person is forced into that room',
        () {
          final context = SolverContext(
            buildTestPuzzle(
              roomRows: ['aaaa', 'aaaa', 'bbbb', 'bbbb'],
              characters: [
                anton(aloneWithClue(biankaId)),
                bianka(),
                carla(),
                otto,
              ],
            ),
          );

          final deductions = rule.deduce(context, {
            antonId: {roomACell1, roomBCell1},
            biankaId: {roomACell2, roomBCell2},
            carlaId: {roomACell1},
            ottoId: {roomACell2, roomBCell2},
          });

          expect(deductions, hasLength(1));
          expect(deductions.single.excludedCellsByCharacterId, {
            antonId: {roomACell1},
            biankaId: {roomACell2},
          });
          expect(deductions.single.readCharacterIds, {
            carlaId,
            antonId,
            biankaId,
          });
          expect(
            segmentsAsText(deductions.single.title),
            'Anton: Er war allein mit Bianka',
          );
          expect(
            segmentsAsText(deductions.single.subtitle),
            'Carla muss in der a sein, also können Anton und Bianka nicht in '
            'diesem Raum sein.',
          );
        },
      );

      test('bundles multiple third persons forced into the same room into one '
          'deduction and records all of them as read', () {
        final context = SolverContext(
          buildTestPuzzle(
            roomRows: ['aaaa', 'aaaa', 'bbbb', 'bbbb'],
            characters: [
              anton(aloneWithClue(biankaId)),
              bianka(),
              carla(),
              otto,
            ],
          ),
        );

        final deductions = rule.deduce(context, {
          antonId: {roomACell1, roomBCell1},
          biankaId: {roomACell2, roomBCell2},
          carlaId: {roomACell1},
          ottoId: {roomACell2},
        });

        expect(deductions, hasLength(1));
        expect(deductions.single.excludedCellsByCharacterId, {
          antonId: {roomACell1},
          biankaId: {roomACell2},
        });
        expect(deductions.single.readCharacterIds, {
          carlaId,
          ottoId,
          antonId,
          biankaId,
        });
        expect(
          segmentsAsText(deductions.single.subtitle),
          'Carla und Otto müssen in der a sein, also können Anton und '
          'Bianka nicht in diesem Raum sein.',
        );
      });

      test(
        'excludes a room for all unmentioned third persons in one multi-person '
        'step when owner and all referenced persons are forced into that room',
        () {
          final context = SolverContext(
            buildTestPuzzle(
              roomRows: ['aaaa', 'aaaa', 'bbbb', 'bbbb'],
              characters: [
                anton(aloneWithClue(biankaId)),
                bianka(),
                carla(),
                dora(),
                otto,
              ],
            ),
          );

          final deductions = rule.deduce(context, {
            antonId: {roomACell1},
            biankaId: {roomACell2},
            carlaId: {roomACell1, roomBCell1},
            doraId: {roomBCell2},
            ottoId: {roomACell2, roomBCell2},
          });

          expect(deductions, hasLength(1));
          expect(deductions.single.excludedCellsByCharacterId, {
            carlaId: {roomACell1},
            ottoId: {roomACell2},
          });
          expect(deductions.single.readCharacterIds, {
            antonId,
            biankaId,
            carlaId,
            ottoId,
          });
          expect(
            segmentsAsText(deductions.single.title),
            'Anton: Er war allein mit Bianka',
          );
          expect(
            segmentsAsText(deductions.single.subtitle),
            'Anton und Bianka müssen in der a sein, also kann keine andere '
            'Person in diesem Raum sein.',
          );
        },
      );
    });

    group('given an alone-with clue that is negated or role-based', () {
      const roomACell = CellPosition(column: 0, row: 0);
      const roomBCell = CellPosition(column: 0, row: 2);

      test('ignores negated alone-with clues', () {
        final context = SolverContext(
          buildTestPuzzle(
            roomRows: ['aa', 'aa', 'bb', 'bb'],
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
            ],
          ),
        );

        final deductions = rule.deduce(context, {
          antonId: {roomACell},
          biankaId: {roomACell, roomBCell},
        });

        expect(deductions, isEmpty);
      });

      test('ignores role-based alone-with clues', () {
        final context = SolverContext(
          buildTestPuzzle(
            roomRows: ['aa', 'aa', 'bb', 'bb'],
            characters: [anton(aloneWithGenderClue(Gender.woman)), bianka()],
          ),
        );

        final deductions = rule.deduce(context, {
          antonId: {roomACell},
          biankaId: {roomACell, roomBCell},
        });

        expect(deductions, isEmpty);
      });
    });
  });
}
