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
              areaRows: ['aaa', 'aaa', 'aaa'],
              persons: [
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
          expect(deductions.single.excludedCellsByPersonId, {
            biankaId: {middleCenter, bottomRight},
          });
          expect(deductions.single.readPersonIds, {antonId, biankaId});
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
              areaRows: ['aaa', 'aaa', 'aaa'],
              persons: [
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
          expect(deductions.single.excludedCellsByPersonId, {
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
            areaRows: ['aaa', 'aaa', 'aaa'],
            persons: [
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
        expect(deductions.single.excludedCellsByPersonId, {
          biankaId: {bottomRight},
        });
      });

      test('returns empty when every referenced cell has a compatible owner '
          'cell', () {
        const topLeft = CellPosition(column: 0, row: 0);
        const bottomRight = CellPosition(column: 2, row: 2);
        final context = SolverContext(
          buildTestPuzzle(
            areaRows: ['aaa', 'aaa', 'aaa'],
            persons: [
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
            areaRows: ['aaa', 'aaa', 'aaa'],
            persons: [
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
            areaRows: ['aaa', 'aaa', 'aaa'],
            objects: {topLeft: ObjectType.flower},
            persons: [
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
      const areaACell1 = CellPosition(column: 0, row: 0);
      const areaACell2 = CellPosition(column: 1, row: 1);
      const areaBCell1 = CellPosition(column: 0, row: 2);
      const areaBCell2 = CellPosition(column: 1, row: 3);

      test(
        'restricts referenced persons and owner to areas every member of the '
        'group can still occupy in one multi-person step',
        () {
          final context = SolverContext(
            buildTestPuzzle(
              areaRows: ['aaaa', 'aaaa', 'bbbb', 'bbbb'],
              persons: [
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
            antonId: {areaACell1, areaBCell1},
            biankaId: {areaACell2},
            carlaId: {areaACell1, areaBCell2},
            ottoId: {areaACell2, areaBCell2},
          });

          expect(deductions, hasLength(1));
          expect(deductions.single.excludedCellsByPersonId, {
            antonId: {areaBCell1},
            carlaId: {areaBCell2},
          });
          expect(deductions.single.readPersonIds, {antonId, biankaId, carlaId});
          expect(
            segmentsAsText(deductions.single.title),
            'Anton: Er war allein mit Bianka und Carla',
          );
          expect(
            segmentsAsText(deductions.single.subtitle),
            'Anton, Bianka und Carla müssen im selben Bereich sein.',
          );
        },
      );

      test(
        'excludes an area for owner and referenced persons in one multi-person '
        'step when an unmentioned third person is forced into that area',
        () {
          final context = SolverContext(
            buildTestPuzzle(
              areaRows: ['aaaa', 'aaaa', 'bbbb', 'bbbb'],
              persons: [
                anton(aloneWithClue(biankaId)),
                bianka(),
                carla(),
                otto,
              ],
            ),
          );

          final deductions = rule.deduce(context, {
            antonId: {areaACell1, areaBCell1},
            biankaId: {areaACell2, areaBCell2},
            carlaId: {areaACell1},
            ottoId: {areaACell2, areaBCell2},
          });

          expect(deductions, hasLength(1));
          expect(deductions.single.excludedCellsByPersonId, {
            antonId: {areaACell1},
            biankaId: {areaACell2},
          });
          expect(deductions.single.readPersonIds, {carlaId, antonId, biankaId});
          expect(
            segmentsAsText(deductions.single.title),
            'Anton: Er war allein mit Bianka',
          );
          expect(
            segmentsAsText(deductions.single.subtitle),
            'Carla muss in der a sein, also können Anton und Bianka nicht in '
            'diesem Bereich sein.',
          );
        },
      );

      test('bundles multiple third persons forced into the same area into one '
          'deduction and records all of them as read', () {
        final context = SolverContext(
          buildTestPuzzle(
            areaRows: ['aaaa', 'aaaa', 'bbbb', 'bbbb'],
            persons: [anton(aloneWithClue(biankaId)), bianka(), carla(), otto],
          ),
        );

        final deductions = rule.deduce(context, {
          antonId: {areaACell1, areaBCell1},
          biankaId: {areaACell2, areaBCell2},
          carlaId: {areaACell1},
          ottoId: {areaACell2},
        });

        expect(deductions, hasLength(1));
        expect(deductions.single.excludedCellsByPersonId, {
          antonId: {areaACell1},
          biankaId: {areaACell2},
        });
        expect(deductions.single.readPersonIds, {
          carlaId,
          ottoId,
          antonId,
          biankaId,
        });
        expect(
          segmentsAsText(deductions.single.subtitle),
          'Carla und Otto müssen in der a sein, also können Anton und '
          'Bianka nicht in diesem Bereich sein.',
        );
      });

      test(
        'excludes an area for all unmentioned third persons in one multi-person '
        'step when owner and all referenced persons are forced into that area',
        () {
          final context = SolverContext(
            buildTestPuzzle(
              areaRows: ['aaaa', 'aaaa', 'bbbb', 'bbbb'],
              persons: [
                anton(aloneWithClue(biankaId)),
                bianka(),
                carla(),
                dora(),
                otto,
              ],
            ),
          );

          final deductions = rule.deduce(context, {
            antonId: {areaACell1},
            biankaId: {areaACell2},
            carlaId: {areaACell1, areaBCell1},
            doraId: {areaBCell2},
            ottoId: {areaACell2, areaBCell2},
          });

          expect(deductions, hasLength(1));
          expect(deductions.single.excludedCellsByPersonId, {
            carlaId: {areaACell1},
            ottoId: {areaACell2},
          });
          expect(deductions.single.readPersonIds, {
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
            'Person in diesem Bereich sein.',
          );
        },
      );
    });

    group('given an alone-with clue that is negated or role-based', () {
      const areaACell = CellPosition(column: 0, row: 0);
      const areaBCell = CellPosition(column: 0, row: 2);

      test('ignores negated alone-with clues', () {
        final context = SolverContext(
          buildTestPuzzle(
            areaRows: ['aa', 'aa', 'bb', 'bb'],
            persons: [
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
          antonId: {areaACell},
          biankaId: {areaACell, areaBCell},
        });

        expect(deductions, isEmpty);
      });

      test('ignores role-based alone-with clues', () {
        final context = SolverContext(
          buildTestPuzzle(
            areaRows: ['aa', 'aa', 'bb', 'bb'],
            persons: [anton(aloneWithGenderClue(Gender.woman)), bianka()],
          ),
        );

        final deductions = rule.deduce(context, {
          antonId: {areaACell},
          biankaId: {areaACell, areaBCell},
        });

        expect(deductions, isEmpty);
      });
    });
  });
}
