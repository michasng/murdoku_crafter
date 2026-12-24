import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/editor/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';
import 'package:murdoku_crafter/src/solver/index.dart';
import 'package:murdoku_crafter/src/theme/index.dart';

import '../create_test_puzzle.dart';
import '../domain/name_source_fake.dart';
import '../multi_cell_variant_of.dart';
import '../persistence/puzzle_repository_fake.dart';
import '../solver/puzzle_solver_stub.dart';

void main() {
  group('PuzzleEditorController', () {
    const topLeft = CellPosition(column: 0, row: 0);
    const difficulty = 7;
    late PuzzleRepositoryFake repository;
    late PuzzleSolverStub solver;
    late PuzzleEditorController controller;

    setUp(() {
      repository = PuzzleRepositoryFake();
      solver = PuzzleSolverStub();
      controller = PuzzleEditorController(
        repository: repository,
        solver: solver.solve,
        skinPicker: SkinPicker(
          random: Random(1),
          skins: const [Skin.defaultSkin, Skin('alex')],
        ),
        nameGenerator: CharacterNameGenerator(
          random: Random(1),
          nameSource: const NameSourceFake(),
        ),
        puzzle: createTestPuzzle(id: '1', name: 'Villa'),
      );
    });

    group('when a room definition is created', () {
      setUp(() {
        controller.createRoomDefinition(
          name: 'Küche',
          texture: RoomTexture('wasser'),
        );
      });

      test('then it is added and selected as the tool', () {
        final kitchen = controller.puzzle.roomDefinitions.last;
        expect(kitchen.name, 'Küche');
        expect(kitchen.texture, RoomTexture('wasser'));
        expect(controller.selectedTool, RoomTool(kitchen.id));
      });

      test('then its ID differs from every other room definition', () {
        controller.createRoomDefinition(
          name: 'Bad',
          texture: RoomTexture('wasser'),
        );

        final ids = controller.puzzle.roomDefinitions.map((room) => room.id);
        expect(ids.toSet(), hasLength(3));
      });

      test('when a cell is painted, then it belongs to that room', () {
        controller.applySelectedToolAt(topLeft);

        final rooms = computeRooms(controller.puzzle);
        expect(rooms.map((room) => room.label), ['Küche', 'Wald']);
        expect(rooms.first.cells, {topLeft});
      });

      test(
        'when two unconnected cells are painted, then the rooms are numbered',
        () {
          controller
            ..applySelectedToolAt(topLeft)
            ..applySelectedToolAt(const CellPosition(column: 3, row: 0));

          expect(computeRooms(controller.puzzle).map((room) => room.label), [
            'Küche 1',
            'Wald',
            'Küche 2',
          ]);
        },
      );

      test(
        'when a cell of another room is hovered, then the room\'s texture is '
        'previewed',
        () {
          expect(
            controller.cursorPreviewAt(topLeft),
            CursorPreview({
              topLeft: CellCursorPreview(placed: {const RoomTextureVisual(1)}),
            }),
          );
        },
      );

      test('when a cell of the selected room is hovered, then nothing is '
          'previewed', () {
        controller.applySelectedToolAt(topLeft);

        expect(controller.cursorPreviewAt(topLeft), CursorPreview.none);
      });
    });

    group('when the eraser is selected', () {
      setUp(() => controller.selectTool(const EraserTool()));

      void givenTopLeftCell(Cell cell) {
        final cells = [...controller.puzzle.cells];
        cells[0] = cell;
        controller = PuzzleEditorController(
          repository: repository,
          solver: solver.solve,
          nameGenerator: controller.nameGenerator,
          skinPicker: controller.skinPicker,
          puzzle: controller.puzzle.copyWith(cells: cells),
        )..selectTool(const EraserTool());
      }

      test('when a cell is erased, then it is empty', () {
        controller.applySelectedToolAt(topLeft);

        expect(controller.puzzle.cellAt(topLeft), Cell.empty);
      });

      test(
        'given a furnished cell, when erased, then each tap removes one layer',
        () {
          givenTopLeftCell(
            const Cell(
              roomDefinitionId: 0,
              roomId: 0,
              objectType: ObjectType.flower,
            ),
          );

          final erasedCells = [
            for (var tapCount = 0; tapCount < 2; tapCount++)
              (controller..applySelectedToolAt(topLeft)).puzzle.cellAt(topLeft),
          ];

          expect(erasedCells, [
            const Cell(roomDefinitionId: 0, roomId: 0),
            Cell.empty,
          ]);
        },
      );

      test('when an empty cell is erased, then nobody is notified', () {
        controller.applySelectedToolAt(topLeft);
        var notificationCount = 0;
        controller.addListener(() => notificationCount++);

        controller.applySelectedToolAt(topLeft);

        expect(notificationCount, 0);
      });

      test(
        'given a cell with an object, when it is hovered, then the object\'s '
        'picture is previewed for removal',
        () {
          givenTopLeftCell(
            const Cell(
              roomDefinitionId: 0,
              roomId: 0,
              objectType: ObjectType.flower,
            ),
          );

          expect(
            controller.cursorPreviewAt(topLeft),
            CursorPreview({
              topLeft: CellCursorPreview(
                erased: {const ObjectPictureVisual(ObjectType.flower)},
              ),
            }),
          );
        },
      );

      test('given a bare cell, when it is hovered, then its room fill is '
          'previewed for removal', () {
        expect(
          controller.cursorPreviewAt(topLeft),
          CursorPreview({
            topLeft: CellCursorPreview(erased: {const RoomTextureVisual(0)}),
          }),
        );
      });

      test(
        'given an empty cell, when it is hovered, then nothing is previewed',
        () {
          controller.applySelectedToolAt(topLeft);

          expect(controller.cursorPreviewAt(topLeft), CursorPreview.none);
        },
      );
    });

    group('when an object tool is selected', () {
      setUp(() => controller.selectTool(ObjectTool(ObjectType.craftingTable)));

      test('when a cell is tapped, then the object is placed there', () {
        controller.applySelectedToolAt(topLeft);

        expect(
          controller.puzzle.cellAt(topLeft),
          const Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.craftingTable,
          ),
        );
      });

      test('given a furnished cell, then its object is replaced', () {
        controller
          ..applySelectedToolAt(topLeft)
          ..selectTool(ObjectTool(ObjectType.flower))
          ..applySelectedToolAt(topLeft);

        expect(controller.puzzle.cellAt(topLeft).objectType, ObjectType.flower);
      });

      test('given an empty cell, then nothing is placed', () {
        controller
          ..selectTool(const EraserTool())
          ..applySelectedToolAt(topLeft)
          ..selectTool(ObjectTool(ObjectType.craftingTable))
          ..applySelectedToolAt(topLeft);

        expect(controller.puzzle.cellAt(topLeft), Cell.empty);
      });

      test('given a free cell, when it is hovered, then the object\'s picture '
          'is previewed', () {
        expect(
          controller.cursorPreviewAt(topLeft),
          CursorPreview({
            topLeft: CellCursorPreview(
              placed: {const ObjectPictureVisual(ObjectType.craftingTable)},
            ),
          }),
        );
      });

      test('given another object, when the cell is hovered, then the object\'s '
          'picture is previewed', () {
        controller
          ..selectTool(ObjectTool(ObjectType.flower))
          ..applySelectedToolAt(topLeft)
          ..selectTool(ObjectTool(ObjectType.craftingTable));

        expect(
          controller.cursorPreviewAt(topLeft),
          CursorPreview({
            topLeft: CellCursorPreview(
              placed: {const ObjectPictureVisual(ObjectType.craftingTable)},
            ),
          }),
        );
      });

      test('given the same object, when its cell is hovered, then the object '
          'is previewed for removal', () {
        controller.applySelectedToolAt(topLeft);

        expect(
          controller.cursorPreviewAt(topLeft),
          CursorPreview({
            topLeft: CellCursorPreview(
              erased: {const ObjectPictureVisual(ObjectType.craftingTable)},
            ),
          }),
        );
      });

      test('given the same object, when its cell is tapped, then it is '
          'erased', () {
        controller
          ..applySelectedToolAt(topLeft)
          ..applySelectedToolAt(topLeft);

        expect(
          controller.puzzle.cellAt(topLeft),
          const Cell(roomDefinitionId: 0, roomId: 0),
        );
      });

      group('given a variant of a placed object', () {
        const poppy = ObjectVariant('poppy');

        setUp(
          () => controller
            ..selectTool(ObjectTool(ObjectType.flower))
            ..applySelectedToolAt(topLeft)
            ..selectTool(ObjectTool(ObjectType.flower, variant: poppy)),
        );

        test('when another variant is hovered, then it is previewed', () {
          expect(
            controller.cursorPreviewAt(topLeft),
            CursorPreview({
              topLeft: CellCursorPreview(
                placed: {
                  const ObjectPictureVisual(ObjectType.flower, variant: poppy),
                },
              ),
            }),
          );
        });

        test('when another variant is tapped, then the variant is swapped '
            'in place', () {
          controller.applySelectedToolAt(topLeft);

          expect(
            controller.puzzle.cellAt(topLeft),
            const Cell(
              roomDefinitionId: 0,
              roomId: 0,
              objectType: ObjectType.flower,
              objectVariant: poppy,
            ),
          );
        });

        test('when the same variant is hovered, then it is previewed for '
            'removal', () {
          controller.applySelectedToolAt(topLeft);

          expect(
            controller.cursorPreviewAt(topLeft),
            CursorPreview({
              topLeft: CellCursorPreview(
                erased: {
                  const ObjectPictureVisual(ObjectType.flower, variant: poppy),
                },
              ),
            }),
          );
        });

        test('when the same variant is tapped, then it is erased', () {
          controller
            ..applySelectedToolAt(topLeft)
            ..applySelectedToolAt(topLeft);

          expect(
            controller.puzzle.cellAt(topLeft),
            const Cell(roomDefinitionId: 0, roomId: 0),
          );
        });

        test('when the default variant is tapped on another variant, then the '
            'cell stores no variant', () {
          controller
            ..applySelectedToolAt(topLeft)
            ..selectTool(ObjectTool(ObjectType.flower))
            ..applySelectedToolAt(topLeft);

          expect(
            controller.puzzle.cellAt(topLeft),
            const Cell(
              roomDefinitionId: 0,
              roomId: 0,
              objectType: ObjectType.flower,
            ),
          );
        });
      });

      group('when dragging across cells in a stroke', () {
        const col1 = CellPosition(column: 1, row: 0);
        const col2 = CellPosition(column: 2, row: 0);
        const col3 = CellPosition(column: 3, row: 0);

        test('given the stroke starts on an empty cell, then it locks to '
            'placing and does not erase matching objects or flicker on '
            're-entry', () {
          controller
            ..applySelectedToolAt(col1)
            ..selectTool(ObjectTool(ObjectType.flower))
            ..applySelectedToolAt(col2)
            ..selectTool(ObjectTool(ObjectType.craftingTable))
            ..applySelectedToolInStrokeAt(topLeft)
            ..applySelectedToolInStrokeAt(col1)
            ..applySelectedToolInStrokeAt(col2)
            ..applySelectedToolInStrokeAt(topLeft)
            ..endToolStroke();

          for (final position in [topLeft, col1, col2]) {
            expect(
              controller.puzzle.cellAt(position).objectType,
              ObjectType.craftingTable,
            );
          }

          controller.applySelectedToolAt(topLeft);
          expect(controller.puzzle.cellAt(topLeft).objectType, isNull);
        });

        test('given the stroke starts on a matching object, then it locks to '
            'erasing only matching objects and leaves empty cells and other '
            'objects untouched', () {
          controller
            ..applySelectedToolAt(topLeft)
            ..applySelectedToolAt(col2)
            ..selectTool(ObjectTool(ObjectType.flower))
            ..applySelectedToolAt(col3)
            ..selectTool(ObjectTool(ObjectType.craftingTable))
            ..applySelectedToolInStrokeAt(topLeft)
            ..applySelectedToolInStrokeAt(col1)
            ..applySelectedToolInStrokeAt(col2)
            ..applySelectedToolInStrokeAt(col3)
            ..applySelectedToolInStrokeAt(topLeft)
            ..endToolStroke();

          expect(controller.puzzle.cellAt(topLeft).objectType, isNull);
          expect(controller.puzzle.cellAt(col1).objectType, isNull);
          expect(controller.puzzle.cellAt(col2).objectType, isNull);
          expect(controller.puzzle.cellAt(col3).objectType, ObjectType.flower);

          controller.applySelectedToolAt(topLeft);
          expect(
            controller.puzzle.cellAt(topLeft).objectType,
            ObjectType.craftingTable,
          );
        });

        test('given the stroke starts on a no-room cell, then it locks on the '
            'first actionable cell', () {
          controller
            ..selectTool(const EraserTool())
            ..applySelectedToolAt(topLeft)
            ..selectTool(ObjectTool(ObjectType.craftingTable))
            ..applySelectedToolAt(col1)
            ..applySelectedToolInStrokeAt(topLeft)
            ..applySelectedToolInStrokeAt(col1)
            ..applySelectedToolInStrokeAt(col2)
            ..endToolStroke();

          expect(controller.puzzle.cellAt(col1).objectType, isNull);
          expect(controller.puzzle.cellAt(col2).objectType, isNull);
        });
      });
    });

    group('given an unused room definition', () {
      setUp(() {
        controller.createRoomDefinition(
          name: 'Küche',
          texture: RoomTexture('wasser'),
        );
      });

      test('when it is updated, then its properties change in place', () {
        final kitchenId = controller.puzzle.roomDefinitions.last.id;

        controller.updateRoomDefinition(
          kitchenId,
          name: 'Keller',
          texture: RoomTexture('lava'),
          gender: GrammaticalGender.masculine,
        );

        expect(
          controller.puzzle.roomDefinitions.last,
          RoomDefinition(
            id: kitchenId,
            name: 'Keller',
            texture: RoomTexture('lava'),
            gender: GrammaticalGender.masculine,
          ),
        );
        expect(controller.puzzle.roomDefinitions, hasLength(2));
      });

      test('then it can be deleted', () {
        final kitchenId = controller.puzzle.roomDefinitions.last.id;

        expect(controller.isRoomDefinitionDeletable(kitchenId), isTrue);
      });

      test('when it is deleted, then it is removed', () {
        final kitchenId = controller.puzzle.roomDefinitions.last.id;

        controller.deleteRoomDefinition(kitchenId);

        expect(controller.puzzle.roomDefinitions.map((room) => room.name), [
          'Wald',
        ]);
      });

      test(
        'when it is deleted while selected, then the eraser is selected',
        () {
          final kitchenId = controller.puzzle.roomDefinitions.last.id;

          controller.deleteRoomDefinition(kitchenId);

          expect(controller.selectedTool, const EraserTool());
        },
      );
    });

    group('when painting rooms of one definition', () {
      const bottomRight = CellPosition(column: 3, row: 3);
      const nextToBottomRight = CellPosition(column: 2, row: 3);

      List<int?> roomIdsAt(List<CellPosition> positions) => [
        for (final position in positions)
          controller.puzzle.cellAt(position).roomId,
      ];

      setUp(() {
        controller.createRoomDefinition(
          name: 'Küche',
          texture: RoomTexture('wasser'),
        );
        controller.applySelectedToolAt(bottomRight);
      });

      test('given a disconnected cell, then it gets a fresh room id', () {
        controller.applySelectedToolAt(topLeft);

        expect(roomIdsAt([topLeft, bottomRight]), [2, 1]);
      });

      test('given an adjacent cell, then it inherits the room id', () {
        controller.applySelectedToolAt(nextToBottomRight);

        expect(roomIdsAt([nextToBottomRight, bottomRight]), [1, 1]);
      });

      test('given a bridging cell, then the rooms merge into one id', () {
        const leftOfBridge = CellPosition(column: 1, row: 3);
        controller.applySelectedToolAt(leftOfBridge);

        controller.applySelectedToolAt(nextToBottomRight);

        expect(roomIdsAt([leftOfBridge, bottomRight]), [1, 1]);
      });

      test('given an erased bridge, then the split-off part is renumbered', () {
        controller.applySelectedToolAt(nextToBottomRight);
        controller.applySelectedToolAt(const CellPosition(column: 1, row: 3));
        controller.selectTool(const EraserTool());

        controller.applySelectedToolAt(nextToBottomRight);

        expect(
          roomIdsAt([const CellPosition(column: 1, row: 3), bottomRight]),
          [1, 2],
        );
      });
    });

    group('given a room named in a clue', () {
      const bottomRight = CellPosition(column: 3, row: 3);
      late RoomDefinition kitchen;

      InRoomCondition clueCondition() =>
          controller.puzzle.characters.first.clue.conditions.single
              as InRoomCondition;

      setUp(() {
        controller.createRoomDefinition(
          name: 'Küche',
          texture: RoomTexture('wasser'),
          gender: GrammaticalGender.feminine,
        );
        kitchen = controller.puzzle.roomDefinitions.last;
        controller.applySelectedToolAt(bottomRight);
        controller.changeClue(
          0,
          Clue([
            InRoomCondition(
              rooms: {
                RoomReference.of(
                  computeRooms(controller.puzzle)
                      .firstWhere((room) => room.definition == kitchen),
                ),
              },
              isUnique: false,
              isNegated: false,
            ),
          ]),
        );
      });

      test('when its definition is renamed, then the clue names it anew', () {
        controller.updateRoomDefinition(
          kitchen.id,
          name: 'Keller',
          texture: kitchen.texture,
          gender: GrammaticalGender.masculine,
        );

        expect(clueCondition().rooms.single.name, 'Keller');
        expect(
          clueCondition().rooms.single.gender,
          GrammaticalGender.masculine,
        );
      });

      test(
        'when a sibling room is painted above it, then the clue is renumbered',
        () {
          final roomId = clueCondition().rooms.single.id;

          controller.applySelectedToolAt(topLeft);

          expect(clueCondition().rooms.single.id, roomId);
          expect(clueCondition().rooms.single.name, 'Küche 2');
        },
      );

      test('when the room grows, then the clue still points to it', () {
        final roomId = clueCondition().rooms.single.id;

        controller.applySelectedToolAt(const CellPosition(column: 3, row: 2));

        expect(clueCondition().rooms.single.id, roomId);
        expect(clueCondition().rooms.single.name, 'Küche');
      });

      group('when an edit would split it', () {
        const middle = CellPosition(column: 2, row: 3);

        setUp(() {
          controller.applySelectedToolAt(middle);
          controller.applySelectedToolAt(const CellPosition(column: 1, row: 3));
          controller.selectTool(const EraserTool());
        });

        test('then the cursor preview is empty', () {
          expect(controller.cursorPreviewAt(middle), CursorPreview.none);
        });

        test('then applying it changes nothing', () {
          final before = controller.puzzle;

          controller.applySelectedToolAt(middle);

          expect(controller.puzzle, before);
        });

        test('given a different room definition, then it is blocked', () {
          controller.selectTool(
            RoomTool(controller.puzzle.roomDefinitions.first.id),
          );

          expect(controller.cursorPreviewAt(middle), CursorPreview.none);
        });
      });

      group('when an edit would merge it with another room', () {
        const bridge = CellPosition(column: 3, row: 2);

        setUp(() {
          controller.applySelectedToolAt(const CellPosition(column: 3, row: 1));
        });

        test('then the cursor preview is empty', () {
          expect(controller.cursorPreviewAt(bridge), CursorPreview.none);
        });

        test('given the clue names the room with the higher id, then it is '
            'blocked', () {
          final otherRoom = computeRooms(controller.puzzle).firstWhere(
            (room) =>
                room.cells.contains(const CellPosition(column: 3, row: 1)),
          );
          controller.changeClue(
            0,
            Clue([
              InRoomCondition(
                rooms: {RoomReference.of(otherRoom)},
                isUnique: false,
                isNegated: false,
              ),
            ]),
          );

          expect(controller.cursorPreviewAt(bridge), CursorPreview.none);
        });
      });

      test('when its last cell would be erased, then the edit is blocked', () {
        controller.selectTool(const EraserTool());

        expect(controller.cursorPreviewAt(bottomRight), CursorPreview.none);
      });

      test('when it shrinks but stays connected, then its id is kept', () {
        final roomId = clueCondition().rooms.single.id;
        controller.applySelectedToolAt(const CellPosition(column: 2, row: 3));
        controller.selectTool(const EraserTool());

        controller.applySelectedToolAt(const CellPosition(column: 2, row: 3));

        expect(clueCondition().rooms.single.id, roomId);
        expect(controller.puzzle.cellAt(bottomRight).roomId, roomId);
        expect(
          controller.puzzle
              .cellAt(const CellPosition(column: 2, row: 3))
              .isEmpty,
          isTrue,
        );
      });

      test('when a sibling room is split, then it is renumbered', () {
        controller.applySelectedToolAt(const CellPosition(column: 0, row: 0));
        controller.applySelectedToolAt(const CellPosition(column: 1, row: 0));
        controller.applySelectedToolAt(const CellPosition(column: 2, row: 0));
        controller.selectTool(const EraserTool());

        controller.applySelectedToolAt(const CellPosition(column: 1, row: 0));

        expect(computeRooms(controller.puzzle).map((room) => room.label), [
          'Küche 1',
          'Küche 2',
          'Wald',
          'Küche 3',
        ]);
        expect(clueCondition().rooms.single.name, 'Küche 3');
      });
    });

    group('given a room definition in use', () {
      test('then it cannot be deleted', () {
        final roomId = controller.puzzle.roomDefinitions.single.id;

        expect(controller.isRoomDefinitionDeletable(roomId), isFalse);
      });

      test('when it is deleted, then the deletion is refused', () {
        final room = controller.puzzle.roomDefinitions.single;

        controller.deleteRoomDefinition(room.id);

        expect(controller.puzzle.roomDefinitions, [room]);
      });
    });

    group('given a valid puzzle', () {
      setUp(() {
        controller = PuzzleEditorController(
          repository: repository,
          solver: solver.solve,
          nameGenerator: controller.nameGenerator,
          skinPicker: controller.skinPicker,
          puzzle: controller.puzzle.copyWith(
            status: PuzzleStatus.valid,
            solution: () => const Solution({}),
            difficulty: () => difficulty,
          ),
        );
      });

      test('when a cell is painted, then the status is unchecked', () {
        controller
          ..selectTool(const EraserTool())
          ..applySelectedToolAt(topLeft);

        expect(controller.puzzle.status, PuzzleStatus.unchecked);
        expect(controller.puzzle.solution, isNull);
        expect(controller.puzzle.difficulty, isNull);
      });

      test('when its settings change, then the status remains valid', () {
        controller.changeSettings(
          PuzzleSettings(
            name: 'Schloss',
            description: 'Ein Krimi',
            colorScheme: AppColorScheme.sageOat,
          ),
        );

        expect(controller.puzzle.name, 'Schloss');
        expect(controller.puzzle.description, 'Ein Krimi');
        expect(controller.puzzle.colorScheme, AppColorScheme.sageOat);
        expect(controller.puzzle.status, PuzzleStatus.valid);
      });

      test(
        'when a room definition is created, then the status is unchecked',
        () {
          controller.createRoomDefinition(
            name: 'Bad',
            texture: RoomTexture('sand'),
          );

          expect(controller.puzzle.status, PuzzleStatus.unchecked);
        },
      );

      test(
        'when a person without a name pool is re-rolled, then it is kept',
        () {
          final first = controller.puzzle.characters.first.copyWith(
            name: 'Zacharias',
          );

          final rerolled = controller.rerolledCharacter(first);

          expect(rerolled.name, 'Zacharias');
          expect(rerolled.gender, first.gender);
        },
      );

      test('when a cell is repainted unchanged, then the status is kept', () {
        controller.applySelectedToolAt(topLeft);

        expect(controller.puzzle.status, PuzzleStatus.valid);
      });
    });

    group('when a person is re-rolled', () {
      test('then its gender flips, its name fits the new gender and its '
          'initial stays', () {
        final first = controller.puzzle.characters.first;

        final rerolled = controller.rerolledCharacter(first);

        expect(rerolled.id, first.id);
        expect(rerolled.gender, first.gender.flipped);
        expect(rerolled.initial, first.initial);
        expect(
          const NameSourceFake().namesFor(rerolled.initial, rerolled.gender),
          contains(rerolled.name),
        );
      });

      test('then its skin is one no other person wears', () {
        final [first, ...others] = controller.puzzle.characters;

        final rerolled = controller.rerolledCharacter(first);

        expect(
          others.map((other) => other.skin),
          isNot(contains(rerolled.skin)),
        );
      });

      test('then the puzzle is unchanged until the result is saved', () {
        final before = controller.puzzle;

        controller.rerolledCharacter(before.characters.first);

        expect(controller.puzzle, before);
      });
    });

    group('when a person is changed', () {
      test('then only that person is replaced', () {
        final [first, ...others] = controller.puzzle.characters;
        final edited = Character(
          id: first.id,
          name: 'Zacharias',
          gender: first.gender.flipped,
          skin: const Skin('alex'),
          isVictim: first.isVictim,
          clue: first.clue,
        );

        controller.changeCharacter(edited);

        final [changed, ...unchanged] = controller.puzzle.characters;
        expect(changed, edited);
        expect(unchanged, others);
        expect(controller.puzzle.status, PuzzleStatus.unchecked);
      });

      test('given nothing differs, then the puzzle is kept', () {
        final before = controller.puzzle;

        controller.changeCharacter(before.characters.first);

        expect(controller.puzzle, before);
      });
    });

    group('when a suspect\'s clue is changed', () {
      const clue = Clue([
        AloneWithCondition(persons: [NamedPerson(1)], isNegated: false),
      ]);

      setUp(() => controller.changeClue(0, clue));

      test('then only that suspect has the clue', () {
        final [first, ...others] = controller.puzzle.characters;
        expect(first.clue, clue);
        expect(
          others
              .where((character) => !character.isVictim)
              .map((character) => character.clue),
          everyElement(Clue.none),
        );
      });

      test('when cleared, then the suspect has no clue', () {
        controller.changeClue(0, Clue.none);

        expect(controller.puzzle.characters.first.clue, Clue.none);
      });
    });

    for (final (description, clue) in [
      (
        'a direction',
        const Clue([
          DirectionCondition(
            directions: {CardinalDirection.north},
            person: NamedPerson(0),
            isUnique: false,
          ),
        ]),
      ),
      (
        'an alone-with',
        const Clue([
          AloneWithCondition(persons: [NamedPerson(0)], isNegated: false),
        ]),
      ),
    ]) {
      test('when a suspect is given $description clue about itself, then it '
          'is refused', () {
        controller.changeClue(0, clue);

        expect(controller.puzzle.characters.first.clue, Clue.none);
      });
    }

    test('when an on clue names a non-occupiable object, then it is '
        'impossible', () {
      expect(
        () => controller.changeClue(
          0,
          Clue([
            OnCondition(
              objectTypes: {ObjectType.cactus},
              isUnique: false,
              isNegated: false,
            ),
          ]),
        ),
        throwsArgumentError,
      );
    });

    group('when persons are added and removed', () {
      List<int> ids() => controller.puzzle.characters
          .map((character) => character.id)
          .toList();

      test('given the full cast, then no person can be added', () {
        expect(controller.canAddCharacter, isFalse);

        controller.addCharacter();

        expect(controller.puzzle.characters, hasLength(4));
      });

      group('given the last suspect was removed', () {
        setUp(() {
          controller.removeLastSuspect();
        });

        test('then the victim stays last', () {
          expect(ids(), [0, 1, 3]);
          expect(controller.puzzle.characters.last.isVictim, isTrue);
        });

        test('then the puzzle is unverified', () {
          expect(controller.puzzle.status, PuzzleStatus.unchecked);
        });

        test('then a person can be added before the victim', () {
          controller.addCharacter();

          expect(ids(), [0, 1, 4, 3]);
          final added = controller.puzzle.characters[2];
          expect(added.clue, Clue.none);
          expect(added.isVictim, isFalse);
          expect(added.skin, const Skin('alex'));
          expect(
            const NameSourceFake().namesFor(added.initial, added.gender),
            contains(added.name),
          );
          expect(controller.canAddCharacter, isFalse);
        });
      });

      test('when a person is added, then the puzzle is unverified', () async {
        controller.removeLastSuspect();
        await controller.verifyPuzzle();
        expect(controller.puzzle.status, isNot(PuzzleStatus.unchecked));

        controller.addCharacter();

        expect(controller.puzzle.status, PuzzleStatus.unchecked);
      });

      test('given another clue names the last suspect, then it stays', () {
        controller.changeClue(
          0,
          const Clue([
            AloneWithCondition(persons: [NamedPerson(2)], isNegated: false),
          ]),
        );
        final namingName = controller.puzzle.characters.first.name;

        expect(
          controller.lastSuspectRemovalBlockReason,
          'Wird im Hinweis von $namingName erwähnt',
        );
        controller.removeLastSuspect();
        expect(ids(), [0, 1, 2, 3]);
      });

      test('given only one suspect, then it stays', () {
        controller
          ..removeLastSuspect()
          ..removeLastSuspect();

        expect(ids(), [0, 3]);
        expect(
          controller.lastSuspectRemovalBlockReason,
          'Mindestens ein Verdächtiger ist nötig',
        );
        controller.removeLastSuspect();
        expect(ids(), [0, 3]);
      });
    });

    test('when the victim\'s clue is changed, then it stays implicit', () {
      final victim = controller.puzzle.characters.last;

      controller.changeClue(
        victim.id,
        const Clue([InRowCondition(row: 0, isNegated: false)]),
      );

      expect(controller.puzzle.characters.last, victim);
    });

    group('when a large chest is selected', () {
      const rightOfTopLeft = CellPosition(column: 1, row: 0);
      final largeChest = multiCellVariantOf(ObjectType.chest);

      Cell part(int partIndex) => Cell(
        roomDefinitionId: 0,
        roomId: 0,
        objectType: ObjectType.chest,
        objectVariant: largeChest,
        objectOrientation: ObjectType.defaultOrientation,
        objectPartIndex: partIndex,
      );

      setUp(
        () => controller.selectTool(
          ObjectTool(ObjectType.chest, variant: largeChest),
        ),
      );

      test('when applied on valid cells, then both parts are placed with the '
          'variant', () {
        controller.applySelectedToolAt(topLeft);

        expect(controller.puzzle.cellAt(topLeft), part(0));
        expect(controller.puzzle.cellAt(rightOfTopLeft), part(1));
      });

      test('when hovering valid cells, then both parts are previewed', () {
        expect(
          controller.cursorPreviewAt(topLeft),
          CursorPreview({
            topLeft: CellCursorPreview(
              placed: {
                ObjectPictureVisual(
                  ObjectType.chest,
                  variant: largeChest,
                  orientation: ObjectType.defaultOrientation,
                  partIndex: 0,
                ),
              },
            ),
            rightOfTopLeft: CellCursorPreview(
              placed: {
                ObjectPictureVisual(
                  ObjectType.chest,
                  variant: largeChest,
                  orientation: ObjectType.defaultOrientation,
                  partIndex: 1,
                ),
              },
            ),
          }),
        );
      });

      test('when the second part would fall off the grid, then placement is '
          'refused', () {
        const lastColumn = CellPosition(column: 3, row: 0);
        final before = controller.puzzle;

        expect(controller.cursorPreviewAt(lastColumn), CursorPreview.none);
        controller.applySelectedToolAt(lastColumn);
        expect(controller.puzzle, before);
      });

      test('when the second part is in a different room, then placement is '
          'refused', () {
        controller
          ..createRoomDefinition(name: 'Flur', texture: RoomTexture('sand'))
          ..applySelectedToolAt(rightOfTopLeft)
          ..selectTool(ObjectTool(ObjectType.chest, variant: largeChest));
        final before = controller.puzzle;

        expect(controller.cursorPreviewAt(topLeft), CursorPreview.none);
        controller.applySelectedToolAt(topLeft);
        expect(controller.puzzle, before);
      });

      test('when erasing either part, then both parts are erased', () {
        controller
          ..applySelectedToolAt(topLeft)
          ..selectTool(const EraserTool())
          ..applySelectedToolAt(rightOfTopLeft);

        expect(
          controller.puzzle.cellAt(topLeft),
          const Cell(roomDefinitionId: 0, roomId: 0),
        );
        expect(
          controller.puzzle.cellAt(rightOfTopLeft),
          const Cell(roomDefinitionId: 0, roomId: 0),
        );
      });

      test('when a single chest replaces one part, then the other part is '
          'cleared', () {
        controller
          ..applySelectedToolAt(topLeft)
          ..selectTool(ObjectTool(ObjectType.chest))
          ..applySelectedToolAt(rightOfTopLeft);

        expect(
          controller.puzzle.cellAt(topLeft),
          const Cell(roomDefinitionId: 0, roomId: 0),
        );
        expect(
          controller.puzzle.cellAt(rightOfTopLeft),
          const Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.chest,
          ),
        );
      });

      test('when it replaces a single chest next to it, then that chest is '
          'overwritten by the second part', () {
        controller
          ..selectTool(ObjectTool(ObjectType.chest))
          ..applySelectedToolAt(rightOfTopLeft)
          ..selectTool(ObjectTool(ObjectType.chest, variant: largeChest))
          ..applySelectedToolAt(topLeft);

        expect(controller.puzzle.cellAt(topLeft), part(0));
        expect(controller.puzzle.cellAt(rightOfTopLeft), part(1));
      });

      for (final (label, clickedCell) in [
        ('left part', topLeft),
        ('right part', rightOfTopLeft),
      ]) {
        test('when hovering the $label of the same large chest, then both '
            'parts are previewed for removal', () {
          controller.applySelectedToolAt(topLeft);

          expect(
            controller.cursorPreviewAt(clickedCell),
            CursorPreview({
              topLeft: CellCursorPreview(
                erased: {
                  ObjectPictureVisual(
                    ObjectType.chest,
                    variant: largeChest,
                    orientation: ObjectType.defaultOrientation,
                    partIndex: 0,
                  ),
                },
              ),
              rightOfTopLeft: CellCursorPreview(
                erased: {
                  ObjectPictureVisual(
                    ObjectType.chest,
                    variant: largeChest,
                    orientation: ObjectType.defaultOrientation,
                    partIndex: 1,
                  ),
                },
              ),
            }),
          );
        });

        test('when clicking the $label of the same large chest, then both '
            'parts are erased', () {
          controller
            ..applySelectedToolAt(topLeft)
            ..applySelectedToolAt(clickedCell);

          expect(
            controller.puzzle.cellAt(topLeft),
            const Cell(roomDefinitionId: 0, roomId: 0),
          );
          expect(
            controller.puzzle.cellAt(rightOfTopLeft),
            const Cell(roomDefinitionId: 0, roomId: 0),
          );
        });
      }

      test('when placed over half of another large chest, then the other '
          'chest is removed entirely', () {
        controller
          ..applySelectedToolAt(rightOfTopLeft)
          ..applySelectedToolAt(topLeft);

        expect(controller.puzzle.cellAt(topLeft), part(0));
        expect(controller.puzzle.cellAt(rightOfTopLeft), part(1));
        expect(
          controller.puzzle.cellAt(const CellPosition(column: 2, row: 0)),
          const Cell(roomDefinitionId: 0, roomId: 0),
        );
      });
    });

    group('when a bed is selected', () {
      const belowTopLeft = CellPosition(column: 0, row: 1);
      const bottomLeft = CellPosition(column: 0, row: 3);

      setUp(() => controller.selectTool(ObjectTool(ObjectType.bed)));

      test(
        'when a valid cell is hovered, then both bed halves are previewed',
        () {
          expect(
            controller.cursorPreviewAt(topLeft),
            CursorPreview({
              topLeft: CellCursorPreview(
                placed: {
                  const ObjectPictureVisual(
                    ObjectType.bed,
                    orientation: CardinalDirection.south,
                    partIndex: 0,
                  ),
                },
              ),
              belowTopLeft: CellCursorPreview(
                placed: {
                  const ObjectPictureVisual(
                    ObjectType.bed,
                    orientation: CardinalDirection.south,
                    partIndex: 1,
                  ),
                },
              ),
            }),
          );
        },
      );

      test('when applied on valid cells, then both halves are placed anchored '
          'at the head cell', () {
        controller.applySelectedToolAt(topLeft);

        expect(
          controller.puzzle.cellAt(topLeft),
          const Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.south,
            objectPartIndex: 0,
          ),
        );
        expect(
          controller.puzzle.cellAt(belowTopLeft),
          const Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.south,
            objectPartIndex: 1,
          ),
        );
      });

      for (final (label, clickedCell) in [
        ('head', topLeft),
        ('foot', belowTopLeft),
      ]) {
        test('when the exact same bed is already placed and the $label is '
            'hovered, then both halves are previewed for removal', () {
          controller.applySelectedToolAt(topLeft);

          expect(
            controller.cursorPreviewAt(clickedCell),
            CursorPreview({
              topLeft: CellCursorPreview(
                erased: {
                  const ObjectPictureVisual(
                    ObjectType.bed,
                    orientation: CardinalDirection.south,
                    partIndex: 0,
                  ),
                },
              ),
              belowTopLeft: CellCursorPreview(
                erased: {
                  const ObjectPictureVisual(
                    ObjectType.bed,
                    orientation: CardinalDirection.south,
                    partIndex: 1,
                  ),
                },
              ),
            }),
          );
        });

        test('when the exact same bed is already placed and the $label is '
            'clicked, then both halves are erased', () {
          controller
            ..applySelectedToolAt(topLeft)
            ..applySelectedToolAt(clickedCell);

          expect(
            controller.puzzle.cellAt(topLeft),
            const Cell(roomDefinitionId: 0, roomId: 0),
          );
          expect(
            controller.puzzle.cellAt(belowTopLeft),
            const Cell(roomDefinitionId: 0, roomId: 0),
          );
        });
      }

      test('when the foot of a bed at the bottom edge is clicked with the '
          'same bed tool, then both halves are erased', () {
        const row2 = CellPosition(column: 0, row: 2);
        controller
          ..applySelectedToolAt(row2)
          ..applySelectedToolAt(bottomLeft);

        expect(
          controller.puzzle.cellAt(row2),
          const Cell(roomDefinitionId: 0, roomId: 0),
        );
        expect(
          controller.puzzle.cellAt(bottomLeft),
          const Cell(roomDefinitionId: 0, roomId: 0),
        );
      });

      test('when a bed with a different orientation hovers and clicks an '
          'existing bed, then it overrides the existing bed', () {
        const rightOfTopLeft = CellPosition(column: 1, row: 0);
        controller
          ..applySelectedToolAt(topLeft)
          ..selectTool(
            ObjectTool(ObjectType.bed, orientation: CardinalDirection.east),
          );

        expect(
          controller.cursorPreviewAt(topLeft),
          CursorPreview({
            topLeft: CellCursorPreview(
              placed: {
                const ObjectPictureVisual(
                  ObjectType.bed,
                  orientation: CardinalDirection.east,
                  partIndex: 0,
                ),
              },
              erased: {
                const ObjectPictureVisual(
                  ObjectType.bed,
                  orientation: CardinalDirection.south,
                  partIndex: 0,
                ),
              },
            ),
            belowTopLeft: CellCursorPreview(
              erased: {
                const ObjectPictureVisual(
                  ObjectType.bed,
                  orientation: CardinalDirection.south,
                  partIndex: 1,
                ),
              },
            ),
            rightOfTopLeft: CellCursorPreview(
              placed: {
                const ObjectPictureVisual(
                  ObjectType.bed,
                  orientation: CardinalDirection.east,
                  partIndex: 1,
                ),
              },
            ),
          }),
        );

        controller.applySelectedToolAt(topLeft);

        expect(
          controller.puzzle.cellAt(topLeft),
          const Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.east,
            objectPartIndex: 0,
          ),
        );
        expect(
          controller.puzzle.cellAt(rightOfTopLeft),
          const Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.east,
            objectPartIndex: 1,
          ),
        );
        expect(
          controller.puzzle.cellAt(belowTopLeft),
          const Cell(roomDefinitionId: 0, roomId: 0),
        );
      });

      test(
        'when the foot would fall off the grid, then placement is refused',
        () {
          final before = controller.puzzle;

          expect(controller.cursorPreviewAt(bottomLeft), CursorPreview.none);
          controller.applySelectedToolAt(bottomLeft);
          expect(controller.puzzle, before);
        },
      );

      test('when the foot cell is empty, then placement is refused', () {
        controller
          ..selectTool(const EraserTool())
          ..applySelectedToolAt(belowTopLeft)
          ..selectTool(ObjectTool(ObjectType.bed));
        final before = controller.puzzle;

        expect(controller.cursorPreviewAt(topLeft), CursorPreview.none);
        controller.applySelectedToolAt(topLeft);
        expect(controller.puzzle, before);
      });

      test('when the foot cell is in a different room, then placement is '
          'refused', () {
        controller
          ..createRoomDefinition(name: 'Flur', texture: RoomTexture('sand'))
          ..applySelectedToolAt(belowTopLeft)
          ..selectTool(ObjectTool(ObjectType.bed));
        final before = controller.puzzle;

        expect(controller.cursorPreviewAt(topLeft), CursorPreview.none);
        controller.applySelectedToolAt(topLeft);
        expect(controller.puzzle, before);
      });

      for (final (orientation, expectedFoot) in [
        (CardinalDirection.north, const CellPosition(column: 1, row: 0)),
        (CardinalDirection.east, const CellPosition(column: 2, row: 1)),
        (CardinalDirection.south, const CellPosition(column: 1, row: 2)),
        (CardinalDirection.west, const CellPosition(column: 0, row: 1)),
      ]) {
        test('when facing ${orientation.name}, then preview and placement use '
            'its rotated footprint', () {
          const secondRowSecondColumn = CellPosition(column: 1, row: 1);
          controller.selectTool(
            ObjectTool(ObjectType.bed, orientation: orientation),
          );

          expect(
            controller.cursorPreviewAt(secondRowSecondColumn),
            CursorPreview({
              secondRowSecondColumn: CellCursorPreview(
                placed: {
                  ObjectPictureVisual(
                    ObjectType.bed,
                    orientation: orientation,
                    partIndex: 0,
                  ),
                },
              ),
              expectedFoot: CellCursorPreview(
                placed: {
                  ObjectPictureVisual(
                    ObjectType.bed,
                    orientation: orientation,
                    partIndex: 1,
                  ),
                },
              ),
            }),
          );

          controller.applySelectedToolAt(secondRowSecondColumn);

          expect(
            controller.puzzle.cellAt(secondRowSecondColumn),
            Cell(
              roomDefinitionId: 0,
              roomId: 0,
              objectType: ObjectType.bed,
              objectOrientation: orientation,
              objectPartIndex: 0,
            ),
          );
          expect(
            controller.puzzle.cellAt(expectedFoot),
            Cell(
              roomDefinitionId: 0,
              roomId: 0,
              objectType: ObjectType.bed,
              objectOrientation: orientation,
              objectPartIndex: 1,
            ),
          );
        });
      }

      test('when facing west at the left edge, then placement is refused', () {
        controller.selectTool(
          ObjectTool(ObjectType.bed, orientation: CardinalDirection.west),
        );
        final before = controller.puzzle;

        expect(controller.cursorPreviewAt(topLeft), CursorPreview.none);
        controller.applySelectedToolAt(topLeft);
        expect(controller.puzzle, before);
      });
    });

    group('given a placed bed', () {
      const belowTopLeft = CellPosition(column: 0, row: 1);

      setUp(() {
        controller
          ..selectTool(ObjectTool(ObjectType.bed))
          ..applySelectedToolAt(topLeft);
      });

      for (final (label, clickedCell) in [
        ('head', topLeft),
        ('foot', belowTopLeft),
      ]) {
        test(
          'when the eraser hovers the $label, then both halves are previewed '
          'for removal',
          () {
            controller.selectTool(const EraserTool());

            expect(
              controller.cursorPreviewAt(clickedCell),
              CursorPreview({
                topLeft: CellCursorPreview(
                  erased: {
                    const ObjectPictureVisual(
                      ObjectType.bed,
                      orientation: CardinalDirection.south,
                      partIndex: 0,
                    ),
                  },
                ),
                belowTopLeft: CellCursorPreview(
                  erased: {
                    const ObjectPictureVisual(
                      ObjectType.bed,
                      orientation: CardinalDirection.south,
                      partIndex: 1,
                    ),
                  },
                ),
              }),
            );
          },
        );

        test(
          'when the eraser clicks the $label, then both halves are removed',
          () {
            controller
              ..selectTool(const EraserTool())
              ..applySelectedToolAt(clickedCell);

            expect(
              controller.puzzle.cellAt(topLeft),
              const Cell(roomDefinitionId: 0, roomId: 0),
            );
            expect(
              controller.puzzle.cellAt(belowTopLeft),
              const Cell(roomDefinitionId: 0, roomId: 0),
            );
          },
        );
      }

      test('when a single-cell object hovers a bed cell, then the new object '
          'and removal of both bed halves are previewed', () {
        controller.selectTool(ObjectTool(ObjectType.craftingTable));

        expect(
          controller.cursorPreviewAt(topLeft),
          CursorPreview({
            topLeft: CellCursorPreview(
              placed: {const ObjectPictureVisual(ObjectType.craftingTable)},
              erased: {
                const ObjectPictureVisual(
                  ObjectType.bed,
                  orientation: CardinalDirection.south,
                  partIndex: 0,
                ),
              },
            ),
            belowTopLeft: CellCursorPreview(
              erased: {
                const ObjectPictureVisual(
                  ObjectType.bed,
                  orientation: CardinalDirection.south,
                  partIndex: 1,
                ),
              },
            ),
          }),
        );
      });

      test('when a single-cell object is placed on a bed cell, then the whole '
          'bed is removed before placing the object', () {
        controller
          ..selectTool(ObjectTool(ObjectType.craftingTable))
          ..applySelectedToolAt(topLeft);

        expect(
          controller.puzzle.cellAt(topLeft),
          const Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.craftingTable,
          ),
        );
        expect(
          controller.puzzle.cellAt(belowTopLeft),
          const Cell(roomDefinitionId: 0, roomId: 0),
        );
      });

      test(
        'when a bed hovers across two existing beds, then removal of every '
        'overlapping bed part and placement of the new bed are previewed',
        () {
          const rightOfTopLeft = CellPosition(column: 1, row: 0);
          const rightOfBelowTopLeft = CellPosition(column: 1, row: 1);
          controller
            ..selectTool(const EraserTool())
            ..applySelectedToolAt(topLeft)
            ..selectTool(
              ObjectTool(ObjectType.bed, orientation: CardinalDirection.east),
            )
            ..applySelectedToolAt(topLeft)
            ..applySelectedToolAt(belowTopLeft)
            ..selectTool(ObjectTool(ObjectType.bed));

          expect(
            controller.cursorPreviewAt(topLeft),
            CursorPreview({
              topLeft: CellCursorPreview(
                placed: {
                  const ObjectPictureVisual(
                    ObjectType.bed,
                    orientation: CardinalDirection.south,
                    partIndex: 0,
                  ),
                },
                erased: {
                  const ObjectPictureVisual(
                    ObjectType.bed,
                    orientation: CardinalDirection.east,
                    partIndex: 0,
                  ),
                },
              ),
              rightOfTopLeft: CellCursorPreview(
                erased: {
                  const ObjectPictureVisual(
                    ObjectType.bed,
                    orientation: CardinalDirection.east,
                    partIndex: 1,
                  ),
                },
              ),
              belowTopLeft: CellCursorPreview(
                placed: {
                  const ObjectPictureVisual(
                    ObjectType.bed,
                    orientation: CardinalDirection.south,
                    partIndex: 1,
                  ),
                },
                erased: {
                  const ObjectPictureVisual(
                    ObjectType.bed,
                    orientation: CardinalDirection.east,
                    partIndex: 0,
                  ),
                },
              ),
              rightOfBelowTopLeft: CellCursorPreview(
                erased: {
                  const ObjectPictureVisual(
                    ObjectType.bed,
                    orientation: CardinalDirection.east,
                    partIndex: 1,
                  ),
                },
              ),
            }),
          );
        },
      );

      test('when a bed is placed across two existing beds, then both existing '
          'beds are removed completely before placing the new bed', () {
        const rightOfTopLeft = CellPosition(column: 1, row: 0);
        const rightOfBelowTopLeft = CellPosition(column: 1, row: 1);
        controller
          ..selectTool(const EraserTool())
          ..applySelectedToolAt(topLeft)
          ..selectTool(
            ObjectTool(ObjectType.bed, orientation: CardinalDirection.east),
          )
          ..applySelectedToolAt(topLeft)
          ..applySelectedToolAt(belowTopLeft)
          ..selectTool(ObjectTool(ObjectType.bed))
          ..applySelectedToolAt(topLeft);

        expect(
          controller.puzzle.cellAt(topLeft),
          const Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.south,
            objectPartIndex: 0,
          ),
        );
        expect(
          controller.puzzle.cellAt(belowTopLeft),
          const Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.south,
            objectPartIndex: 1,
          ),
        );
        expect(
          controller.puzzle.cellAt(rightOfTopLeft),
          const Cell(roomDefinitionId: 0, roomId: 0),
        );
        expect(
          controller.puzzle.cellAt(rightOfBelowTopLeft),
          const Cell(roomDefinitionId: 0, roomId: 0),
        );
      });

      for (final (label, cellPosition) in [
        ('head', topLeft),
        ('foot', belowTopLeft),
      ]) {
        test('when a different room is painted onto the $label, then it is '
            'refused and the bed stays intact', () {
          controller.createRoomDefinition(
            name: 'Flur',
            texture: RoomTexture('sand'),
          );
          final before = controller.puzzle;

          expect(controller.cursorPreviewAt(cellPosition), CursorPreview.none);
          controller.applySelectedToolAt(cellPosition);
          expect(controller.puzzle, before);
        });
      }

      test('when the same room is painted onto a bed cell, then hovering '
          'previews nothing and the bed stays intact', () {
        controller.selectTool(const RoomTool(0));
        final before = controller.puzzle;

        expect(controller.cursorPreviewAt(topLeft), CursorPreview.none);
        controller.applySelectedToolAt(topLeft);
        expect(controller.puzzle, before);
      });
    });

    group('given a broken single-cell bed next to an intact bed', () {
      const belowTopLeft = CellPosition(column: 0, row: 1);
      const row2 = CellPosition(column: 0, row: 2);

      setUp(() {
        final cells = [...controller.puzzle.cells];
        int indexOf(CellPosition position) =>
            position.row * controller.puzzle.columnCount + position.column;
        cells[indexOf(topLeft)] = const Cell(
          roomDefinitionId: 0,
          roomId: 0,
          objectType: ObjectType.bed,
          objectOrientation: CardinalDirection.south,
          objectPartIndex: 0,
        );
        cells[indexOf(belowTopLeft)] = const Cell(
          roomDefinitionId: 0,
          roomId: 0,
          objectType: ObjectType.bed,
          objectOrientation: CardinalDirection.south,
          objectPartIndex: 0,
        );
        cells[indexOf(row2)] = const Cell(
          roomDefinitionId: 0,
          roomId: 0,
          objectType: ObjectType.bed,
          objectOrientation: CardinalDirection.south,
          objectPartIndex: 1,
        );
        controller = PuzzleEditorController(
          repository: repository,
          solver: solver.solve,
          nameGenerator: controller.nameGenerator,
          skinPicker: controller.skinPicker,
          puzzle: controller.puzzle.copyWith(cells: cells),
        );
      });

      test('when the broken bed is erased, then only it is removed and the '
          'neighboring bed stays intact', () {
        controller.selectTool(const EraserTool());

        expect(
          controller.cursorPreviewAt(topLeft),
          CursorPreview({
            topLeft: CellCursorPreview(
              erased: {
                const ObjectPictureVisual(
                  ObjectType.bed,
                  orientation: CardinalDirection.south,
                  partIndex: 0,
                ),
              },
            ),
          }),
        );

        controller.applySelectedToolAt(topLeft);

        expect(
          controller.puzzle.cellAt(topLeft),
          const Cell(roomDefinitionId: 0, roomId: 0),
        );
        expect(
          controller.puzzle.cellAt(belowTopLeft),
          const Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.south,
            objectPartIndex: 0,
          ),
        );
        expect(
          controller.puzzle.cellAt(row2),
          const Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.south,
            objectPartIndex: 1,
          ),
        );
      });

      test('when the broken bed is overwritten with a plant, then only it is '
          'replaced and the neighboring bed stays intact', () {
        controller.selectTool(ObjectTool(ObjectType.craftingTable));

        expect(
          controller.cursorPreviewAt(topLeft),
          CursorPreview({
            topLeft: CellCursorPreview(
              placed: {const ObjectPictureVisual(ObjectType.craftingTable)},
              erased: {
                const ObjectPictureVisual(
                  ObjectType.bed,
                  orientation: CardinalDirection.south,
                  partIndex: 0,
                ),
              },
            ),
          }),
        );

        controller.applySelectedToolAt(topLeft);

        expect(
          controller.puzzle.cellAt(topLeft),
          const Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.craftingTable,
          ),
        );
        expect(
          controller.puzzle.cellAt(belowTopLeft),
          const Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.south,
            objectPartIndex: 0,
          ),
        );
        expect(
          controller.puzzle.cellAt(row2),
          const Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.south,
            objectPartIndex: 1,
          ),
        );
      });

      test('when a different room is painted onto the broken bed, then the '
          'room changes without removing the broken bed', () {
        controller.createRoomDefinition(
          name: 'Flur',
          texture: RoomTexture('sand'),
        );
        final hallId = controller.puzzle.roomDefinitions.last.id;

        expect(
          controller.cursorPreviewAt(topLeft),
          CursorPreview({
            topLeft: CellCursorPreview(placed: {RoomTextureVisual(hallId)}),
          }),
        );

        controller.applySelectedToolAt(topLeft);

        expect(
          controller.puzzle.cellAt(topLeft),
          Cell(
            roomDefinitionId: hallId,
            roomId: hallId,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.south,
            objectPartIndex: 0,
          ),
        );
        expect(
          controller.puzzle.cellAt(belowTopLeft),
          const Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.south,
            objectPartIndex: 0,
          ),
        );
      });
    });

    group('when an edge object is selected', () {
      const outerAreaEdge = CellEdge.horizontal(
        columnIndex: 0,
        nextRowIndex: 0,
      );
      const innerEdge = CellEdge.vertical(nextColumnIndex: 1, rowIndex: 0);

      setUp(() => controller.selectTool(ObjectTool(ObjectType.window)));

      test('when hovering an outer area edge, then placing the edge object is '
          'previewed', () {
        expect(
          controller.cursorPreviewAtEdge(outerAreaEdge),
          CursorPreview(
            const {},
            cellEdges: {
              outerAreaEdge: const CellEdgeCursorPreview(
                placed: ObjectType.window,
              ),
            },
          ),
        );
      });

      test(
        'when applied on an outer area edge, then the edge object is placed',
        () {
          controller.applySelectedToolAtEdge(outerAreaEdge);

          expect(controller.puzzle.edgeObjects, {
            outerAreaEdge: ObjectType.window,
          });
        },
      );

      test(
        'when applied on an inner area edge between different rooms, then the '
        'edge object is placed',
        () {
          controller
            ..createRoomDefinition(name: 'Flur', texture: RoomTexture('sand'))
            ..applySelectedToolAt(topLeft)
            ..selectTool(ObjectTool(ObjectType.window))
            ..applySelectedToolAtEdge(innerEdge);

          expect(controller.puzzle.edgeObjects, {innerEdge: ObjectType.window});
        },
      );

      test(
        'when the same edge object is already on the area edge, then hovering '
        'previews erasing it and clicking erases it',
        () {
          controller.applySelectedToolAtEdge(outerAreaEdge);

          expect(
            controller.cursorPreviewAtEdge(outerAreaEdge),
            CursorPreview(
              const {},
              cellEdges: {
                outerAreaEdge: const CellEdgeCursorPreview(
                  erased: ObjectType.window,
                ),
              },
            ),
          );

          controller.applySelectedToolAtEdge(outerAreaEdge);

          expect(controller.puzzle.edgeObjects, isEmpty);
        },
      );

      test('when hovering or clicking an edge that is no area edge, then nothing is '
          'previewed and clicking is a no-op', () {
        final before = controller.puzzle;

        expect(controller.cursorPreviewAtEdge(innerEdge), CursorPreview.none);
        controller.applySelectedToolAtEdge(innerEdge);
        expect(controller.puzzle, before);
      });

      test('when applied to a cell instead of an edge, then nothing is '
          'previewed and clicking is a no-op', () {
        final before = controller.puzzle;

        expect(controller.cursorPreviewAt(topLeft), CursorPreview.none);
        controller.applySelectedToolAt(topLeft);
        expect(controller.puzzle, before);
      });

      test('when an edge object is placed on a verified puzzle, then the '
          'puzzle becomes unverified', () async {
        solver.result = const SolverResult(
          status: SolverStatus.unique,
          solutions: [Solution({})],
          steps: [],
          difficulty: difficulty,
        );
        await controller.verifyPuzzle();
        expect(controller.puzzle.status, PuzzleStatus.valid);

        controller.applySelectedToolAtEdge(outerAreaEdge);

        expect(controller.puzzle.status, PuzzleStatus.unchecked);
        expect(controller.verificationReport, isNull);
      });
    });

    group('given placed edge objects', () {
      const outerWindowEdge = CellEdge.horizontal(
        columnIndex: 0,
        nextRowIndex: 0,
      );
      const innerWindowEdge = CellEdge.vertical(
        nextColumnIndex: 1,
        rowIndex: 0,
      );
      const topRightNeighbor = CellPosition(column: 1, row: 0);

      setUp(() {
        controller
          ..createRoomDefinition(name: 'Flur', texture: RoomTexture('sand'))
          ..applySelectedToolAt(topLeft)
          ..selectTool(ObjectTool(ObjectType.window))
          ..applySelectedToolAtEdge(outerWindowEdge)
          ..selectTool(ObjectTool(ObjectType.window))
          ..applySelectedToolAtEdge(innerWindowEdge);
      });

      test('when the eraser hovers an edge with an edge object, then erasing '
          'that edge object is previewed', () {
        controller.selectTool(const EraserTool());

        expect(
          controller.cursorPreviewAtEdge(innerWindowEdge),
          CursorPreview(
            const {},
            cellEdges: {
              innerWindowEdge: const CellEdgeCursorPreview(
                erased: ObjectType.window,
              ),
            },
          ),
        );
      });

      test('when the eraser hovers an edge without an edge object, then '
          'nothing is previewed and clicking is a no-op', () {
        const emptyAreaEdge = CellEdge.vertical(
          nextColumnIndex: 0,
          rowIndex: 0,
        );
        controller.selectTool(const EraserTool());
        final before = controller.puzzle;

        expect(
          controller.cursorPreviewAtEdge(emptyAreaEdge),
          CursorPreview.none,
        );
        controller.applySelectedToolAtEdge(emptyAreaEdge);
        expect(controller.puzzle, before);
      });

      test('when the eraser clicks an edge with an edge object, then only '
          'that edge object is removed and adjacent cell contents stay '
          'intact', () {
        controller
          ..selectTool(ObjectTool(ObjectType.flower))
          ..applySelectedToolAt(topLeft)
          ..selectTool(ObjectTool(ObjectType.craftingTable))
          ..applySelectedToolAt(topRightNeighbor)
          ..selectTool(const EraserTool());
        final topLeftBefore = controller.puzzle.cellAt(topLeft);
        final neighborBefore = controller.puzzle.cellAt(topRightNeighbor);

        controller.applySelectedToolAtEdge(innerWindowEdge);

        expect(controller.puzzle.edgeObjects, {
          outerWindowEdge: ObjectType.window,
        });
        expect(controller.puzzle.cellAt(topLeft), topLeftBefore);
        expect(controller.puzzle.cellAt(topRightNeighbor), neighborBefore);
      });

      test(
        'when painting a room would join two rooms across an area edge with a '
        'edge object, then it is blocked',
        () {
          controller.selectTool(const RoomTool(0));
          final before = controller.puzzle;

          expect(controller.cursorPreviewAt(topLeft), CursorPreview.none);
          controller.applySelectedToolAt(topLeft);
          expect(controller.puzzle, before);
        },
      );

      test('when painting a different room keeps every adjacent edge object '
          'on an area edge, then it succeeds and keeps the edge objects', () {
        controller.createRoomDefinition(
          name: 'Küche',
          texture: RoomTexture('ziegel'),
        );
        final kitchenId = controller.puzzle.roomDefinitions.last.id;

        expect(
          controller.cursorPreviewAt(topLeft),
          CursorPreview({
            topLeft: CellCursorPreview(placed: {RoomTextureVisual(kitchenId)}),
          }),
        );

        controller.applySelectedToolAt(topLeft);

        expect(controller.puzzle.cellAt(topLeft).roomDefinitionId, kitchenId);
        expect(controller.puzzle.edgeObjects, {
          outerWindowEdge: ObjectType.window,
          innerWindowEdge: ObjectType.window,
        });
      });

      test('when erasing a cell room would leave both sides of an area edge with a '
          'edge object empty or outside the grid, then it is blocked', () {
        controller.selectTool(const EraserTool());
        final before = controller.puzzle;

        expect(controller.cursorPreviewAt(topLeft), CursorPreview.none);
        controller.applySelectedToolAt(topLeft);
        expect(controller.puzzle, before);
      });

      test(
        'when erasing one side of an inner area edge with an edge object, then '
        'it succeeds and keeps the edge object on the remaining outer '
        'area edge',
        () {
          controller
            ..selectTool(const EraserTool())
            ..applySelectedToolAtEdge(outerWindowEdge);

          expect(
            controller.cursorPreviewAt(topLeft),
            CursorPreview({
              topLeft: CellCursorPreview(erased: {const RoomTextureVisual(1)}),
            }),
          );

          controller.applySelectedToolAt(topLeft);

          expect(controller.puzzle.cellAt(topLeft), Cell.empty);
          expect(controller.puzzle.edgeObjects, {
            innerWindowEdge: ObjectType.window,
          });

          final afterFirstErase = controller.puzzle;
          expect(
            controller.cursorPreviewAt(topRightNeighbor),
            CursorPreview.none,
          );
          controller.applySelectedToolAt(topRightNeighbor);
          expect(controller.puzzle, afterFirstErase);
        },
      );

      test('when erasing a cell object on a cell next to an edge object, then '
          'it still succeeds', () {
        controller
          ..selectTool(ObjectTool(ObjectType.flower))
          ..applySelectedToolAt(topLeft)
          ..selectTool(const EraserTool());

        controller.applySelectedToolAt(topLeft);
        expect(controller.puzzle.cellAt(topLeft).objectType, isNull);
        expect(controller.puzzle.cellAt(topLeft).roomDefinitionId, 1);
      });
    });

    test('when saved, then the edited puzzle is stored', () async {
      controller.createRoomDefinition(
        name: 'Bad',
        texture: RoomTexture('sand'),
      );

      await controller.savePuzzle();

      expect(await repository.getPuzzle('1'), controller.puzzle);
    });

    group('when verified', () {
      final draftPosition = const CellPosition(column: 0, row: 0);
      final otherPosition = const CellPosition(column: 1, row: 1);

      SolverResult resultWith(List<Solution> solutions) => SolverResult(
        status: switch (solutions.length) {
          0 => SolverStatus.none,
          1 => SolverStatus.unique,
          _ => SolverStatus.multiple,
        },
        solutions: solutions,
        steps: const [],
        difficulty: solutions.length == 1 ? difficulty : null,
      );

      test('then the edited puzzle is solved', () async {
        controller.createRoomDefinition(
          name: 'Bad',
          texture: RoomTexture('sand'),
        );
        final editedPuzzle = controller.puzzle;

        await controller.verifyPuzzle();

        expect(solver.solvedPuzzles, [editedPuzzle]);
      });

      test('when edited meanwhile, then the in-flight run is cancelled and the '
          'outcome is discarded', () async {
        final pendingResult = solver.pendingResult = Completer();
        final verification = controller.verifyPuzzle();

        controller.createRoomDefinition(
          name: 'Bad',
          texture: RoomTexture('sand'),
        );

        expect(solver.cancellationTokens.single?.cancelled, isTrue);
        expect(controller.isVerifying, isFalse);

        pendingResult.complete(resultWith([const Solution({})]));
        await verification;

        expect(controller.puzzle.status, PuzzleStatus.unchecked);
        expect(controller.verificationReport, isNull);
        expect(controller.isVerifying, isFalse);
      });

      test('when cancelled while verifying, then the in-flight run is '
          'cancelled and saved puzzle status is unchanged', () async {
        final savedSolution = Solution({0: draftPosition});
        controller = PuzzleEditorController(
          repository: repository,
          solver: solver.solve,
          nameGenerator: controller.nameGenerator,
          skinPicker: controller.skinPicker,
          puzzle: controller.puzzle.copyWith(
            status: PuzzleStatus.valid,
            solution: () => savedSolution,
            difficulty: () => difficulty,
          ),
        );
        final pendingResult = solver.pendingResult = Completer();
        final verification = controller.verifyPuzzle();

        controller.cancelVerification();

        expect(solver.cancellationTokens.single?.cancelled, isTrue);
        expect(controller.isVerifying, isFalse);
        expect(controller.verificationReport, isNull);

        pendingResult.complete(resultWith(const []));
        await verification;

        expect(controller.puzzle.status, PuzzleStatus.valid);
        expect(controller.puzzle.solution, savedSolution);
        expect(controller.puzzle.difficulty, difficulty);
        expect(controller.verificationReport, isNull);
        expect(controller.isVerifying, isFalse);
      });

      group('given a unique solution', () {
        final solution = Solution({0: draftPosition});

        setUp(() => solver.result = resultWith([solution]));

        test('then the puzzle is valid and stores the solution', () async {
          await controller.verifyPuzzle();

          expect(controller.puzzle.status, PuzzleStatus.valid);
          expect(controller.puzzle.solution, solution);
          expect(controller.puzzle.difficulty, difficulty);
          expect(
            controller.verificationReport?.result.status,
            SolverStatus.unique,
          );
        });

        test('when edited afterwards, then the report is cleared', () async {
          await controller.verifyPuzzle();

          controller.createRoomDefinition(
            name: 'Bad',
            texture: RoomTexture('sand'),
          );

          expect(controller.verificationReport, isNull);
          expect(controller.puzzle.status, PuzzleStatus.unchecked);
        });
      });

      for (final solutions in [
        <Solution>[],
        [
          Solution({0: draftPosition}),
          Solution({0: otherPosition}),
        ],
      ]) {
        test(
          'given ${solutions.length} solutions, then the puzzle is invalid',
          () async {
            solver.result = resultWith(solutions);

            await controller.verifyPuzzle();

            expect(controller.puzzle.status, PuzzleStatus.invalid);
            expect(controller.puzzle.solution, isNull);
            expect(controller.verificationReport?.result.solutions, solutions);
          },
        );
      }

      test('exposes verification progress while running and clears it on '
          'completion', () async {
        final pendingResult = solver.pendingResult = Completer();
        var notifications = 0;
        controller.addListener(() => notifications++);
        final progress = SolverProgress(
          phase: SolverPhase.buildingSolutionPath,
          positionsByCharacterId: {0: draftPosition},
          placedPersonCount: 1,
          totalPersonCount: 2,
        );

        final verification = controller.verifyPuzzle();
        notifications = 0;
        solver.progressCallbacks.single?.call(progress);

        expect(controller.verificationProgress, progress);
        expect(notifications, 1);

        pendingResult.complete(resultWith([]));
        await verification;

        expect(controller.verificationProgress, isNull);
      });

      test('clears verification progress and ignores later updates when '
          'cancelled', () async {
        final pendingResult = solver.pendingResult = Completer();
        final progress = SolverProgress(
          phase: SolverPhase.searching,
          positionsByCharacterId: {0: draftPosition},
        );

        final verification = controller.verifyPuzzle();
        final onProgress = solver.progressCallbacks.single;
        onProgress?.call(progress);
        controller.cancelVerification();

        expect(controller.verificationProgress, isNull);

        onProgress?.call(progress);
        expect(controller.verificationProgress, isNull);

        pendingResult.complete(null);
        await verification;
      });

      test(
        'reuses a completed solution preview result without re-solving',
        () async {
          final solution = Solution({0: draftPosition});
          solver.result = resultWith([solution]);
          final previewDone = Completer<void>();
          void onPreviewChange() {
            if (!controller.solutionPreview.computing &&
                !previewDone.isCompleted) {
              previewDone.complete();
            }
          }

          controller.solutionPreview.addListener(onPreviewChange);
          addTearDown(
            () => controller.solutionPreview.removeListener(onPreviewChange),
          );
          controller.solutionPreview.start();
          await previewDone.future;
          expect(solver.solvedPuzzles, hasLength(1));

          await controller.verifyPuzzle();

          expect(solver.solvedPuzzles, hasLength(1));
          expect(controller.puzzle.status, PuzzleStatus.valid);
          expect(controller.puzzle.solution, solution);
          expect(controller.verificationReport?.result, solver.result);
        },
      );

      test('attaches to an in-flight solution preview run without starting a '
          'second solve', () async {
        final pendingResult = solver.pendingResult = Completer();
        controller.solutionPreview.start();
        expect(solver.solvedPuzzles, hasLength(1));

        final verification = controller.verifyPuzzle();
        expect(controller.isVerifying, isTrue);
        expect(solver.solvedPuzzles, hasLength(1));

        final solution = Solution({0: draftPosition});
        pendingResult.complete(resultWith([solution]));
        await verification;

        expect(controller.isVerifying, isFalse);
        expect(controller.puzzle.status, PuzzleStatus.valid);
        expect(controller.verificationReport?.result.solutions, [solution]);
      });

      test(
        'when cancelled while attached to an in-flight solution preview '
        'run, then verification detaches without cancelling the preview',
        () async {
          final pendingResult = solver.pendingResult = Completer();
          controller.solutionPreview.start();

          final verification = controller.verifyPuzzle();
          controller.cancelVerification();

          expect(controller.isVerifying, isFalse);
          expect(controller.verificationProgress, isNull);
          expect(solver.cancellationTokens.single?.cancelled, isFalse);
          expect(controller.solutionPreview.computing, isTrue);

          final solution = Solution({0: draftPosition});
          final expected = resultWith([solution]);
          pendingResult.complete(expected);
          await verification;

          expect(controller.verificationReport, isNull);
          expect(controller.puzzle.status, PuzzleStatus.unchecked);
          expect(controller.solutionPreview.computing, isFalse);
          expect(controller.solutionPreview.result, expected);
        },
      );

      test('toggling a person in solution preview leaves the selected tool '
          'unchanged', () {
        final initialTool = controller.selectedTool;
        final character = controller.puzzle.characters.first;

        controller.solutionPreview.toggleCharacter(character.id);

        expect(controller.selectedTool, initialTool);
        expect(
          controller.solutionPreview.isCharacterVisible(character.id),
          isFalse,
        );
      });

      test('uses an injected solution preview controller and leaves its '
          'lifecycle to the caller', () {
        final injectedPreview = SolutionPreviewController(
          solver: solver.solve,
          puzzle: controller.puzzle,
        );
        addTearDown(injectedPreview.dispose);
        final editor = PuzzleEditorController(
          repository: repository,
          nameGenerator: controller.nameGenerator,
          skinPicker: controller.skinPicker,
          solver: solver.solve,
          puzzle: controller.puzzle,
          solutionPreview: injectedPreview,
        );

        expect(editor.solutionPreview, same(injectedPreview));

        editor.dispose();
        injectedPreview.toggleEnabled();
        expect(injectedPreview.enabled, isFalse);
      });
    });

    group('when tracking unsaved changes', () {
      test('is clean initially', () {
        expect(controller.dirty, isFalse);
      });

      test('becomes dirty when settings change and clean when reverted', () {
        final originalSettings = controller.puzzle.settings;

        controller.changeSettings(
          PuzzleSettings(
            name: 'Schloss',
            description: originalSettings.description,
            colorScheme: originalSettings.colorScheme,
          ),
        );
        expect(controller.dirty, isTrue);

        controller.changeSettings(originalSettings);
        expect(controller.dirty, isFalse);
      });

      test('becomes dirty when a cell is edited', () {
        controller.selectTool(ObjectTool(ObjectType.flower));
        controller.applySelectedToolAt(topLeft);

        expect(controller.dirty, isTrue);
      });

      test('becomes dirty when verification updates puzzle status', () async {
        solver.result = SolverResult(
          status: SolverStatus.unique,
          solutions: [
            Solution({0: topLeft}),
          ],
          steps: const [],
          difficulty: difficulty,
        );

        await controller.verifyPuzzle();

        expect(controller.dirty, isTrue);
      });

      test('becomes clean and notifies listeners after savePuzzle', () async {
        controller.selectTool(ObjectTool(ObjectType.flower));
        controller.applySelectedToolAt(topLeft);
        var notifications = 0;
        controller.addListener(() => notifications++);

        await controller.savePuzzle();

        expect(controller.dirty, isFalse);
        expect(notifications, 1);
      });
    });

    group('when remembering object variants', () {
      final poppy = ObjectType.flower.otherVariants.first;
      final redMushroom = ObjectType.mushroom.otherVariants.first;

      test('returns the default variant before any variant is selected', () {
        expect(
          controller.selectedVariantFor(ObjectType.flower),
          ObjectType.flower.defaultVariant,
        );
      });

      test('remembers the last selected variant per object type across tool '
          'switches', () {
        controller
          ..selectTool(ObjectTool(ObjectType.flower, variant: poppy))
          ..selectTool(ObjectTool(ObjectType.mushroom, variant: redMushroom))
          ..selectTool(const RoomTool(0))
          ..selectTool(const EraserTool());

        expect(controller.selectedVariantFor(ObjectType.flower), poppy);
        expect(controller.selectedVariantFor(ObjectType.mushroom), redMushroom);
        expect(
          controller.selectedVariantFor(ObjectType.ore),
          ObjectType.ore.defaultVariant,
        );
      });

      test('updates the remembered variant when the default variant is '
          'selected again', () {
        controller
          ..selectTool(ObjectTool(ObjectType.flower, variant: poppy))
          ..selectTool(ObjectTool(ObjectType.flower));

        expect(
          controller.selectedVariantFor(ObjectType.flower),
          ObjectType.flower.defaultVariant,
        );
      });
    });
  });
}
