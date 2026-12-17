import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/solver/room_headcount_rule.dart';
import 'package:murdoku_crafter/src/internal/solver/solver_context.dart';

import '../../solver/build_test_puzzle.dart';
import '../../solver/segments_as_text.dart';

void main() {
  group('RoomHeadcountRule', () {
    const rule = RoomHeadcountRule();

    group('given forced persons exceeding a person room-size clue', () {
      test(
        'excludes that room for the incompatible person and tracks reads',
        () {
          final context = SolverContext(
            buildTestPuzzle(
              roomRows: ['aaab', 'aaab', 'aaab', 'bbbb'],
              characters: [anton(), bianka(), carla(aloneClue()), dora()],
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
          expect(deductions.single.excludedCellsByCharacterId, {
            carlaId: {a00, a01},
          });
          expect(
            deductions.single.readCharacterIds,
            containsAll([antonId, biankaId]),
          );
          expect(
            segmentsAsText(deductions.single.title),
            'In der a sind mindestens 2 Personen',
          );
        },
      );
    });

    group('given single-room rows', () {
      test(
        'computes minimum count and excludes room for smaller-room clues',
        () {
          final context = SolverContext(
            buildTestPuzzle(
              roomRows: ['aaaaa', 'aaaaa', 'aaaaa', 'bbbbb', 'bbbbb'],
              characters: [
                anton(),
                bianka(),
                carla(aloneWithClue(antonId)),
                dora(),
                otto,
              ],
            ),
          );
          final allCells = context.mapFacts.occupiableCells.toSet();
          final options = {
            antonId: {...allCells},
            biankaId: {...allCells},
            carlaId: {...allCells},
            doraId: {...allCells},
            ottoId: {...allCells},
          };
          final roomACells = context.mapFacts.rooms
              .firstWhere((room) => room.label == 'a')
              .cells;

          final deductions = rule.deduce(context, options);

          expect(deductions, hasLength(1));
          expect(deductions.single.excludedCellsByCharacterId, {
            carlaId: roomACells,
            ottoId: roomACells,
          });
          expect(
            deductions.single.readCharacterIds,
            containsAll([antonId, biankaId, carlaId, doraId, ottoId]),
          );
          expect(
            segmentsAsText(deductions.single.title),
            'In der a sind mindestens 3 Personen',
          );
        },
      );

      test('adds forced persons who cannot sit on those single-room rows', () {
        final context = SolverContext(
          buildTestPuzzle(
            roomRows: ['aaaa', 'aaaa', 'aabb', 'bbbb'],
            characters: [
              anton(),
              bianka(),
              carla(aloneWithClue(antonId)),
              dora(),
            ],
          ),
        );
        final allCells = context.mapFacts.occupiableCells.toSet();
        const forcedCell = CellPosition(column: 0, row: 2);
        const otherForcedCell = CellPosition(column: 1, row: 2);
        final options = {
          antonId: {forcedCell, otherForcedCell},
          biankaId: {...allCells},
          carlaId: {...allCells},
          doraId: {...allCells},
        };
        final roomACells = context.mapFacts.rooms
            .firstWhere((room) => room.label == 'a')
            .cells;

        final deductions = rule.deduce(context, options);

        expect(deductions, hasLength(1));
        expect(deductions.single.excludedCellsByCharacterId, {
          carlaId: roomACells,
        });
        expect(
          segmentsAsText(deductions.single.title),
          'In der a sind mindestens 3 Personen',
        );
      });

      test('does not count single-room rows when rows exceed persons', () {
        final context = SolverContext(
          buildTestPuzzle(
            roomRows: ['aaa', 'aaa', 'bbb'],
            characters: [anton(), carla(aloneClue())],
          ),
        );
        final allCells = context.mapFacts.occupiableCells.toSet();
        final options = {
          antonId: {...allCells},
          carlaId: {...allCells},
        };

        expect(rule.deduce(context, options), isEmpty);
      });
    });

    group('given single-room columns', () {
      test(
        'computes minimum count and excludes room for smaller-room clues',
        () {
          final context = SolverContext(
            buildTestPuzzle(
              roomRows: ['aaabb', 'aaabb', 'aaabb', 'aaabb', 'aaabb'],
              characters: [
                anton(),
                bianka(),
                carla(aloneWithClue(antonId)),
                dora(),
                otto,
              ],
            ),
          );
          final allCells = context.mapFacts.occupiableCells.toSet();
          final options = {
            antonId: {...allCells},
            biankaId: {...allCells},
            carlaId: {...allCells},
            doraId: {...allCells},
            ottoId: {...allCells},
          };
          final roomACells = context.mapFacts.rooms
              .firstWhere((room) => room.label == 'a')
              .cells;

          final deductions = rule.deduce(context, options);

          expect(deductions, hasLength(1));
          expect(deductions.single.excludedCellsByCharacterId, {
            carlaId: roomACells,
            ottoId: roomACells,
          });
          expect(
            segmentsAsText(deductions.single.title),
            'In der a sind mindestens 3 Personen',
          );
        },
      );
    });

    group('given a forced person with a minimum room-size condition', () {
      test('raises minCount from an affirmative alone-with condition', () {
        final context = SolverContext(
          buildTestPuzzle(
            roomRows: ['aaab', 'aaab', 'aaab', 'bbbb'],
            characters: [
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
        final allCells = context.mapFacts.occupiableCells.toSet();
        final roomACells = context.mapFacts.rooms
            .firstWhere((room) => room.label == 'a')
            .cells;
        final options = {
          antonId: {...roomACells},
          biankaId: {...allCells},
          carlaId: {...allCells},
          doraId: {...allCells},
        };

        final deductions = rule.deduce(context, options);

        expect(deductions, hasLength(1));
        expect(deductions.single.excludedCellsByCharacterId, {
          carlaId: roomACells,
        });
        expect(deductions.single.readCharacterIds, {antonId});
        expect(
          segmentsAsText(deductions.single.title),
          'In der a sind mindestens 3 Personen',
        );
      });

      test('raises minCount to 2 from a forced victim', () {
        final context = SolverContext(
          buildTestPuzzle(
            roomRows: ['aab', 'aab', 'aab'],
            characters: [anton(), carla(aloneClue()), otto],
          ),
        );
        final allCells = context.mapFacts.occupiableCells.toSet();
        final roomACells = context.mapFacts.rooms
            .firstWhere((room) => room.label == 'a')
            .cells;
        final options = {
          antonId: {...allCells},
          carlaId: {...allCells},
          ottoId: {...roomACells},
        };

        final deductions = rule.deduce(context, options);

        expect(deductions, hasLength(1));
        expect(deductions.single.excludedCellsByCharacterId, {
          carlaId: roomACells,
        });
        expect(deductions.single.readCharacterIds, {ottoId});
      });

      test('raises minCount to 2 from a forced person with negated alone', () {
        final context = SolverContext(
          buildTestPuzzle(
            roomRows: ['aab', 'aab', 'aab'],
            characters: [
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
        final allCells = context.mapFacts.occupiableCells.toSet();
        final roomACells = context.mapFacts.rooms
            .firstWhere((room) => room.label == 'a')
            .cells;
        final options = {
          antonId: {...roomACells},
          biankaId: {...allCells},
          carlaId: {...allCells},
        };

        final deductions = rule.deduce(context, options);

        expect(deductions, hasLength(1));
        expect(deductions.single.excludedCellsByCharacterId, {
          carlaId: roomACells,
        });
        expect(deductions.single.readCharacterIds, {antonId});
      });
    });

    group('given maxCount smaller than a person room-size clue', () {
      test('excludes room from possible-person cap for exact-size clues', () {
        final context = SolverContext(
          buildTestPuzzle(
            roomRows: ['aab', 'aab', 'bbb'],
            characters: [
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
        final roomACells = context.mapFacts.rooms
            .firstWhere((room) => room.label == 'a')
            .cells;
        final roomBCells = context.mapFacts.rooms
            .firstWhere((room) => room.label == 'b')
            .cells;
        final options = {
          antonId: {...roomACells, ...roomBCells},
          biankaId: {...roomACells, ...roomBCells},
          carlaId: {...roomBCells},
        };

        final deductions = rule.deduce(context, options);

        expect(deductions, hasLength(1));
        expect(deductions.single.excludedCellsByCharacterId, {
          antonId: roomACells,
        });
        expect(
          deductions.single.readCharacterIds,
          containsAll([antonId, biankaId, carlaId]),
        );
        expect(
          segmentsAsText(deductions.single.title),
          'In der a sind höchstens 2 Personen',
        );
      });

      test('excludes room from distinct candidate rows for victim and negated alone', () {
        final context = SolverContext(
          buildTestPuzzle(
            roomRows: ['aaa', 'bbb', 'bbb'],
            characters: [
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
        final allCells = context.mapFacts.occupiableCells.toSet();
        final roomACells = context.mapFacts.rooms
            .firstWhere((room) => room.label == 'a')
            .cells;
        final options = {
          antonId: {...allCells},
          biankaId: {...allCells},
          ottoId: {...allCells},
        };

        final deductions = rule.deduce(context, options);

        expect(deductions, hasLength(1));
        expect(deductions.single.excludedCellsByCharacterId, {
          antonId: roomACells,
          ottoId: roomACells,
        });
        expect(
          segmentsAsText(deductions.single.title),
          'In der a ist höchstens 1 Person',
        );
      });

      test(
        'excludes room from distinct candidate columns for alone-with clue',
        () {
          final context = SolverContext(
            buildTestPuzzle(
              roomRows: ['abb', 'abb', 'abb'],
              characters: [anton(aloneWithClue(biankaId)), bianka(), carla()],
            ),
          );
          final allCells = context.mapFacts.occupiableCells.toSet();
          final roomACells = context.mapFacts.rooms
              .firstWhere((room) => room.label == 'a')
              .cells;
          final options = {
            antonId: {...allCells},
            biankaId: {...allCells},
            carlaId: {...allCells},
          };

          final deductions = rule.deduce(context, options);

          expect(deductions, hasLength(1));
          expect(deductions.single.excludedCellsByCharacterId, {
            antonId: roomACells,
          });
          expect(
            segmentsAsText(deductions.single.title),
            'In der a ist höchstens 1 Person',
          );
        },
      );
    });

    group('given a forced person with an upper-bounding room condition', () {
      test('caps maxCount at 1 from forced alone person', () {
        final context = SolverContext(
          buildTestPuzzle(
            roomRows: ['aabb', 'aabb', 'aabb', 'aabb'],
            characters: [
              anton(aloneClue()),
              bianka(aloneWithClue(carlaId)),
              carla(),
            ],
          ),
        );
        final allCells = context.mapFacts.occupiableCells.toSet();
        final roomACells = context.mapFacts.rooms
            .firstWhere((room) => room.label == 'a')
            .cells;
        final options = {
          antonId: {...roomACells},
          biankaId: {...allCells},
          carlaId: {...allCells},
        };

        final deductions = rule.deduce(context, options);

        expect(deductions, hasLength(1));
        expect(deductions.single.excludedCellsByCharacterId, {
          biankaId: roomACells,
          carlaId: roomACells,
        });
        expect(deductions.single.readCharacterIds, {antonId});
      });

      test('caps maxCount at 1 from forced unique inRoom person', () {
        final puzzle = buildTestPuzzle(
          roomRows: ['aabb', 'aabb', 'aabb', 'aabb'],
          characters: [anton(), bianka(aloneWithClue(carlaId)), carla()],
        );
        final context = SolverContext(
          buildTestPuzzle(
            roomRows: ['aabb', 'aabb', 'aabb', 'aabb'],
            characters: [
              anton(
                Clue([
                  InRoomCondition(
                    rooms: {
                      RoomReference.of(
                        computeRooms(puzzle)
                            .firstWhere((room) => room.label == 'a'),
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
        final allCells = context.mapFacts.occupiableCells.toSet();
        final roomACells = context.mapFacts.rooms
            .firstWhere((room) => room.label == 'a')
            .cells;
        final options = {
          antonId: {...roomACells},
          biankaId: {...allCells},
          carlaId: {...allCells},
        };

        final deductions = rule.deduce(context, options);

        expect(deductions, hasLength(1));
        expect(deductions.single.excludedCellsByCharacterId, {
          biankaId: roomACells,
          carlaId: roomACells,
        });
        expect(deductions.single.readCharacterIds, {antonId});
      });

      test('caps maxCount at 2 from forced victim', () {
        final context = SolverContext(
          buildTestPuzzle(
            roomRows: ['aaabbb', 'aaabbb', 'aaabbb'],
            characters: [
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
        final allCells = context.mapFacts.occupiableCells.toSet();
        final roomACells = context.mapFacts.rooms
            .firstWhere((room) => room.label == 'a')
            .cells;
        final options = {
          antonId: {...allCells},
          biankaId: {...allCells},
          carlaId: {...allCells},
          ottoId: {...roomACells},
        };

        final deductions = rule.deduce(context, options);

        expect(deductions, hasLength(1));
        expect(deductions.single.excludedCellsByCharacterId, {
          antonId: roomACells,
        });
        expect(deductions.single.readCharacterIds, {ottoId});
      });

      test(
        'caps maxCount at k + 1 from forced affirmative alone-with person',
        () {
          final context = SolverContext(
            buildTestPuzzle(
              roomRows: ['aaabbb', 'aaabbb', 'aaabbb'],
              characters: [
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
          final allCells = context.mapFacts.occupiableCells.toSet();
          final roomACells = context.mapFacts.rooms
              .firstWhere((room) => room.label == 'a')
              .cells;
          final options = {
            antonId: {...roomACells},
            biankaId: {...allCells},
            carlaId: {...allCells},
            doraId: {...allCells},
          };

          final deductions = rule.deduce(context, options);

          expect(deductions, hasLength(1));
          expect(deductions.single.excludedCellsByCharacterId, {
            carlaId: roomACells,
          });
          expect(deductions.single.readCharacterIds, {antonId});
        },
      );
    });

    group('given a room at minimum capacity', () {
      test(
        'excludes all cells outside the room for possible persons in one step',
        () {
          final context = SolverContext(
            buildTestPuzzle(
              roomRows: ['aaaa', 'aaaa', 'bbbb', 'cccc'],
              characters: [anton(), bianka(), carla(), dora()],
            ),
          );
          final roomACells = context.mapFacts.rooms
              .firstWhere((room) => room.label == 'a')
              .cells;
          final otherCells = context.mapFacts.occupiableCells
              .toSet()
              .difference(roomACells);
          final options = {
            antonId: {...roomACells, ...otherCells},
            biankaId: {...roomACells, ...otherCells},
            carlaId: {...otherCells},
            doraId: {...otherCells},
          };

          final deductions = rule.deduce(context, options);

          expect(deductions, hasLength(1));
          expect(deductions.single.excludedCellsByCharacterId, {
            antonId: otherCells,
            biankaId: otherCells,
          });
          expect(
            deductions.single.readCharacterIds,
            containsAll([antonId, biankaId, carlaId, doraId]),
          );
          expect(
            segmentsAsText(deductions.single.title),
            'In der a sind mindestens 2 Personen',
          );
        },
      );
    });

    group('given a room at maximum capacity', () {
      test('excludes that room for all other persons in one step', () {
        final context = SolverContext(
          buildTestPuzzle(
            roomRows: ['aaaa', 'aaaa', 'bbbb', 'cccc'],
            characters: [anton(), bianka(), carla(), dora()],
          ),
        );
        final roomACells = context.mapFacts.rooms
            .firstWhere((room) => room.label == 'a')
            .cells;
        final otherCells = context.mapFacts.occupiableCells.toSet().difference(
          roomACells,
        );
        final options = {
          antonId: {...roomACells},
          biankaId: {...roomACells},
          carlaId: {...roomACells, ...otherCells},
          doraId: {...roomACells, ...otherCells},
        };

        final deductions = rule.deduce(context, options);

        expect(deductions, hasLength(1));
        expect(deductions.single.excludedCellsByCharacterId, {
          carlaId: roomACells,
          doraId: roomACells,
        });
        expect(
          deductions.single.readCharacterIds,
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
