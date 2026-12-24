import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/editor/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';
import 'package:murdoku_crafter/src/internal/object_asset_path.dart';
import 'package:murdoku_crafter/src/internal/object_part_asset_path.dart';
import 'package:murdoku_crafter/src/internal/window_asset_path.dart';
import 'package:murdoku_crafter/src/solver/index.dart';
import 'package:murdoku_crafter/src/view/index.dart';
import 'package:murdoku_crafter/src/visualization/index.dart';

import '../create_test_puzzle.dart';
import '../create_test_skin_picker.dart';
import '../domain/name_source_fake.dart';
import '../grid_rect_of.dart';
import '../multi_cell_variant_of.dart';
import '../pan_and_zoom_grid.dart';
import '../persistence/puzzle_repository_fake.dart';
import '../random_stub.dart';
import '../solver/puzzle_solver_stub.dart';

final _textures = [
  const RoomTexture('wasser'),
  for (var index = 0; index < 40; index++) RoomTexture('textur_$index'),
];

Finder _objectTile(ObjectType objectType) =>
    find.widgetWithText(ListTile, objectType.germanNoun);

String _bedPartAsset(int partIndex) => objectPartAssetPath(
  ObjectType.bed,
  ObjectType.bed.defaultVariant,
  CardinalDirection.south,
  partIndex,
);

final _horizontalWindowAsset = windowAssetPath(CellEdgeOrientation.horizontal);

