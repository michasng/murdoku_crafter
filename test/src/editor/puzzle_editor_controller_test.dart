import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/editor/index.dart';

import '../create_test_puzzle.dart';
import '../persistence/puzzle_repository_fake.dart';

const _topLeft = CellPosition(column: 0, row: 0);
const _topRight = CellPosition(column: 3, row: 0);

void main() {
  group('PuzzleEditorController', () {
    late PuzzleRepositoryFake repository;
    late PuzzleEditorController controller;

    setUp(() {
      repository = PuzzleRepositoryFake();
      controller = PuzzleEditorController(
        repository: repository,
        nameGenerator: CharacterNameGenerator(Random(1)),
        puzzle: createTestPuzzle(id: '1', name: 'Villa'),
      );
    });

    group('when an area definition is created', () {
      setUp(() {
        controller.createAreaDefinition(
          name: 'Küche',
          texture: AreaTexture.water,
        );
      });

      test('then it is added and selected as the tool', () {
        final kitchen = controller.puzzle.areaDefinitions.last;
        expect(kitchen.name, 'Küche');
        expect(kitchen.texture, AreaTexture.water);
        expect(controller.selectedTool, AreaTool(kitchen.id));
      });

      test('then its ID differs from every other area definition', () {
        controller.createAreaDefinition(
          name: 'Bad',
          texture: AreaTexture.water,
        );

        final ids = controller.puzzle.areaDefinitions.map((area) => area.id);
        expect(ids.toSet(), hasLength(3));
      });

      test('when a cell is painted, then it belongs to that area', () {
        controller.applySelectedToolAt(_topLeft);

        final areas = computeAreas(controller.puzzle);
        expect(areas.map((area) => area.label), ['Küche', 'Raum']);
        expect(areas.first.cells, {_topLeft});
      });

      test(
        'when two unconnected cells are painted, then the areas are numbered',
        () {
          controller
            ..applySelectedToolAt(_topLeft)
            ..applySelectedToolAt(_topRight);

          expect(computeAreas(controller.puzzle).map((area) => area.label), [
            'Küche 1',
            'Raum',
            'Küche 2',
          ]);
        },
      );
    });

    group('when the eraser is selected', () {
      setUp(() => controller.selectTool(const EraserTool()));

      test('when a cell is erased, then it is empty', () {
        controller.applySelectedToolAt(_topLeft);

        expect(controller.puzzle.cellAt(_topLeft), Cell.empty);
      });

      test(
        'given a furnished cell, when erased, then each tap removes one layer',
        () {
          final cells = [...controller.puzzle.cells];
          cells[0] = const Cell(
            areaDefinitionId: 0,
            objectType: ObjectType.chair,
            draftCharacterId: 0,
          );
          controller = PuzzleEditorController(
            repository: repository,
            nameGenerator: controller.nameGenerator,
            puzzle: controller.puzzle.copyWith(cells: cells),
          )..selectTool(const EraserTool());

          final erasedCells = [
            for (var tapCount = 0; tapCount < 3; tapCount++)
              (controller..applySelectedToolAt(_topLeft)).puzzle.cellAt(
                _topLeft,
              ),
          ];

          expect(erasedCells, [
            const Cell(areaDefinitionId: 0, objectType: ObjectType.chair),
            const Cell(areaDefinitionId: 0),
            Cell.empty,
          ]);
        },
      );

      test('when an empty cell is erased, then nobody is notified', () {
        controller.applySelectedToolAt(_topLeft);
        var notificationCount = 0;
        controller.addListener(() => notificationCount++);

        controller.applySelectedToolAt(_topLeft);

        expect(notificationCount, 0);
      });
    });

    group('given an unused area definition', () {
      setUp(() {
        controller.createAreaDefinition(
          name: 'Küche',
          texture: AreaTexture.water,
        );
      });

      test('then it can be deleted', () {
        final kitchenId = controller.puzzle.areaDefinitions.last.id;

        expect(controller.isAreaDefinitionDeletable(kitchenId), isTrue);
      });

      test('when it is deleted, then it is removed', () {
        final kitchenId = controller.puzzle.areaDefinitions.last.id;

        controller.deleteAreaDefinition(kitchenId);

        expect(controller.puzzle.areaDefinitions.map((area) => area.name), [
          'Raum',
        ]);
      });

      test(
        'when it is deleted while selected, then the eraser is selected',
        () {
          final kitchenId = controller.puzzle.areaDefinitions.last.id;

          controller.deleteAreaDefinition(kitchenId);

          expect(controller.selectedTool, const EraserTool());
        },
      );
    });

    group('given an area definition in use', () {
      test('then it cannot be deleted', () {
        final roomId = controller.puzzle.areaDefinitions.single.id;

        expect(controller.isAreaDefinitionDeletable(roomId), isFalse);
      });

      test('when it is deleted, then the deletion is refused', () {
        final room = controller.puzzle.areaDefinitions.single;

        controller.deleteAreaDefinition(room.id);

        expect(controller.puzzle.areaDefinitions, [room]);
      });
    });

    group('given a valid puzzle', () {
      setUp(() {
        controller = PuzzleEditorController(
          repository: repository,
          nameGenerator: controller.nameGenerator,
          puzzle: controller.puzzle.copyWith(
            status: PuzzleStatus.valid,
            solution: () => const Solution({}),
          ),
        );
      });

      test('when a cell is painted, then the status is unchecked', () {
        controller
          ..selectTool(const EraserTool())
          ..applySelectedToolAt(_topLeft);

        expect(controller.puzzle.status, PuzzleStatus.unchecked);
        expect(controller.puzzle.solution, isNull);
      });

      test('when it is renamed, then the status is unchecked', () {
        controller.renamePuzzle('Schloss');

        expect(controller.puzzle.name, 'Schloss');
        expect(controller.puzzle.status, PuzzleStatus.unchecked);
      });

      test(
        'when an area definition is created, then the status is unchecked',
        () {
          controller.createAreaDefinition(
            name: 'Bad',
            texture: AreaTexture.sand,
          );

          expect(controller.puzzle.status, PuzzleStatus.unchecked);
        },
      );

      test('when a cell is repainted unchanged, then the status is kept', () {
        controller.applySelectedToolAt(_topLeft);

        expect(controller.puzzle.status, PuzzleStatus.valid);
      });
    });

    test(
      'when a name is re-rolled, then only it changes and keeps its initial',
      () {
        final [first, ...others] = controller.puzzle.characters;

        controller.rerollCharacterName(first.id);

        final [rerolled, ...unchanged] = controller.puzzle.characters;
        expect(rerolled.name, isNot(first.name));
        expect(rerolled.initial, first.initial);
        expect(unchanged, others);
      },
    );

    test('when saved, then the edited puzzle is stored', () async {
      controller.renamePuzzle('Schloss');

      await controller.savePuzzle();

      expect(await repository.getPuzzle('1'), controller.puzzle);
    });
  });
}
