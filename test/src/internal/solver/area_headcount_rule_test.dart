import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/solver/area_headcount_rule.dart';
import 'package:murdoku_crafter/src/internal/solver/solver_context.dart';

import '../../solver/build_test_puzzle.dart';
import '../../solver/segments_as_text.dart';

void main() {
  group('AreaHeadcountRule', () {
    const rule = AreaHeadcountRule();

    group('given forced persons exceeding a person area-size clue', () {
      test(
        'excludes that area for the incompatible person and tracks reads',
        () {
          final context = SolverContext(
            buildTestPuzzle(
              areaRows: ['aaab', 'aaab', 'aaab', 'bbbb'],
              persons: [anton(), bianka(), carla(aloneClue()), dora()],
            ),
          );
          const a00 = CellPosition(column: 0, row: 0);
          const a10 = CellPosition(column: 1, row: 0);
          const a01 = CellPosition(column: 0, row: 1);
          const a11 = CellPosition(column: 1, row: 1);
          const a22 = CellPosition(column: 2, row: 2);
          const b30 = CellPosition(column: 3, row: 0);
          const b31 = CellPosition(column: 3, row: 1);
          const b32 = CellPosition(column: 3, row: 2);
          const b33 = CellPosition(column: 3, row: 3);
          const b03 = CellPosition(column: 0, row: 3);
          final options = {
            antonId: {a00, a10},
            biankaId: {a01, a11},
            carlaId: {a00, a01, b33},
            doraId: {a22, b03, b30, b31, b32, b33},
          };

          final deductions = rule.deduce(context, options);

          expect(deductions, hasLength(1));
          expect(deductions.single.excludedCellsByPersonId, {
            carlaId: {a00, a01},
          });
          expect(
            deductions.single.readPersonIds,
            containsAll([antonId, biankaId]),
          );
          expect(
            segmentsAsText(deductions.single.title),
            'In der a sind mindestens 2 Personen',
          );
        },
      );
    });

    group('given single-area rows', () {
      test(
        'computes minimum count and excludes area for smaller-area clues',
        () {
          final context = SolverContext(
            buildTestPuzzle(
              areaRows: ['aaaaa', 'aaaaa', 'aaaaa', 'bbbbb', 'bbbbb'],
              persons: [
                anton(),
                bianka(),
                carla(aloneWithClue(antonId)),
                dora(),
                otto,
              ],
            ),
          );
          final allCells = context.gridFacts.occupiableCells.toSet();
          final options = {
            antonId: {...allCells},
            biankaId: {...allCells},
            carlaId: {...allCells},
            doraId: {...allCells},
            ottoId: {...allCells},
          };
          final areaACells = context.gridFacts.areas
              .firstWhere((area) => area.label == 'a')
              .cells;

          final deductions = rule.deduce(context, options);

          expect(deductions, hasLength(1));
          expect(deductions.single.excludedCellsByPersonId, {
            carlaId: areaACells,
            ottoId: areaACells,
          });
          expect(
            deductions.single.readPersonIds,
            containsAll([antonId, biankaId, carlaId, doraId, ottoId]),
          );
          expect(
            segmentsAsText(deductions.single.title),
            'In der a sind mindestens 3 Personen',
          );
        },
      );

      test('adds forced persons who cannot sit on those single-area rows', () {
        final context = SolverContext(
          buildTestPuzzle(
            areaRows: ['aaaa', 'aaaa', 'aabb', 'bbbb'],
            persons: [anton(), bianka(), carla(aloneWithClue(antonId)), dora()],
          ),
        );
        final allCells = context.gridFacts.occupiableCells.toSet();
        const forcedCell = CellPosition(column: 0, row: 2);
        const otherForcedCell = CellPosition(column: 1, row: 2);
        final options = {
          antonId: {forcedCell, otherForcedCell},
          biankaId: {...allCells},
          carlaId: {...allCells},
          doraId: {...allCells},
        };
        final areaACells = context.gridFacts.areas
            .firstWhere((area) => area.label == 'a')
            .cells;

        final deductions = rule.deduce(context, options);

        expect(deductions, hasLength(1));
        expect(deductions.single.excludedCellsByPersonId, {
          carlaId: areaACells,
        });
        expect(
          segmentsAsText(deductions.single.title),
          'In der a sind mindestens 3 Personen',
        );
      });

      test('does not count single-area rows when rows exceed persons', () {
        final context = SolverContext(
          buildTestPuzzle(
            areaRows: ['aaa', 'aaa', 'bbb'],
            persons: [anton(), carla(aloneClue())],
          ),
        );
        final allCells = context.gridFacts.occupiableCells.toSet();
        final options = {
          antonId: {...allCells},
          carlaId: {...allCells},
        };

        expect(rule.deduce(context, options), isEmpty);
      });
    });

    group('given single-area columns', () {
      test(
        'computes minimum count and excludes area for smaller-area clues',
        () {
          final context = SolverContext(
            buildTestPuzzle(
              areaRows: ['aaabb', 'aaabb', 'aaabb', 'aaabb', 'aaabb'],
              persons: [
                anton(),
                bianka(),
                carla(aloneWithClue(antonId)),
                dora(),
                otto,
              ],
            ),
          );
          final allCells = context.gridFacts.occupiableCells.toSet();
          final options = {
            antonId: {...allCells},
            biankaId: {...allCells},
            carlaId: {...allCells},
            doraId: {...allCells},
            ottoId: {...allCells},
          };
          final areaACells = context.gridFacts.areas
              .firstWhere((area) => area.label == 'a')
              .cells;

          final deductions = rule.deduce(context, options);

          expect(deductions, hasLength(1));
          expect(deductions.single.excludedCellsByPersonId, {
            carlaId: areaACells,
            ottoId: areaACells,
          });
          expect(
            segmentsAsText(deductions.single.title),
            'In der a sind mindestens 3 Personen',
          );
        },
      );
    });

    group('given a forced person with a minimum area-size condition', () {
      test('raises minCount from an affirmative alone-with condition', () {
        final context = SolverContext(
          buildTestPuzzle(
            areaRows: ['aaab', 'aaab', 'aaab', 'bbbb'],
            persons: [
              anton(
                Clue([
                  const AloneWithCondition(
                    persons: [NamedPerson(biankaId), NamedPerson(doraId)],
                    isNegated: false,
                  ),
                ]),
              ),
              bianka(),
              carla(aloneWithClue(biankaId)),
              dora(),
            ],
          ),
        );
        final allCells = context.gridFacts.occupiableCells.toSet();
        final areaACells = context.gridFacts.areas
            .firstWhere((area) => area.label == 'a')
            .cells;
        final options = {
          antonId: {...areaACells},
          biankaId: {...allCells},
          carlaId: {...allCells},
          doraId: {...allCells},
        };

        final deductions = rule.deduce(context, options);

        expect(deductions, hasLength(1));
        expect(deductions.single.excludedCellsByPersonId, {
          carlaId: areaACells,
        });
        expect(deductions.single.readPersonIds, {antonId});
        expect(
          segmentsAsText(deductions.single.title),
          'In der a sind mindestens 3 Personen',
        );
      });

      test('raises minCount to 2 from a forced victim', () {
        final context = SolverContext(
          buildTestPuzzle(
            areaRows: ['aab', 'aab', 'aab'],
            persons: [anton(), carla(aloneClue()), otto],
          ),
        );
        final allCells = context.gridFacts.occupiableCells.toSet();
        final areaACells = context.gridFacts.areas
            .firstWhere((area) => area.label == 'a')
            .cells;
        final options = {
          antonId: {...allCells},
          carlaId: {...allCells},
          ottoId: {...areaACells},
        };

        final deductions = rule.deduce(context, options);

        expect(deductions, hasLength(1));
        expect(deductions.single.excludedCellsByPersonId, {
          carlaId: areaACells,
        });
        expect(deductions.single.readPersonIds, {ottoId});
      });

      test('raises minCount to 2 from a forced person with negated alone', () {
        final context = SolverContext(
          buildTestPuzzle(
            areaRows: ['aab', 'aab', 'aab'],
            persons: [
              anton(
                Clue([
                  AloneWithCountCondition(
                    count: 0,
                    isUnique: false,
                    isNegated: true,
                  ),
                ]),
              ),
              bianka(),
              carla(aloneClue()),
            ],
          ),
        );
        final allCells = context.gridFacts.occupiableCells.toSet();
        final areaACells = context.gridFacts.areas
            .firstWhere((area) => area.label == 'a')
            .cells;
        final options = {
          antonId: {...areaACells},
          biankaId: {...allCells},
          carlaId: {...allCells},
        };

        final deductions = rule.deduce(context, options);

        expect(deductions, hasLength(1));
        expect(deductions.single.excludedCellsByPersonId, {
          carlaId: areaACells,
        });
        expect(deductions.single.readPersonIds, {antonId});
      });
    });

    group('given maxCount smaller than a person area-size clue', () {
      test('excludes area from possible-person cap for exact-size clues', () {
        final context = SolverContext(
          buildTestPuzzle(
            areaRows: ['aab', 'aab', 'bbb'],
            persons: [
              anton(
                Clue([
                  const AloneWithCondition(
                    persons: [NamedPerson(biankaId), NamedPerson(carlaId)],
                    isNegated: false,
                  ),
                ]),
              ),
              bianka(),
              carla(),
            ],
          ),
        );
        final areaACells = context.gridFacts.areas
            .firstWhere((area) => area.label == 'a')
            .cells;
        final areaBCells = context.gridFacts.areas
            .firstWhere((area) => area.label == 'b')
            .cells;
        final options = {
          antonId: {...areaACells, ...areaBCells},
          biankaId: {...areaACells, ...areaBCells},
          carlaId: {...areaBCells},
        };

        final deductions = rule.deduce(context, options);

        expect(deductions, hasLength(1));
        expect(deductions.single.excludedCellsByPersonId, {
          antonId: areaACells,
        });
        expect(
          deductions.single.readPersonIds,
          containsAll([antonId, biankaId, carlaId]),
        );
        expect(
          segmentsAsText(deductions.single.title),
          'In der a sind höchstens 2 Personen',
        );
      });

      test('excludes area from distinct candidate rows for victim and negated alone', () {
        final context = SolverContext(
          buildTestPuzzle(
            areaRows: ['aaa', 'bbb', 'bbb'],
            persons: [
              anton(
                Clue([
                  AloneWithCountCondition(
                    count: 0,
                    isUnique: false,
                    isNegated: true,
                  ),
                ]),
              ),
              bianka(),
              otto,
            ],
          ),
        );
        final allCells = context.gridFacts.occupiableCells.toSet();
        final areaACells = context.gridFacts.areas
            .firstWhere((area) => area.label == 'a')
            .cells;
        final options = {
          antonId: {...allCells},
          biankaId: {...allCells},
          ottoId: {...allCells},
        };

        final deductions = rule.deduce(context, options);

        expect(deductions, hasLength(1));
        expect(deductions.single.excludedCellsByPersonId, {
          antonId: areaACells,
          ottoId: areaACells,
        });
        expect(
          segmentsAsText(deductions.single.title),
          'In der a ist höchstens 1 Person',
        );
      });

      test(
        'excludes area from distinct candidate columns for alone-with clue',
        () {
          final context = SolverContext(
            buildTestPuzzle(
              areaRows: ['abb', 'abb', 'abb'],
              persons: [anton(aloneWithClue(biankaId)), bianka(), carla()],
            ),
          );
          final allCells = context.gridFacts.occupiableCells.toSet();
          final areaACells = context.gridFacts.areas
              .firstWhere((area) => area.label == 'a')
              .cells;
          final options = {
            antonId: {...allCells},
            biankaId: {...allCells},
            carlaId: {...allCells},
          };

          final deductions = rule.deduce(context, options);

          expect(deductions, hasLength(1));
          expect(deductions.single.excludedCellsByPersonId, {
            antonId: areaACells,
          });
          expect(
            segmentsAsText(deductions.single.title),
            'In der a ist höchstens 1 Person',
          );
        },
      );
    });

    group('given a forced person with an upper-bounding area condition', () {
      test('caps maxCount at 1 from forced alone person', () {
        final context = SolverContext(
          buildTestPuzzle(
            areaRows: ['aabb', 'aabb', 'aabb', 'aabb'],
            persons: [
              anton(aloneClue()),
              bianka(aloneWithClue(carlaId)),
              carla(),
            ],
          ),
        );
        final allCells = context.gridFacts.occupiableCells.toSet();
        final areaACells = context.gridFacts.areas
            .firstWhere((area) => area.label == 'a')
            .cells;
        final options = {
          antonId: {...areaACells},
          biankaId: {...allCells},
          carlaId: {...allCells},
        };

        final deductions = rule.deduce(context, options);

        expect(deductions, hasLength(1));
        expect(deductions.single.excludedCellsByPersonId, {
          biankaId: areaACells,
          carlaId: areaACells,
        });
        expect(deductions.single.readPersonIds, {antonId});
      });

      test('caps maxCount at 1 from forced unique inArea person', () {
        final puzzle = buildTestPuzzle(
          areaRows: ['aabb', 'aabb', 'aabb', 'aabb'],
          persons: [anton(), bianka(aloneWithClue(carlaId)), carla()],
        );
        final context = SolverContext(
          buildTestPuzzle(
            areaRows: ['aabb', 'aabb', 'aabb', 'aabb'],
            persons: [
              anton(
                Clue([
                  InAreaCondition(
                    areas: {
                      AreaReference.of(
                        computeAreas(puzzle)
                            .firstWhere((area) => area.label == 'a'),
                      ),
                    },
                    isUnique: true,
                    isNegated: false,
                  ),
                ]),
              ),
              bianka(aloneWithClue(carlaId)),
              carla(),
            ],
          ),
        );
        final allCells = context.gridFacts.occupiableCells.toSet();
        final areaACells = context.gridFacts.areas
            .firstWhere((area) => area.label == 'a')
            .cells;
        final options = {
          antonId: {...areaACells},
          biankaId: {...allCells},
          carlaId: {...allCells},
        };

        final deductions = rule.deduce(context, options);

        expect(deductions, hasLength(1));
        expect(deductions.single.excludedCellsByPersonId, {
          biankaId: areaACells,
          carlaId: areaACells,
        });
        expect(deductions.single.readPersonIds, {antonId});
      });

      test('caps maxCount at 2 from forced victim', () {
        final context = SolverContext(
          buildTestPuzzle(
            areaRows: ['aaabbb', 'aaabbb', 'aaabbb'],
            persons: [
              anton(
                Clue([
                  AloneWithCountCondition(
                    count: 2,
                    isUnique: false,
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
        final allCells = context.gridFacts.occupiableCells.toSet();
        final areaACells = context.gridFacts.areas
            .firstWhere((area) => area.label == 'a')
            .cells;
        final options = {
          antonId: {...allCells},
          biankaId: {...allCells},
          carlaId: {...allCells},
          ottoId: {...areaACells},
        };

        final deductions = rule.deduce(context, options);

        expect(deductions, hasLength(1));
        expect(deductions.single.excludedCellsByPersonId, {
          antonId: areaACells,
        });
        expect(deductions.single.readPersonIds, {ottoId});
      });

      test(
        'caps maxCount at k + 1 from forced affirmative alone-with person',
        () {
          final context = SolverContext(
            buildTestPuzzle(
              areaRows: ['aaabbb', 'aaabbb', 'aaabbb'],
              persons: [
                anton(aloneWithClue(biankaId)),
                bianka(),
                carla(
                  Clue([
                    AloneWithCountCondition(
                      count: 2,
                      isUnique: false,
                      isNegated: false,
                    ),
                  ]),
                ),
                dora(),
              ],
            ),
          );
          final allCells = context.gridFacts.occupiableCells.toSet();
          final areaACells = context.gridFacts.areas
              .firstWhere((area) => area.label == 'a')
              .cells;
          final options = {
            antonId: {...areaACells},
            biankaId: {...allCells},
            carlaId: {...allCells},
            doraId: {...allCells},
          };

          final deductions = rule.deduce(context, options);

          expect(deductions, hasLength(1));
          expect(deductions.single.excludedCellsByPersonId, {
            carlaId: areaACells,
          });
          expect(deductions.single.readPersonIds, {antonId});
        },
      );
    });

    group('given an area at minimum capacity', () {
      test(
        'excludes all cells outside the area for possible persons in one step',
        () {
          final context = SolverContext(
            buildTestPuzzle(
              areaRows: ['aaaa', 'aaaa', 'bbbb', 'cccc'],
              persons: [anton(), bianka(), carla(), dora()],
            ),
          );
          final areaACells = context.gridFacts.areas
              .firstWhere((area) => area.label == 'a')
              .cells;
          final otherCells = context.gridFacts.occupiableCells
              .toSet()
              .difference(areaACells);
          final options = {
            antonId: {...areaACells, ...otherCells},
            biankaId: {...areaACells, ...otherCells},
            carlaId: {...otherCells},
            doraId: {...otherCells},
          };

          final deductions = rule.deduce(context, options);

          expect(deductions, hasLength(1));
          expect(deductions.single.excludedCellsByPersonId, {
            antonId: otherCells,
            biankaId: otherCells,
          });
          expect(
            deductions.single.readPersonIds,
            containsAll([antonId, biankaId, carlaId, doraId]),
          );
          expect(
            segmentsAsText(deductions.single.title),
            'In der a sind mindestens 2 Personen',
          );
        },
      );
    });

    group('given an area at maximum capacity', () {
      test('excludes that area for all other persons in one step', () {
        final context = SolverContext(
          buildTestPuzzle(
            areaRows: ['aaaa', 'aaaa', 'bbbb', 'cccc'],
            persons: [anton(), bianka(), carla(), dora()],
          ),
        );
        final areaACells = context.gridFacts.areas
            .firstWhere((area) => area.label == 'a')
            .cells;
        final otherCells = context.gridFacts.occupiableCells.toSet().difference(
          areaACells,
        );
        final options = {
          antonId: {...areaACells},
          biankaId: {...areaACells},
          carlaId: {...areaACells, ...otherCells},
          doraId: {...areaACells, ...otherCells},
        };

        final deductions = rule.deduce(context, options);

        expect(deductions, hasLength(1));
        expect(deductions.single.excludedCellsByPersonId, {
          carlaId: areaACells,
          doraId: areaACells,
        });
        expect(
          deductions.single.readPersonIds,
          containsAll([antonId, biankaId]),
        );
        expect(
          segmentsAsText(deductions.single.title),
          'In der a sind höchstens 2 Personen',
        );
      });
    });
  });
}