void main() {
  group('PuzzleEditorScreen', () {
    const topLeft = CellPosition(column: 0, row: 0);
    const skins = [Skin('alex'), Skin('darth_vader'), Skin.defaultSkin];
    late PuzzleRepositoryFake repository;
    late PuzzleSolverStub solver;
    late PuzzleEditorController controller;

    setUp(() {
      repository = PuzzleRepositoryFake();
      solver = PuzzleSolverStub();
      controller = PuzzleEditorController(
        repository: repository,
        solver: solver.solve,
        skinPicker: createTestSkinPicker(),
        nameGenerator: CharacterNameGenerator(
          random: RandomStub(0),
          nameSource: const NameSourceFake(),
        ),
        puzzle: createTestPuzzle(id: '1', name: 'Villa'),
      );
    });

    Future<void> showEditor(
      WidgetTester tester, {
      Size size = const Size(1200, 3600),
      bool settle = true,
    }) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        RoomTextureCatalogScope(
          textures: _textures,
          child: SkinCatalogScope(
            skins: skins,
            child: MaterialApp(
              home: PuzzleEditorScreen(
                controller: controller,
                createReplayController: (puzzle, result) =>
                    SolverReplayController(puzzle: puzzle, result: result),
              ),
            ),
          ),
        ),
      );
      if (settle) {
        await tester.pumpAndSettle();
      } else {
        await tester.pump();
      }
    }

    testWidgets('given a narrow window, then the tools are in a sheet', (
      tester,
    ) async {
      await showEditor(tester, size: const Size(500, 900));

      expect(
        find.descendant(
          of: find.byType(DraggableScrollableSheet),
          matching: find.byType(EditorToolPanel),
        ),
        findsOneWidget,
      );
    });

    Offset centerOf(WidgetTester tester, CellPosition position) {
      final mapRect = mapRectOf(tester);
      final cellSizePixels = mapRect.width / controller.puzzle.columnCount;
      return mapRect.topLeft +
          Offset(
            (position.column + 0.5) * cellSizePixels,
            (position.row + 0.5) * cellSizePixels,
          );
    }

    Future<void> createRoom(WidgetTester tester, String name) async {
      await tester.tap(find.text('Neuer Raum'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), name);
      await tester.ensureVisible(
        find.byKey(const ValueKey(RoomTexture('wasser'))),
      );
      await tester.tap(find.byKey(const ValueKey(RoomTexture('wasser'))));
      await tester.tap(find.text('Erstellen'));
      await tester.pumpAndSettle();
    }

    Future<void> openRoomEditor(WidgetTester tester, String roomName) async {
      await tester.tap(
        find.descendant(
          of: find.widgetWithText(ListTile, roomName),
          matching: find.byTooltip('Raum bearbeiten'),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('when a room is created and a cell tapped, then it is shown', (
      tester,
    ) async {
      await showEditor(tester);

      await createRoom(tester, 'Küche');
      await tester.tapAt(centerOf(tester, topLeft));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(PuzzleGridView),
          matching: find.text('Küche'),
        ),
        findsOneWidget,
      );
      expect(
        controller.puzzle.roomDefinitions.last.texture,
        RoomTexture('wasser'),
      );
    });

    testWidgets(
      'given a narrow window, when the last texture is scrolled to and '
      'picked, then the room gets it',
      (tester) async {
        await showEditor(tester, size: const Size(400, 700));
        await tester.drag(find.byType(EditorToolPanel), const Offset(0, -300));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Neuer Raum'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Neuer Raum'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField), 'Keller');
        final lastTexture = find.byKey(ValueKey(_textures.last));
        expect(lastTexture, findsNothing);

        const textureScrollStepPixels = 100.0;
        await tester.scrollUntilVisible(
          lastTexture,
          textureScrollStepPixels,
          scrollable: find
              .descendant(
                of: find.byType(GridView),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.drag(
          find.byType(GridView),
          const Offset(0, -textureScrollStepPixels),
        );
        await tester.pumpAndSettle();
        await tester.tap(lastTexture);
        await tester.tap(find.text('Erstellen'));
        await tester.pumpAndSettle();

        expect(controller.puzzle.roomDefinitions.last.texture, _textures.last);
      },
    );

    testWidgets('when the room name is left empty, then nothing is created', (
      tester,
    ) async {
      await showEditor(tester);

      await createRoom(tester, ' ');

      expect(find.text('Bitte einen Namen eingeben'), findsOneWidget);
      expect(controller.puzzle.roomDefinitions, hasLength(1));
    });

    testWidgets('when the eraser is dragged over cells, then they are empty', (
      tester,
    ) async {
      await showEditor(tester);

      await tester.tap(find.text('Radierer'));
      await tester.dragFrom(
        centerOf(tester, topLeft),
        centerOf(tester, const CellPosition(column: 3, row: 0)) -
            centerOf(tester, topLeft),
      );
      await tester.pumpAndSettle();

      expect(controller.puzzle.cells.take(4), everyElement(Cell.empty));
    });

    testWidgets('given a room in use, then it cannot be deleted', (
      tester,
    ) async {
      await showEditor(tester);

      await openRoomEditor(tester, 'Wald');

      final deleteButton = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Löschen'),
      );
      expect(deleteButton.onPressed, isNull);
    });

    testWidgets('given an unused room, when deleted, then it disappears', (
      tester,
    ) async {
      await showEditor(tester);
      await createRoom(tester, 'Küche');

      await openRoomEditor(tester, 'Küche');
      await tester.tap(find.text('Löschen'));
      await tester.pumpAndSettle();

      expect(find.text('Küche'), findsNothing);
    });

    testWidgets('when a room is edited and saved, then it changes', (
      tester,
    ) async {
      await showEditor(tester);
      await createRoom(tester, 'Küche');

      await openRoomEditor(tester, 'Küche');
      expect(find.widgetWithText(TextFormField, 'Küche'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'Keller');
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Speichern'),
        ),
      );
      await tester.pumpAndSettle();

      expect(controller.puzzle.roomDefinitions.last.name, 'Keller');
      expect(find.text('Küche'), findsNothing);
    });

    testWidgets('when a room edit is cancelled, then nothing changes', (
      tester,
    ) async {
      await showEditor(tester);
      await createRoom(tester, 'Küche');

      await openRoomEditor(tester, 'Küche');
      await tester.enterText(find.byType(TextFormField), 'Keller');
      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();

      expect(controller.puzzle.roomDefinitions.last.name, 'Küche');
    });

    testWidgets('when a room is edited, then texture names are shown', (
      tester,
    ) async {
      await showEditor(tester);

      await openRoomEditor(tester, 'Wald');

      expect(find.text('Wasser'), findsOneWidget);
    });

    testWidgets('then the cast is shown with the victim\'s clue', (
      tester,
    ) async {
      await showEditor(tester);

      for (final name in ['Anton', 'Bernd', 'Chris']) {
        expect(find.text('$name (Er)'), findsOneWidget);
      }
      expect(find.text('Otto'), findsOneWidget);
      expect(
        find.text(
          'Er war allein mit der Person, die den Mord begangen hat.',
          findRichText: true,
        ),
        findsOneWidget,
      );
    });

    testWidgets('when a suspect\'s clue is written, then it is shown', (
      tester,
    ) async {
      await showEditor(tester);

      await tester.tap(find.text('Hinweis hinzufügen').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bedingung hinzufügen'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(InputDecorator, 'Bedingung'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Zeile / Spalte').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Spalte'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(InputDecorator, 'Nummer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Übernehmen').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      expect(
        find.text('Er war in Spalte 2.', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Anton'), findsOneWidget);
      expect(find.text('Anton (Er)'), findsNothing);
      expect(controller.puzzle.characters.first.clue, isNot(Clue.none));
    });

    testWidgets('then the victim\'s clue cannot be edited', (tester) async {
      await showEditor(tester);

      await tester.tap(
        find.text(
          'Er war allein mit der Person, die den Mord begangen hat.',
          findRichText: true,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ClueDialog), findsNothing);
    });

    group('when a person is edited', () {
      Future<void> openDialog(WidgetTester tester) async {
        await showEditor(tester);
        await tester.tap(find.byTooltip('Person bearbeiten').first);
        await tester.pumpAndSettle();
      }

      Finder nameField() => find.descendant(
        of: find.byType(EditCharacterDialog),
        matching: find.byType(TextFormField),
      );

      testWidgets('then the dialog offers the skins by formatted name, '
          'sorted', (tester) async {
        await openDialog(tester);

        expect(
          find.text(
            'Person "${controller.puzzle.characters.first.initial}" bearbeiten',
          ),
          findsOneWidget,
        );
        expect(find.text('Alex'), findsOneWidget);
        expect(find.text('Darth Vader'), findsOneWidget);
        expect(
          tester.getTopLeft(find.text('Alex')).dx,
          lessThan(tester.getTopLeft(find.text('Darth Vader')).dx),
        );
      });

      testWidgets('when name, gender and skin are changed and saved, then '
          'they apply', (tester) async {
        await openDialog(tester);

        await tester.enterText(
          nameField(),
          '${controller.puzzle.characters.first.initial}ucker',
        );
        await tester.tap(find.text('Frau'));
        await tester.tap(find.byKey(const ValueKey(Skin('alex'))));
        await tester.tap(
          find.descendant(
            of: find.byType(EditCharacterDialog),
            matching: find.text('Speichern'),
          ),
        );
        await tester.pumpAndSettle();

        final edited = controller.puzzle.characters.first;
        expect(
          edited.name,
          '${controller.puzzle.characters.first.initial}ucker',
        );
        expect(edited.gender, Gender.woman);
        expect(edited.skin, const Skin('alex'));
      });

      testWidgets('when only the gender is changed, then the typed name is '
          'kept', (tester) async {
        await openDialog(tester);

        await tester.enterText(
          nameField(),
          '${controller.puzzle.characters.first.initial}ucker',
        );
        await tester.tap(find.text('Frau'));
        await tester.tap(
          find.descendant(
            of: find.byType(EditCharacterDialog),
            matching: find.text('Speichern'),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          controller.puzzle.characters.first.name,
          '${controller.puzzle.characters.first.initial}ucker',
        );
      });

      testWidgets('when the name starts with another letter, then it cannot be '
          'saved', (tester) async {
        await openDialog(tester);
        final before = controller.puzzle;
        final initial = before.characters.first.initial;

        await tester.enterText(nameField(), '${initial}x'.toLowerCase());
        await tester.tap(
          find.descendant(
            of: find.byType(EditCharacterDialog),
            matching: find.text('Speichern'),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Der Name muss mit "$initial" beginnen'),
          findsOneWidget,
        );
        expect(controller.puzzle, before);
      });

      testWidgets('when the name is empty, then it cannot be saved', (
        tester,
      ) async {
        await openDialog(tester);
        final before = controller.puzzle;

        await tester.enterText(nameField(), '  ');
        await tester.tap(
          find.descendant(
            of: find.byType(EditCharacterDialog),
            matching: find.text('Speichern'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(EditCharacterDialog), findsOneWidget);
        expect(controller.puzzle, before);
      });

      testWidgets('when randomized and saved, then name and gender are '
          're-rolled', (tester) async {
        await openDialog(tester);

        await tester.tap(find.text('Würfeln'));
        await tester.tap(
          find.descendant(
            of: find.byType(EditCharacterDialog),
            matching: find.text('Speichern'),
          ),
        );
        await tester.pumpAndSettle();

        final edited = controller.puzzle.characters.first;
        expect(edited.name, 'Anna');
        expect(edited.gender, Gender.woman);
      });

      testWidgets('when changed and cancelled, then nothing changes', (
        tester,
      ) async {
        await openDialog(tester);
        final before = controller.puzzle;

        await tester.enterText(
          nameField(),
          '${controller.puzzle.characters.first.initial}ucker',
        );
        await tester.tap(find.text('Würfeln'));
        await tester.tap(find.text('Abbrechen'));
        await tester.pumpAndSettle();

        expect(controller.puzzle, before);
      });

      testWidgets('given the first person, then it cannot be deleted', (
        tester,
      ) async {
        await openDialog(tester);

        expect(find.text('Löschen'), findsNothing);
      });
    });

    testWidgets('when an object is placed, then it is drawn on the grid', (
      tester,
    ) async {
      await showEditor(tester);

      await tester.tap(find.text(ObjectType.craftingTable.germanNoun));
      await tester.tapAt(centerOf(tester, topLeft));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(PuzzleGridView),
          matching: find.byType(ObjectPicture),
        ),
        findsOneWidget,
      );
    });

    group('when dragging with an object tool', () {
      const col1 = CellPosition(column: 1, row: 0);
      const col2 = CellPosition(column: 2, row: 0);
      const col3 = CellPosition(column: 3, row: 0);

      testWidgets('given the drag starts on an empty cell, then it locks to '
          'placing and does not erase existing matching objects or flicker '
          'when dragged back', (tester) async {
        controller
          ..selectTool(ObjectTool(ObjectType.craftingTable))
          ..applySelectedToolAt(col1);
        await showEditor(tester);

        final gesture = await tester.startGesture(centerOf(tester, topLeft));
        await gesture.moveTo(centerOf(tester, col1));
        await gesture.moveTo(centerOf(tester, col2));
        await gesture.moveTo(centerOf(tester, topLeft));
        await gesture.up();
        await tester.pumpAndSettle();

        for (final position in [topLeft, col1, col2]) {
          expect(
            controller.puzzle.cellAt(position).objectType,
            ObjectType.craftingTable,
          );
        }
      });

      testWidgets('given the drag starts on a matching object, then it locks '
          'to erasing only matching objects', (tester) async {
        controller
          ..selectTool(ObjectTool(ObjectType.flower))
          ..applySelectedToolAt(col3)
          ..selectTool(ObjectTool(ObjectType.craftingTable))
          ..applySelectedToolAt(topLeft)
          ..applySelectedToolAt(col2);
        await showEditor(tester);

        final gesture = await tester.startGesture(centerOf(tester, topLeft));
        await gesture.moveTo(centerOf(tester, col1));
        await gesture.moveTo(centerOf(tester, col2));
        await gesture.moveTo(centerOf(tester, col3));
        await gesture.moveTo(centerOf(tester, topLeft));
        await gesture.up();
        await tester.pumpAndSettle();

        expect(controller.puzzle.cellAt(topLeft).objectType, isNull);
        expect(controller.puzzle.cellAt(col1).objectType, isNull);
        expect(controller.puzzle.cellAt(col2).objectType, isNull);
        expect(controller.puzzle.cellAt(col3).objectType, ObjectType.flower);
      });

      testWidgets('when tapping the same cell twice, then the second tap '
          'erases the object', (tester) async {
        controller.selectTool(ObjectTool(ObjectType.craftingTable));
        await showEditor(tester);

        await tester.tapAt(centerOf(tester, topLeft));
        await tester.pumpAndSettle();
        expect(
          controller.puzzle.cellAt(topLeft).objectType,
          ObjectType.craftingTable,
        );

        await tester.tapAt(centerOf(tester, topLeft));
        await tester.pumpAndSettle();
        expect(controller.puzzle.cellAt(topLeft).objectType, isNull);
      });
    });

    testWidgets('given a small screen, then the actions show only icons', (
      tester,
    ) async {
      await showEditor(tester, size: const Size(400, 800));

      expect(find.text('Speichern'), findsNothing);
      expect(find.byTooltip('Speichern'), findsOneWidget);
      expect(find.text('Vorschau'), findsNothing);
      expect(find.byTooltip('Lösungsvorschau'), findsOneWidget);
    });

    group('solution preview', () {
      const middle = CellPosition(column: 1, row: 1);
      const bottomRight = CellPosition(column: 2, row: 2);

      testWidgets('starts enabled and toggles off and back on via Vorschau', (
        tester,
      ) async {
        final [first, second, ..._] = controller.puzzle.characters;
        solver.result = SolverResult(
          status: SolverStatus.multiple,
          solutions: const [],
          steps: const [],
          deducedOptionsByCharacterId: {
            first.id: {topLeft},
            second.id: {middle, bottomRight},
          },
        );
        await showEditor(tester);

        expect(find.text('Vorschau'), findsOneWidget);
        expect(find.byIcon(Icons.visibility_rounded), findsOneWidget);
        final initialMap = tester.widget<PuzzleGridView>(
          find.byType(PuzzleGridView),
        );
        expect(initialMap.placements, {topLeft: first});
        expect(initialMap.blockedCells, isNotEmpty);
        expect(initialMap.candidateMarks, {
          middle: [second],
          bottomRight: [second],
        });

        await tester.tap(find.text('Vorschau'));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.visibility_off_rounded), findsOneWidget);
        final hiddenMap = tester.widget<PuzzleGridView>(
          find.byType(PuzzleGridView),
        );
        expect(hiddenMap.placements, isEmpty);
        expect(hiddenMap.blockedCells, isEmpty);
        expect(hiddenMap.candidateMarks, isEmpty);

        await tester.tap(find.text('Vorschau'));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.visibility_rounded), findsOneWidget);
        final restoredMap = tester.widget<PuzzleGridView>(
          find.byType(PuzzleGridView),
        );
        expect(restoredMap.placements, {topLeft: first});
      });

      testWidgets('tapping persons toggles only their grid visuals and turns '
          'Vorschau off when the last person is disabled', (tester) async {
        final [first, second, ...rest] = controller.puzzle.characters;
        solver.result = SolverResult(
          status: SolverStatus.multiple,
          solutions: const [],
          steps: const [],
          deducedOptionsByCharacterId: {
            first.id: {topLeft},
            second.id: {middle, bottomRight},
          },
        );
        await showEditor(tester);
        final initialTool = controller.selectedTool;

        await tester.tap(find.text(formatCharacterName(first)));
        await tester.pump();

        expect(controller.selectedTool, initialTool);
        final filteredMap = tester.widget<PuzzleGridView>(
          find.byType(PuzzleGridView),
        );
        expect(filteredMap.placements, isEmpty);
        expect(filteredMap.blockedCells, isEmpty);
        expect(filteredMap.candidateMarks, {
          middle: [second],
          bottomRight: [second],
        });

        for (final character in [second, ...rest]) {
          await tester.tap(find.text(formatCharacterName(character)));
          await tester.pump();
        }

        expect(controller.solutionPreview.enabled, isFalse);
        expect(find.byIcon(Icons.visibility_off_rounded), findsOneWidget);

        await tester.tap(find.text('Vorschau'));
        await tester.pumpAndSettle();

        expect(controller.solutionPreview.enabled, isTrue);
        for (final character in controller.puzzle.characters) {
          expect(
            controller.solutionPreview.isCharacterVisible(character.id),
            isTrue,
          );
        }
      });

      testWidgets('clicking Prüfen reuses a completed background verification '
          'without re-solving', (tester) async {
        await showEditor(tester);
        expect(solver.solvedPuzzles, hasLength(1));

        await tester.tap(find.text('Prüfen'));
        await tester.pumpAndSettle();

        expect(solver.solvedPuzzles, hasLength(1));
        expect(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Keine Lösung'),
          ),
          findsOneWidget,
        );
      });

      testWidgets('clicking Prüfen attaches to an in-flight background '
          'verification without starting a second solve', (tester) async {
        final pendingResult = solver.pendingResult = Completer();
        await showEditor(tester, settle: false);
        expect(solver.solvedPuzzles, hasLength(1));

        await tester.tap(find.text('Prüfen'));
        await tester.pump();

        expect(solver.solvedPuzzles, hasLength(1));
        expect(find.text('Abbrechen'), findsOneWidget);

        pendingResult.complete(
          const SolverResult(
            status: SolverStatus.none,
            solutions: [],
            steps: [],
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Keine Lösung'),
          ),
          findsOneWidget,
        );
      });

      testWidgets('shows status header above persons and person candidate and '
          'murderer badges when preview is enabled, and hides them when '
          'disabled', (tester) async {
        final victim = controller.puzzle.characters.firstWhere(
          (character) => character.isVictim,
        );
        final murderer = controller.puzzle.characters.firstWhere(
          (character) => !character.isVictim,
        );
        final other = controller.puzzle.characters.firstWhere(
          (character) => !character.isVictim && character.id != murderer.id,
        );
        solver.result = SolverResult(
          status: SolverStatus.unique,
          solutions: [
            Solution({victim.id: topLeft, murderer.id: middle}),
          ],
          steps: const [],
          difficulty: 15,
          deducedOptionsByCharacterId: {
            victim.id: {topLeft},
            murderer.id: {middle},
            other.id: {middle, bottomRight},
          },
        );
        await showEditor(tester);

        expect(find.byType(SolutionPreviewStatusHeader), findsOneWidget);
        expect(
          tester.getTopLeft(find.byType(SolutionPreviewStatusHeader)).dy,
          lessThan(tester.getTopLeft(find.byType(EditorCastTools)).dy),
        );
        expect(find.text('Eindeutig lösbar'), findsOneWidget);
        expect(find.text('Ohne Annahmen · Schwierigkeit 15'), findsOneWidget);

        final murdererTile = find.ancestor(
          of: find.text(formatCharacterName(murderer)),
          matching: find.byType(CharacterListTile),
        );
        expect(
          find.descendant(of: murdererTile, matching: find.text('1')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: murdererTile, matching: find.byTooltip('Mörder')),
          findsOneWidget,
        );
        final otherTile = find.ancestor(
          of: find.text(formatCharacterName(other)),
          matching: find.byType(CharacterListTile),
        );
        expect(
          find.descendant(of: otherTile, matching: find.text('2')),
          findsOneWidget,
        );

        // Toggling a person's grid overlay off keeps their badge visible.
        await tester.tap(find.text(formatCharacterName(murderer)));
        await tester.pump();
        expect(
          find.descendant(of: murdererTile, matching: find.text('1')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: murdererTile, matching: find.byTooltip('Mörder')),
          findsOneWidget,
        );

        // Disabling Vorschau hides both status header and person badges.
        await tester.tap(find.text('Vorschau'));
        await tester.pumpAndSettle();

        expect(find.byType(SolutionPreviewStatusHeader), findsNothing);
        expect(find.byTooltip('Mörder'), findsNothing);
        expect(
          find.descendant(of: murdererTile, matching: find.text('1')),
          findsNothing,
        );
        expect(
          find.descendant(of: otherTile, matching: find.text('2')),
          findsNothing,
        );
      });
    });

    testWidgets('when the settings are changed, then the name is shown and '
        'only stored on save', (tester) async {
      await showEditor(tester);

      await tester.tap(find.text('Einstellungen'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Name'),
        'Schloss',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Beschreibung'),
        'Ein Krimi',
      );
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();
      expect(find.text('Schloss'), findsOneWidget);
      expect(repository.puzzlesById, isEmpty);

      await tester.tap(find.text('Speichern'));
      await tester.pumpAndSettle();

      expect(repository.puzzlesById['1']?.name, 'Schloss');
      expect(repository.puzzlesById['1']?.description, 'Ein Krimi');
    });

    testWidgets('when saved, then the puzzle is stored', (tester) async {
      await showEditor(tester);

      await tester.tap(find.text('Speichern'));
      await tester.pumpAndSettle();

      expect(repository.puzzlesById['1'], controller.puzzle);
      expect(find.text('Gespeichert'), findsOneWidget);
    });

    group('view transform', () {
      double cellWidth(WidgetTester tester) =>
          mapRectOf(tester).width / controller.puzzle.columnCount;

      Future<void> panWithRightButton(
        WidgetTester tester,
        Offset movement,
      ) async {
        final gesture = await tester.startGesture(
          mapRectOf(tester).topLeft,
          kind: PointerDeviceKind.mouse,
          buttons: kSecondaryButton,
        );
        await gesture.moveBy(movement);
        await gesture.up();
        await tester.pump();
      }

      testWidgets('when the wheel zooms toward a cell, then painting hits '
          'the cell under the cursor', (tester) async {
        await showEditor(tester);
        await createRoom(tester, 'Küche');
        final kitchenId = controller.puzzle.roomDefinitions.last.id;
        final center = centerOf(tester, topLeft);
        final unzoomedCellWidth = cellWidth(tester);

        await tester.sendEventToBinding(
          PointerScrollEvent(
            position: center,
            scrollDelta: const Offset(0, -100),
          ),
        );
        await tester.pump();
        await tester.tapAt(center + Offset(unzoomedCellWidth * 0.55, 0));
        await tester.pumpAndSettle();

        expect(controller.puzzle.cells.first.roomDefinitionId, kitchenId);
        expect(controller.puzzle.cells[1].roomDefinitionId, isNot(kitchenId));
      });

      testWidgets('when dragged with the right button, then the grid pans '
          'and nothing is painted', (tester) async {
        await showEditor(tester);
        await createRoom(tester, 'Küche');
        final kitchenId = controller.puzzle.roomDefinitions.last.id;
        final topLeftCenter = centerOf(tester, topLeft);
        final rectBefore = mapRectOf(tester);

        await panWithRightButton(tester, Offset(-cellWidth(tester), 0));

        expect(mapRectOf(tester).left, rectBefore.left - cellWidth(tester));
        expect(
          controller.puzzle.cells.map((cell) => cell.roomDefinitionId),
          everyElement(isNot(kitchenId)),
        );

        await tester.tapAt(topLeftCenter);
        await tester.pumpAndSettle();

        expect(
          controller.puzzle.cells.first.roomDefinitionId,
          isNot(kitchenId),
        );
        expect(controller.puzzle.cells[1].roomDefinitionId, kitchenId);
      });

      testWidgets('given a paint stroke, when a second finger lands, then '
          'the stroke is cancelled and the view transforms', (tester) async {
        await showEditor(tester);
        await tester.tap(find.text('Radierer'));
        await tester.pumpAndSettle();
        final rectBefore = mapRectOf(tester);

        final first = await tester.startGesture(
          centerOf(tester, topLeft),
          kind: PointerDeviceKind.touch,
        );
        await tester.pump();
        expect(controller.puzzle.cells.first, Cell.empty);

        final second = await tester.startGesture(
          centerOf(tester, const CellPosition(column: 3, row: 3)),
          kind: PointerDeviceKind.touch,
        );
        await first.moveBy(const Offset(-40, 0));
        await second.moveBy(const Offset(40, 0));
        await tester.pump();

        await first.moveBy(const Offset(500, 0));
        await tester.pump();
        await first.up();
        await second.up();
        await tester.pumpAndSettle();

        expect(controller.puzzle.cells.first, Cell.empty);
        expect(
          controller.puzzle.cells.skip(1),
          everyElement(isNot(Cell.empty)),
        );
        expect(mapRectOf(tester), isNot(rectBefore));
      });

      testWidgets('when the editor is reopened, then the view starts at the '
          'default view transform', (tester) async {
        tester.view
          ..physicalSize = const Size(1200, 3600)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        Future<void> openEditor() async {
          await tester.pumpWidget(
            MaterialApp(
              home: Builder(
                builder: (context) => TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => PuzzleEditorScreen(
                        controller: controller,
                        createReplayController: (puzzle, result) =>
                            SolverReplayController(
                              puzzle: puzzle,
                              result: result,
                            ),
                      ),
                    ),
                  ),
                  child: const Text('Editieren'),
                ),
              ),
            ),
          );
          await tester.tap(find.text('Editieren'));
          await tester.pumpAndSettle();
        }

        await openEditor();
        final rectBefore = mapRectOf(tester);

        await panWithRightButton(tester, const Offset(-120, 0));
        expect(mapRectOf(tester).left, rectBefore.left - 120);

        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        await openEditor();

        expect(mapRectOf(tester), rectBefore);
      });
    });

    group('selection preview', () {
      testWidgets('then the preview sits at the top-right of the grid '
          'viewport', (tester) async {
        await showEditor(tester);

        expect(
          tester.getTopRight(find.byType(EditorPreviewBadge)),
          tester.getTopRight(find.byType(TransformableView)),
        );
      });

      testWidgets('given a narrow window with the tools in a sheet, then the '
          'preview sits at the top-right of the grid viewport', (tester) async {
        await showEditor(tester, size: const Size(500, 900));

        expect(
          find.descendant(
            of: find.byType(DraggableScrollableSheet),
            matching: find.byType(EditorToolPanel),
          ),
          findsOneWidget,
        );
        expect(
          tester.getTopRight(find.byType(EditorPreviewBadge)),
          tester.getTopRight(find.byType(TransformableView)),
        );
      });

      testWidgets('when the grid is panned and zoomed, then the preview stays '
          'fixed', (tester) async {
        await showEditor(tester);

        await panAndZoomGrid(tester, find.byType(EditorPreviewBadge));
      });
    });

    group('when persons are added and removed', () {
      Future<void> openDialogOfLastSuspect(WidgetTester tester) async {
        await showEditor(tester);
        final lastSuspectIndex = controller.puzzle.characters.length - 2;
        await tester.tap(
          find.byTooltip('Person bearbeiten').at(lastSuspectIndex),
        );
        await tester.pumpAndSettle();
      }

      testWidgets('given the full cast, then none can be added', (
        tester,
      ) async {
        await showEditor(tester);

        expect(find.byTooltip('Person hinzufügen'), findsNothing);
      });

      testWidgets('given the victim, then it has no delete button', (
        tester,
      ) async {
        await showEditor(tester);
        await tester.tap(find.byTooltip('Person bearbeiten').last);
        await tester.pumpAndSettle();

        expect(find.text('Löschen'), findsNothing);
      });

      testWidgets('when the last suspect is deleted, then a person can be '
          'added again', (tester) async {
        await openDialogOfLastSuspect(tester);

        await tester.tap(find.text('Löschen'));
        await tester.pumpAndSettle();

        expect(controller.puzzle.characters, hasLength(3));
        await tester.tap(find.byTooltip('Person hinzufügen'));
        await tester.pumpAndSettle();
        expect(controller.puzzle.characters, hasLength(4));
        expect(find.byTooltip('Person hinzufügen'), findsNothing);
      });

      testWidgets('given the only suspect, then deletion is disabled', (
        tester,
      ) async {
        controller
          ..removeLastSuspect()
          ..removeLastSuspect();
        await openDialogOfLastSuspect(tester);

        final button = tester.widget<TextButton>(
          find.widgetWithText(TextButton, 'Löschen'),
        );
        expect(button.onPressed, isNull);
      });
    });

    group('when verified', () {
      Solution solutionPlacingFirstCharacterAt(int column) => Solution({
        for (final (index, character) in controller.puzzle.characters.indexed)
          character.id: CellPosition(
            column: (column + index) % controller.puzzle.columnCount,
            row: index,
          ),
      });

      Future<void> verify(WidgetTester tester) async {
        await tester.tap(find.text('Prüfen'));
        await tester.pumpAndSettle();
      }

      Finder dialogMaps() => find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(PuzzleGridView),
      );

      testWidgets('given a unique solution, then it is reported with the '
          'murderer', (tester) async {
        final puzzle = controller.puzzle;
        final [room] = puzzle.roomDefinitions;
        const hallId = 1;
        controller = PuzzleEditorController(
          repository: repository,
          solver: solver.solve,
          nameGenerator: controller.nameGenerator,
          skinPicker: controller.skinPicker,
          puzzle: puzzle.copyWith(
            roomDefinitions: [
              room,
              RoomDefinition(id: hallId, name: 'Flur', texture: room.texture),
            ],
            cells: [
              for (final (index, cell) in puzzle.cells.indexed)
                index < puzzle.cells.length ~/ 2
                    ? cell
                    : const Cell(roomDefinitionId: hallId, roomId: hallId),
            ],
          ),
        );
        solver.result = SolverResult(
          status: SolverStatus.unique,
          solutions: [solutionPlacingFirstCharacterAt(0)],
          steps: const [],
        );
        await showEditor(tester);

        await verify(tester);

        final murderer = controller.puzzle.characters[2];
        expect(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Eindeutig lösbar'),
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            'Der Mörder ist ${murderer.name} (${murderer.gender.pronoun}).',
          ),
          findsOneWidget,
        );
        expect(dialogMaps(), findsOneWidget);
        expect(controller.puzzle.status, PuzzleStatus.valid);
      });

      testWidgets('given several solutions, then two are shown', (
        tester,
      ) async {
        solver.result = SolverResult(
          status: SolverStatus.multiple,
          solutions: [
            solutionPlacingFirstCharacterAt(0),
            solutionPlacingFirstCharacterAt(1),
          ],
          steps: const [],
        );
        await showEditor(tester);

        await verify(tester);

        expect(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Mehrere Lösungen'),
          ),
          findsOneWidget,
        );
        expect(dialogMaps(), findsNWidgets(2));
        expect(controller.puzzle.status, PuzzleStatus.invalid);
      });

      testWidgets('when the solving steps are opened, then they are '
          'replayed', (tester) async {
        final [character, ..._] = controller.puzzle.characters;
        solver.result = SolverResult(
          status: SolverStatus.unique,
          solutions: [solutionPlacingFirstCharacterAt(0)],
          steps: [
            SolverStep(
              kind: SolverStepKind.contradiction,
              characterId: character.id,
              cells: const {},
              title: [TextSegment.plain('${character.name}: Widerspruch')],
              subtitle: const [],
              optionsByCharacterId: {
                character.id: {topLeft},
              },
            ),
          ],
        );
        await showEditor(tester);
        await verify(tester);

        await tester.tap(find.text('Lösungsweg'));
        await tester.pumpAndSettle();

        expect(find.byType(SolverReplayScreen), findsOneWidget);
        expect(
          find.text('${character.name}: Widerspruch', findRichText: true),
          findsOneWidget,
        );
      });

      testWidgets('when saving from the result dialog, then the verified '
          'puzzle is saved and the dialog closes', (tester) async {
        solver.result = SolverResult(
          status: SolverStatus.unique,
          solutions: [solutionPlacingFirstCharacterAt(0)],
          steps: const [],
        );
        await showEditor(tester);
        await verify(tester);

        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Speichern'),
          ),
        );
        await tester.pumpAndSettle();

        final saved = await repository.getPuzzle(controller.puzzle.id);
        expect(saved?.status, PuzzleStatus.valid);
        expect(find.byType(AlertDialog), findsNothing);
      });

      testWidgets('when closing the result dialog, then it closes', (
        tester,
      ) async {
        await showEditor(tester);
        await verify(tester);

        await tester.tap(find.text('Schließen'));
        await tester.pumpAndSettle();

        expect(find.byType(AlertDialog), findsNothing);
      });

      testWidgets('given no unique solution, then no solution path is '
          'offered', (tester) async {
        await showEditor(tester);

        await verify(tester);

        expect(find.text('Lösungsweg'), findsNothing);
      });

      testWidgets('given no solution, then it is reported', (tester) async {
        await showEditor(tester);

        await verify(tester);

        expect(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Keine Lösung'),
          ),
          findsOneWidget,
        );
        expect(dialogMaps(), findsNothing);
        await tester.tap(find.text('Schließen'));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
      });

      testWidgets('when verification is in progress, then the dialog opens '
          'immediately and transitions to the result on completion', (
        tester,
      ) async {
        final pendingResult = solver.pendingResult = Completer();
        await showEditor(tester, settle: false);

        await tester.tap(find.text('Prüfen'));
        await tester.pump();

        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.text('Abbrechen'), findsOneWidget);
        expect(find.text('Schließen'), findsNothing);

        pendingResult.complete(
          SolverResult(
            status: SolverStatus.unique,
            solutions: [solutionPlacingFirstCharacterAt(0)],
            steps: const [],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AlertDialog), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Eindeutig lösbar'),
          ),
          findsOneWidget,
        );
        expect(find.text('Abbrechen'), findsNothing);
        expect(find.text('Schließen'), findsOneWidget);
      });

      testWidgets('when aborted during standalone verification with preview '
          'disabled, then the solver is cancelled, the dialog closes, and '
          'puzzle status stays unchanged', (tester) async {
        final savedSolution = solutionPlacingFirstCharacterAt(0);
        const savedDifficulty = 17;
        controller = PuzzleEditorController(
          repository: repository,
          solver: solver.solve,
          nameGenerator: controller.nameGenerator,
          skinPicker: controller.skinPicker,
          puzzle: controller.puzzle.copyWith(
            status: PuzzleStatus.valid,
            solution: () => savedSolution,
            difficulty: () => savedDifficulty,
          ),
        );
        controller.solutionPreview.toggleEnabled();
        final pendingResult = solver.pendingResult = Completer();
        await showEditor(tester, settle: false);

        await tester.tap(find.text('Prüfen'));
        await tester.pump();

        await tester.tap(find.text('Abbrechen'));
        await tester.pumpAndSettle();

        expect(find.byType(AlertDialog), findsNothing);
        expect(solver.cancellationTokens.single?.cancelled, isTrue);

        pendingResult.complete(
          const SolverResult(
            status: SolverStatus.none,
            solutions: [],
            steps: [],
          ),
        );
        await tester.pump();

        expect(controller.puzzle.status, PuzzleStatus.valid);
      });

      testWidgets('when aborted while attached to an in-flight preview solve, '
          'then the dialog closes without cancelling the preview and puzzle '
          'status stays unchanged', (tester) async {
        final savedSolution = solutionPlacingFirstCharacterAt(0);
        const savedDifficulty = 17;
        controller = PuzzleEditorController(
          repository: repository,
          solver: solver.solve,
          nameGenerator: controller.nameGenerator,
          skinPicker: controller.skinPicker,
          puzzle: controller.puzzle.copyWith(
            status: PuzzleStatus.valid,
            solution: () => savedSolution,
            difficulty: () => savedDifficulty,
          ),
        );
        final pendingResult = solver.pendingResult = Completer();
        await showEditor(tester, settle: false);

        await tester.tap(find.text('Prüfen'));
        await tester.pump();

        await tester.tap(find.text('Abbrechen'));
        await tester.pump();

        expect(find.byType(AlertDialog), findsNothing);
        expect(solver.cancellationTokens.single?.cancelled, isFalse);

        pendingResult.complete(
          const SolverResult(
            status: SolverStatus.none,
            solutions: [],
            steps: [],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Keine Lösung'), findsOneWidget);
        expect(controller.puzzle.status, PuzzleStatus.valid);
        expect(controller.puzzle.solution, savedSolution);
        expect(controller.puzzle.difficulty, savedDifficulty);
        expect(find.byType(AlertDialog), findsNothing);
      });
    });

    group('when placing object variants', () {
      final poppy = ObjectType.flower.otherVariants.first;
      final defaultFlower = ObjectType.flower.defaultVariant;
      const secondCell = CellPosition(column: 1, row: 0);

      Finder variantThumbnail(String id) => find.byKey(ValueKey('variant-$id'));

      Future<void> selectFlower(WidgetTester tester) async {
        await tester.tap(_objectTile(ObjectType.flower));
        await tester.pumpAndSettle();
      }

      testWidgets('given an object type with variants, then its picker opens '
          'under the selected tile only', (tester) async {
        await showEditor(tester);
        expect(variantThumbnail(poppy.id), findsNothing);

        await selectFlower(tester);

        expect(variantThumbnail(defaultFlower.id), findsOneWidget);
        expect(variantThumbnail(poppy.id), findsOneWidget);

        await tester.tap(_objectTile(ObjectType.cobweb));
        await tester.pumpAndSettle();

        expect(variantThumbnail(poppy.id), findsNothing);
      });

      testWidgets('when a variant is picked, then the selection preview shows '
          'it and different variants are placed on different cells', (
        tester,
      ) async {
        await showEditor(tester);
        await createRoom(tester, 'Küche');
        await tester.tapAt(centerOf(tester, topLeft));
        await tester.tapAt(centerOf(tester, secondCell));
        await selectFlower(tester);

        await tester.tapAt(centerOf(tester, topLeft));
        await tester.tap(variantThumbnail(poppy.id));
        await tester.pumpAndSettle();
        await tester.tapAt(centerOf(tester, secondCell));
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byType(EditorPreviewBadge),
            matching: find.image(AssetImage(objectAssetPath(poppy))),
          ),
          findsOneWidget,
        );
        expect(controller.puzzle.cellAt(topLeft).objectVariant, isNull);
        expect(controller.puzzle.cellAt(secondCell).objectVariant, poppy);
      });

      testWidgets('when another variant is picked, then tapping a placed '
          'object swaps its variant in place', (tester) async {
        await showEditor(tester);
        await createRoom(tester, 'Küche');
        await tester.tapAt(centerOf(tester, topLeft));
        await selectFlower(tester);
        await tester.tapAt(centerOf(tester, topLeft));

        await tester.tap(variantThumbnail(poppy.id));
        await tester.pumpAndSettle();
        await tester.tapAt(centerOf(tester, topLeft));
        await tester.pumpAndSettle();

        expect(controller.puzzle.cellAt(topLeft).objectVariant, poppy);
      });

      testWidgets('when a variant is picked, then its object tile shows that '
          'variant and keeps it after switching tools', (tester) async {
        await showEditor(tester);
        await createRoom(tester, 'Küche');
        await selectFlower(tester);

        await tester.tap(variantThumbnail(poppy.id));
        await tester.pumpAndSettle();

        Finder flowerTileImage(ObjectVariant variant) => find.descendant(
          of: _objectTile(ObjectType.flower),
          matching: find.image(AssetImage(objectAssetPath(variant))),
        );

        expect(flowerTileImage(poppy), findsOneWidget);

        await tester.tap(_objectTile(ObjectType.cobweb));
        await tester.pumpAndSettle();
        expect(flowerTileImage(poppy), findsOneWidget);

        await tester.tap(find.widgetWithText(ListTile, 'Küche'));
        await tester.pumpAndSettle();
        expect(flowerTileImage(poppy), findsOneWidget);

        await tester.tap(find.widgetWithText(ListTile, 'Radierer'));
        await tester.pumpAndSettle();
        expect(flowerTileImage(poppy), findsOneWidget);
      });

      testWidgets('when switching away and selecting an object type again, '
          'then its previously selected variant is automatically selected', (
        tester,
      ) async {
        await showEditor(tester);
        await createRoom(tester, 'Küche');
        await tester.tapAt(centerOf(tester, topLeft));
        await selectFlower(tester);
        await tester.tap(variantThumbnail(poppy.id));
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(ListTile, 'Radierer'));
        await tester.pumpAndSettle();
        await selectFlower(tester);
        await tester.tapAt(centerOf(tester, topLeft));
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byType(EditorPreviewBadge),
            matching: find.image(AssetImage(objectAssetPath(poppy))),
          ),
          findsOneWidget,
        );
        expect(controller.puzzle.cellAt(topLeft).objectVariant, poppy);
      });
    });

    group('when placing large chests', () {
      const secondCell = CellPosition(column: 1, row: 0);

      Future<void> selectLargeChest(WidgetTester tester) async {
        await tester.tap(_objectTile(ObjectType.chest));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(
            ValueKey('variant-${multiCellVariantOf(ObjectType.chest).id}'),
          ),
        );
        await tester.pumpAndSettle();
      }

      testWidgets('when clicking a cell, then both parts are placed, and '
          'rotating via R changes nothing', (tester) async {
        await showEditor(tester);
        await createRoom(tester, 'Küche');
        await tester.tapAt(centerOf(tester, topLeft));
        await tester.tapAt(centerOf(tester, secondCell));
        await selectLargeChest(tester);

        await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
        await tester.tapAt(centerOf(tester, topLeft));
        await tester.pumpAndSettle();

        expect(controller.puzzle.cellAt(topLeft).objectPartIndex, 0);
        expect(controller.puzzle.cellAt(secondCell).objectPartIndex, 1);
        expect(
          controller.puzzle.cellAt(topLeft).objectOrientation,
          ObjectType.defaultOrientation,
        );
        expect(find.byIcon(Icons.rotate_right_rounded), findsNothing);
      });
    });

    group('when placing beds', () {
      testWidgets('then the palette shows a composed full-bed icon and '
          'clicking places both halves', (tester) async {
        await showEditor(tester);

        final bedTile = _objectTile(ObjectType.bed);
        expect(bedTile, findsOneWidget);
        for (final partIndex in [0, 1]) {
          expect(
            find.descendant(
              of: bedTile,
              matching: find.image(AssetImage(_bedPartAsset(partIndex))),
            ),
            findsOneWidget,
          );
        }

        await tester.tap(bedTile);
        await tester.pumpAndSettle();
        await tester.tapAt(centerOf(tester, topLeft));
        await tester.pumpAndSettle();

        expect(controller.puzzle.cellAt(topLeft).objectType, ObjectType.bed);
        expect(
          controller.puzzle
              .cellAt(const CellPosition(column: 0, row: 1))
              .objectType,
          ObjectType.bed,
        );
      });

      testWidgets('when dragging across cells with the bed tool, then only '
          'the initially clicked cell gets a bed', (tester) async {
        await showEditor(tester);
        await tester.tap(_objectTile(ObjectType.bed));
        await tester.pumpAndSettle();

        final gesture = await tester.startGesture(centerOf(tester, topLeft));
        await gesture.moveTo(
          centerOf(tester, const CellPosition(column: 1, row: 0)),
        );
        await gesture.moveTo(
          centerOf(tester, const CellPosition(column: 2, row: 0)),
        );
        await gesture.up();
        await tester.pumpAndSettle();

        expect(controller.puzzle.cellAt(topLeft).objectType, ObjectType.bed);
        expect(
          controller.puzzle
              .cellAt(const CellPosition(column: 1, row: 0))
              .objectType,
          isNull,
        );
        expect(
          controller.puzzle
              .cellAt(const CellPosition(column: 2, row: 0))
              .objectType,
          isNull,
        );
      });

      testWidgets('when rotated via the selection preview buttons, then '
          'selection preview, cursor preview, and placement use the active '
          'orientation', (tester) async {
        const anchor = CellPosition(column: 1, row: 1);
        const westFoot = CellPosition(column: 0, row: 1);
        await showEditor(tester);
        await tester.tap(_objectTile(ObjectType.bed));
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.rotate_right_rounded));
        await tester.pumpAndSettle();

        final badgePicture = tester.widget<ObjectPicture>(
          find.descendant(
            of: find.byType(EditorPreviewBadge),
            matching: find.byType(ObjectPicture),
          ),
        );
        expect(badgePicture.orientation, CardinalDirection.west);

        final hover = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await hover.addPointer(location: Offset.zero);
        addTearDown(hover.removePointer);
        await hover.moveTo(centerOf(tester, anchor));
        await tester.pumpAndSettle();

        final previewParts = tester
            .widgetList<ObjectPartPicture>(
              find.descendant(
                of: find.byType(PuzzleGridView),
                matching: find.byType(ObjectPartPicture),
              ),
            )
            .toList();
        expect(previewParts, hasLength(2));
        expect(
          previewParts.map((part) => (part.orientation, part.partIndex)),
          unorderedEquals([
            (CardinalDirection.west, 0),
            (CardinalDirection.west, 1),
          ]),
        );

        await tester.tapAt(centerOf(tester, anchor));
        await tester.pumpAndSettle();

        expect(
          controller.puzzle.cellAt(anchor),
          const Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.west,
            objectPartIndex: 0,
          ),
        );
        expect(
          controller.puzzle.cellAt(westFoot),
          const Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.west,
            objectPartIndex: 1,
          ),
        );

        await tester.tap(find.byIcon(Icons.rotate_left_rounded));
        await tester.pumpAndSettle();

        final backToSouth = tester.widget<ObjectPicture>(
          find.descendant(
            of: find.byType(EditorPreviewBadge),
            matching: find.byType(ObjectPicture),
          ),
        );
        expect(backToSouth.orientation, CardinalDirection.south);
      });

      testWidgets('when pressing R and Shift+R, then the bed rotates '
          'clockwise and counter-clockwise and places in all four '
          'orientations', (tester) async {
        const anchor = CellPosition(column: 1, row: 1);
        await showEditor(tester);
        await tester.tap(_objectTile(ObjectType.bed));
        await tester.pumpAndSettle();

        for (final (expectedOrientation, expectedFoot) in [
          (CardinalDirection.west, const CellPosition(column: 0, row: 1)),
          (CardinalDirection.north, const CellPosition(column: 1, row: 0)),
          (CardinalDirection.east, const CellPosition(column: 2, row: 1)),
          (CardinalDirection.south, const CellPosition(column: 1, row: 2)),
        ]) {
          await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
          await tester.pumpAndSettle();

          await tester.tapAt(centerOf(tester, anchor));
          await tester.pumpAndSettle();

          expect(
            controller.puzzle.cellAt(anchor),
            Cell(
              roomDefinitionId: 0,
              roomId: 0,
              objectType: ObjectType.bed,
              objectOrientation: expectedOrientation,
              objectPartIndex: 0,
            ),
          );
          expect(
            controller.puzzle.cellAt(expectedFoot),
            Cell(
              roomDefinitionId: 0,
              roomId: 0,
              objectType: ObjectType.bed,
              objectOrientation: expectedOrientation,
              objectPartIndex: 1,
            ),
          );
        }

        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.pumpAndSettle();

        final badgePicture = tester.widget<ObjectPicture>(
          find.descendant(
            of: find.byType(EditorPreviewBadge),
            matching: find.byType(ObjectPicture),
          ),
        );
        expect(badgePicture.orientation, CardinalDirection.east);
      });

      testWidgets('when switching tools and back, then the chosen orientation '
          'persists, and leaving and reopening the editor resets it to south', (
        tester,
      ) async {
        await showEditor(tester);
        await tester.tap(_objectTile(ObjectType.bed));
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(ListTile, 'Radierer'));
        await tester.pumpAndSettle();
        await tester.tap(_objectTile(ObjectType.bed));
        await tester.pumpAndSettle();

        final persistedPicture = tester.widget<ObjectPicture>(
          find.descendant(
            of: find.byType(EditorPreviewBadge),
            matching: find.byType(ObjectPicture),
          ),
        );
        expect(persistedPicture.orientation, CardinalDirection.west);

        // Leave and reopen the editor with a fresh controller and screen.
        controller = PuzzleEditorController(
          repository: repository,
          solver: solver.solve,
          skinPicker: createTestSkinPicker(),
          nameGenerator: CharacterNameGenerator(
            random: RandomStub(0),
            nameSource: const NameSourceFake(),
          ),
          puzzle: createTestPuzzle(id: '1', name: 'Villa'),
        );
        await tester.pumpWidget(
          MaterialApp(
            home: PuzzleEditorScreen(
              key: const ValueKey('reopened'),
              controller: controller,
              createReplayController: (puzzle, result) =>
                  SolverReplayController(puzzle: puzzle, result: result),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(_objectTile(ObjectType.bed));
        await tester.pumpAndSettle();

        final resetPicture = tester.widget<ObjectPicture>(
          find.descendant(
            of: find.byType(EditorPreviewBadge),
            matching: find.byType(ObjectPicture),
          ),
        );
        expect(resetPicture.orientation, CardinalDirection.south);
      });
    });

    group('when placing edge objects', () {
      Offset pointOnGrid(
        WidgetTester tester, {
        required double columnOffset,
        required double rowOffset,
      }) {
        final mapRect = mapRectOf(tester);
        final cellSize = mapRect.width / controller.puzzle.columnCount;
        return mapRect.topLeft +
            Offset(columnOffset * cellSize, rowOffset * cellSize);
      }

      testWidgets(
        'then the window appears in the palette, hovering near '
        'an outer area edge from outside shows a preview, and clicking places it',
        (tester) async {
          const topAreaEdge = CellEdge.horizontal(
            columnIndex: 0,
            nextRowIndex: 0,
          );
          await showEditor(tester);

          final windowTile = _objectTile(ObjectType.window);
          expect(windowTile, findsOneWidget);
          expect(
            find.descendant(
              of: windowTile,
              matching: find.image(AssetImage(_horizontalWindowAsset)),
            ),
            findsOneWidget,
          );

          await tester.tap(windowTile);
          await tester.pumpAndSettle();

          expect(find.byIcon(Icons.rotate_left_rounded), findsNothing);
          expect(find.byIcon(Icons.rotate_right_rounded), findsNothing);

          final outsideTopAreaEdge = pointOnGrid(
            tester,
            columnOffset: 0.5,
            rowOffset: -0.15,
          );
          final hover = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await hover.addPointer(location: Offset.zero);
          addTearDown(hover.removePointer);
          await hover.moveTo(outsideTopAreaEdge);
          await tester.pumpAndSettle();

          expect(
            find.descendant(
              of: find.descendant(
                of: find.byType(PuzzleGridView),
                matching: find.byWidgetPredicate(
                  (widget) => widget is Opacity && widget.opacity == 0.5,
                ),
              ),
              matching: find.image(AssetImage(_horizontalWindowAsset)),
            ),
            findsOneWidget,
          );

          await tester.tapAt(outsideTopAreaEdge);
          await tester.pumpAndSettle();

          expect(controller.puzzle.edgeObjects, {
            topAreaEdge: ObjectType.window,
          });
        },
      );

      testWidgets(
        'when dragging across multiple area edges with an edge object '
        'tool, then only the initially clicked area edge gets the edge object',
        (tester) async {
          const firstTopAreaEdge = CellEdge.horizontal(
            columnIndex: 0,
            nextRowIndex: 0,
          );
          await showEditor(tester);
          await tester.tap(_objectTile(ObjectType.window));
          await tester.pumpAndSettle();

          final gesture = await tester.startGesture(
            pointOnGrid(tester, columnOffset: 0.5, rowOffset: 0.05),
          );
          await gesture.moveTo(
            pointOnGrid(tester, columnOffset: 1.5, rowOffset: 0.05),
          );
          await gesture.moveTo(
            pointOnGrid(tester, columnOffset: 2.5, rowOffset: 0.05),
          );
          await gesture.up();
          await tester.pumpAndSettle();

          expect(controller.puzzle.edgeObjects, {
            firstTopAreaEdge: ObjectType.window,
          });
        },
      );

      testWidgets('when the eraser hovers and clicks an edge object edge, '
          'then it previews and erases only that edge object while leaving '
          'adjacent cell contents intact', (tester) async {
        const topAreaEdge = CellEdge.horizontal(
          columnIndex: 0,
          nextRowIndex: 0,
        );
        controller
          ..selectTool(ObjectTool(ObjectType.flower))
          ..applySelectedToolAt(topLeft)
          ..selectTool(ObjectTool(ObjectType.window))
          ..applySelectedToolAtEdge(topAreaEdge);
        final topLeftBefore = controller.puzzle.cellAt(topLeft);

        await showEditor(tester);
        await tester.tap(find.widgetWithText(ListTile, 'Radierer'));
        await tester.pumpAndSettle();

        final onTopAreaEdge = pointOnGrid(
          tester,
          columnOffset: 0.5,
          rowOffset: 0.05,
        );
        final hover = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await hover.addPointer(location: Offset.zero);
        addTearDown(hover.removePointer);
        await hover.moveTo(onTopAreaEdge);
        await tester.pumpAndSettle();

        final mapWindowFinder = find.descendant(
          of: find.byType(PuzzleGridView),
          matching: find.image(AssetImage(_horizontalWindowAsset)),
        );
        final halfOpacity = find.descendant(
          of: find.byType(PuzzleGridView),
          matching: find.byWidgetPredicate(
            (widget) => widget is Opacity && widget.opacity == 0.5,
          ),
        );
        expect(mapWindowFinder, findsOneWidget);
        expect(
          find.descendant(of: halfOpacity, matching: mapWindowFinder),
          findsOneWidget,
        );

        await tester.tapAt(onTopAreaEdge);
        await tester.pumpAndSettle();

        expect(controller.puzzle.edgeObjects, isEmpty);
        expect(controller.puzzle.cellAt(topLeft), topLeftBefore);
      });

      testWidgets('when the eraser hovers and clicks a cell interior next to a '
          'edge object, then cell layers erase until the room erase is '
          'blocked by the edge object', (tester) async {
        const topAreaEdge = CellEdge.horizontal(
          columnIndex: 0,
          nextRowIndex: 0,
        );
        controller
          ..selectTool(ObjectTool(ObjectType.flower))
          ..applySelectedToolAt(topLeft)
          ..selectTool(ObjectTool(ObjectType.window))
          ..applySelectedToolAtEdge(topAreaEdge);

        await showEditor(tester);
        await tester.tap(find.widgetWithText(ListTile, 'Radierer'));
        await tester.pumpAndSettle();

        final cellCenter = centerOf(tester, topLeft);
        await tester.tapAt(cellCenter);
        await tester.pumpAndSettle();
        expect(controller.puzzle.cellAt(topLeft).objectType, isNull);
        expect(controller.puzzle.cellAt(topLeft).roomDefinitionId, 0);

        final hover = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await hover.addPointer(location: Offset.zero);
        addTearDown(hover.removePointer);
        await hover.moveTo(cellCenter);
        await tester.pumpAndSettle();

        expect(
          tester
              .widget<PuzzleGridView>(find.byType(PuzzleGridView))
              .cursorPreview,
          CursorPreview.none,
        );

        await tester.tapAt(cellCenter);
        await tester.pumpAndSettle();
        expect(controller.puzzle.cellAt(topLeft).roomDefinitionId, 0);
        expect(controller.puzzle.edgeObjects, {topAreaEdge: ObjectType.window});
      });

      testWidgets(
        'when painting a room would join two rooms across an area edge '
        'with an edge object, then no preview is shown and clicking does '
        'nothing',
        (tester) async {
          const innerAreaEdge = CellEdge.vertical(
            nextColumnIndex: 1,
            rowIndex: 0,
          );
          controller
            ..createRoomDefinition(name: 'Flur', texture: RoomTexture('sand'))
            ..applySelectedToolAt(topLeft)
            ..selectTool(ObjectTool(ObjectType.window))
            ..applySelectedToolAtEdge(innerAreaEdge)
            ..selectTool(const RoomTool(0));

          await showEditor(tester);

          final cellCenter = centerOf(tester, topLeft);
          final hover = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await hover.addPointer(location: Offset.zero);
          addTearDown(hover.removePointer);
          await hover.moveTo(cellCenter);
          await tester.pumpAndSettle();

          expect(
            tester
                .widget<PuzzleGridView>(find.byType(PuzzleGridView))
                .cursorPreview,
            CursorPreview.none,
          );

          await tester.tapAt(cellCenter);
          await tester.pumpAndSettle();
          expect(controller.puzzle.cellAt(topLeft).roomDefinitionId, 1);
          expect(controller.puzzle.edgeObjects, {
            innerAreaEdge: ObjectType.window,
          });
        },
      );
    });

    testWidgets(
      'then the persons and clues section appears above room definitions and '
      'objects in the tool panel',
      (tester) async {
        await showEditor(tester);

        final castTop = tester.getTopLeft(find.byType(EditorCastTools)).dy;
        final roomsTop = tester
            .getTopLeft(find.byType(EditorRoomDefinitionTools))
            .dy;
        final objectsTop = tester
            .getTopLeft(find.byType(EditorObjectTypeTools))
            .dy;

        expect(castTop, lessThan(roomsTop));
        expect(castTop, lessThan(objectsTop));
      },
    );

    testWidgets(
      'when a person tile is tapped, then the selected tool stays unchanged '
      'and clicking the grid does not place the person',
      (tester) async {
        await showEditor(tester);
        final initialTool = controller.selectedTool;
        final firstCharacter = controller.puzzle.characters.first;

        await tester.tap(find.text('${firstCharacter.name} (Er)'));
        await tester.pumpAndSettle();
        await tester.tapAt(centerOf(tester, topLeft));
        await tester.pumpAndSettle();

        expect(controller.selectedTool, initialTool);
        expect(controller.puzzle.cellAt(topLeft).draftCharacterId, isNull);
        expect(
          find.descendant(
            of: find.byType(PuzzleGridView),
            matching: find.text(firstCharacter.initial),
          ),
          findsNothing,
        );
      },
    );

    group('condition diagnostics', () {
      const areaEdgeCondition = AtAreaEdgeCondition(
        isUnique: false,
        isNegated: false,
      );
      const areaCornerCondition = InAreaCornerCondition(
        isUnique: false,
        isNegated: false,
      );

      Finder tileFor(Character character) => find.ancestor(
        of: find.textContaining(character.name),
        matching: find.byType(CharacterListTile),
      );

      testWidgets(
        'given conflicting conditions, then affected person tiles show the '
        'conflict indicator without changing tile height and opening their '
        'clue dialog highlights the conflicting row',
        (tester) async {
          final [first, second, ..._] = controller.puzzle.characters;
          controller.changeClue(
            first.id,
            const Clue([areaEdgeCondition, areaCornerCondition]),
          );
          solver.result = SolverResult(
            status: SolverStatus.none,
            solutions: const [],
            steps: const [],
            conflictingConditions: {
              ConditionReference(characterId: first.id, conditionIndex: 1),
            },
          );
          await showEditor(tester);

          expect(
            find.descendant(
              of: tileFor(first),
              matching: find.byTooltip('Widerspruch'),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: tileFor(second),
              matching: find.byTooltip('Widerspruch'),
            ),
            findsNothing,
          );

          final heightWithIndicator = tester.getSize(tileFor(first)).height;
          await tester.tap(find.text('Vorschau'));
          await tester.pumpAndSettle();
          expect(tester.getSize(tileFor(first)).height, heightWithIndicator);

          await tester.tap(find.text('Vorschau'));
          await tester.pumpAndSettle();
          await tester.tap(
            find.descendant(
              of: tileFor(first),
              matching: find.byType(TextButton),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            find.descendant(
              of: find.byType(ClueDialog),
              matching: find.text('Widerspruch'),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: find.byType(ClueDialog),
              matching: find.text('Redundant'),
            ),
            findsNothing,
          );
        },
      );

      testWidgets(
        'given redundant conditions on a valid puzzle, then affected person '
        'tiles show the redundancy indicator without changing tile height and '
        'opening their clue dialog highlights the redundant row',
        (tester) async {
          final [first, second, ..._] = controller.puzzle.characters;
          controller.changeClue(first.id, const Clue([areaEdgeCondition]));
          solver.result = SolverResult(
            status: SolverStatus.unique,
            solutions: [
              Solution({
                for (final (index, character)
                    in controller.puzzle.characters.indexed)
                  character.id: CellPosition(column: index, row: index),
              }),
            ],
            steps: const [],
            redundantConditions: {
              ConditionReference(characterId: first.id, conditionIndex: 0),
            },
          );
          await showEditor(tester);

          expect(
            find.descendant(
              of: tileFor(first),
              matching: find.byTooltip('Redundant'),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: tileFor(second),
              matching: find.byTooltip('Redundant'),
            ),
            findsNothing,
          );

          final heightWithIndicator = tester.getSize(tileFor(first)).height;
          await tester.tap(find.text('Vorschau'));
          await tester.pumpAndSettle();
          expect(tester.getSize(tileFor(first)).height, heightWithIndicator);

          await tester.tap(find.text('Vorschau'));
          await tester.pumpAndSettle();
          await tester.tap(
            find.descendant(
              of: tileFor(first),
              matching: find.byType(TextButton),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            find.descendant(
              of: find.byType(ClueDialog),
              matching: find.text('Redundant'),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: find.byType(ClueDialog),
              matching: find.text('Widerspruch'),
            ),
            findsNothing,
          );
        },
      );

      testWidgets(
        'when a person overlay is toggled off, then their indicator stays '
        'visible, and when Vorschau is disabled or recomputing, then '
        'indicators are hidden',
        (tester) async {
          final [first, ..._] = controller.puzzle.characters;
          final conflictResult = SolverResult(
            status: SolverStatus.none,
            solutions: const [],
            steps: const [],
            conflictingConditions: {
              ConditionReference(characterId: first.id, conditionIndex: 0),
            },
          );
          solver.result = conflictResult;
          await showEditor(tester);

          expect(find.byTooltip('Widerspruch'), findsOneWidget);

          await tester.tap(find.text('${first.name} (Er)'));
          await tester.pumpAndSettle();
          expect(
            controller.solutionPreview.isCharacterVisible(first.id),
            isFalse,
          );
          expect(find.byTooltip('Widerspruch'), findsOneWidget);

          await tester.tap(find.text('Vorschau'));
          await tester.pumpAndSettle();
          expect(controller.solutionPreview.enabled, isFalse);
          expect(find.byTooltip('Widerspruch'), findsNothing);

          final pending = solver.pendingResult = Completer();
          await tester.tap(find.text('Vorschau'));
          await tester.pump();
          expect(controller.solutionPreview.computing, isTrue);
          expect(find.byTooltip('Widerspruch'), findsNothing);

          pending.complete(conflictResult);
          await tester.pumpAndSettle();
          expect(find.byTooltip('Widerspruch'), findsOneWidget);
        },
      );
    });

    group('when leaving the editor', () {
      Future<void> showEditorOverMenu(WidgetTester tester) async {
        tester.view
          ..physicalSize = const Size(1200, 3600)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          RoomTextureCatalogScope(
            textures: _textures,
            child: SkinCatalogScope(
              skins: skins,
              child: MaterialApp(
                home: Builder(
                  builder: (context) => Scaffold(
                    body: TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => PuzzleEditorScreen(
                            controller: controller,
                            createReplayController: (puzzle, result) =>
                                SolverReplayController(
                                  puzzle: puzzle,
                                  result: result,
                                ),
                          ),
                        ),
                      ),
                      child: const Text('Menü'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Menü'));
        await tester.pumpAndSettle();
      }

      testWidgets(
        'given no unsaved changes, then back pops without prompting',
        (tester) async {
          await showEditorOverMenu(tester);

          await tester.tap(find.byType(BackButton));
          await tester.pumpAndSettle();

          expect(find.byType(AlertDialog), findsNothing);
          expect(find.byType(PuzzleEditorScreen), findsNothing);
          expect(find.text('Menü'), findsOneWidget);
        },
      );

      testWidgets(
        'given unsaved changes, when back is tapped and Verwerfen is chosen, '
        'then it pops without saving',
        (tester) async {
          await showEditorOverMenu(tester);
          controller.selectTool(ObjectTool(ObjectType.flower));
          controller.applySelectedToolAt(topLeft);
          await tester.pumpAndSettle();

          await tester.tap(find.byType(BackButton));
          await tester.pumpAndSettle();

          expect(find.byType(AlertDialog), findsOneWidget);
          expect(find.byType(PuzzleEditorScreen), findsOneWidget);

          await tester.tap(
            find.descendant(
              of: find.byType(AlertDialog),
              matching: find.text('Verwerfen'),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(PuzzleEditorScreen), findsNothing);
          expect(find.text('Menü'), findsOneWidget);
          expect(repository.puzzlesById, isEmpty);
        },
      );

      testWidgets(
        'given unsaved changes, when Speichern is chosen, then it saves and '
        'pops',
        (tester) async {
          await showEditorOverMenu(tester);
          controller.selectTool(ObjectTool(ObjectType.flower));
          controller.applySelectedToolAt(topLeft);
          await tester.pumpAndSettle();

          await tester.tap(find.byType(BackButton));
          await tester.pumpAndSettle();

          await tester.tap(
            find.descendant(
              of: find.byType(AlertDialog),
              matching: find.text('Speichern'),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(PuzzleEditorScreen), findsNothing);
          expect(find.text('Menü'), findsOneWidget);
          expect(repository.puzzlesById['1'], controller.puzzle);
        },
      );

      testWidgets(
        'given unsaved changes, when Abbrechen is chosen, then it stays in '
        'the editor without saving',
        (tester) async {
          await showEditorOverMenu(tester);
          controller.selectTool(ObjectTool(ObjectType.flower));
          controller.applySelectedToolAt(topLeft);
          await tester.pumpAndSettle();

          await tester.tap(find.byType(BackButton));
          await tester.pumpAndSettle();

          await tester.tap(
            find.descendant(
              of: find.byType(AlertDialog),
              matching: find.text('Abbrechen'),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(AlertDialog), findsNothing);
          expect(find.byType(PuzzleEditorScreen), findsOneWidget);
          expect(repository.puzzlesById, isEmpty);
        },
      );

      testWidgets(
        'given unsaved changes, when the dialog is dismissed, then it stays '
        'in the editor without saving',
        (tester) async {
          await showEditorOverMenu(tester);
          controller.selectTool(ObjectTool(ObjectType.flower));
          controller.applySelectedToolAt(topLeft);
          await tester.pumpAndSettle();

          await tester.tap(find.byType(BackButton));
          await tester.pumpAndSettle();

          await tester.tapAt(const Offset(10, 10));
          await tester.pumpAndSettle();

          expect(find.byType(AlertDialog), findsNothing);
          expect(find.byType(PuzzleEditorScreen), findsOneWidget);
          expect(repository.puzzlesById, isEmpty);
        },
      );

      testWidgets(
        'given unsaved changes, when system back is invoked, then the '
        'confirmation dialog is shown',
        (tester) async {
          await showEditorOverMenu(tester);
          controller.selectTool(ObjectTool(ObjectType.flower));
          controller.applySelectedToolAt(topLeft);
          await tester.pumpAndSettle();

          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();

          expect(find.byType(AlertDialog), findsOneWidget);
          expect(find.byType(PuzzleEditorScreen), findsOneWidget);
        },
      );

      testWidgets(
        'given edits were saved, when back is tapped, then it pops without '
        'prompting',
        (tester) async {
          await showEditorOverMenu(tester);
          controller.selectTool(ObjectTool(ObjectType.flower));
          controller.applySelectedToolAt(topLeft);
          await tester.pumpAndSettle();

          await tester.tap(find.text('Speichern'));
          await tester.pumpAndSettle();

          await tester.tap(find.byType(BackButton));
          await tester.pumpAndSettle();

          expect(find.byType(AlertDialog), findsNothing);
          expect(find.byType(PuzzleEditorScreen), findsNothing);
          expect(find.text('Menü'), findsOneWidget);
        },
      );
    });
  });
}
