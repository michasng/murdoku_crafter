import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/editor/index.dart';
import 'package:murdoku_crafter/src/internal/object_asset_path.dart';
import 'package:murdoku_crafter/src/internal/object_part_asset_path.dart';
import 'package:murdoku_crafter/src/map/index.dart';

import '../create_test_puzzle.dart';
import '../create_test_skin_picker.dart';
import '../domain/name_source_fake.dart';
import '../multi_cell_variant_of.dart';
import '../persistence/puzzle_repository_fake.dart';
import '../random_stub.dart';
import '../show_preview_badge.dart';
import '../solver/puzzle_solver_stub.dart';

void main() {
  group('EditorPreviewBadge', () {
    late PuzzleEditorController controller;

    setUp(() {
      controller = PuzzleEditorController(
        repository: PuzzleRepositoryFake(),
        solver: PuzzleSolverStub().solve,
        skinPicker: createTestSkinPicker(),
        nameGenerator: CharacterNameGenerator(
          random: RandomStub(0),
          nameSource: const NameSourceFake(),
        ),
        puzzle: createTestPuzzle(id: '1', name: 'Villa'),
      );
    });

    Future<void> showBadge(WidgetTester tester) =>
        showPreviewBadge(tester, EditorPreviewBadge(controller: controller));

    testWidgets('given the selected room, then its name and texture are '
        'shown', (tester) async {
      await showBadge(tester);

      expect(find.text('Wald'), findsOneWidget);
      expect(find.byType(RoomTextureSwatch), findsOneWidget);
    });

    testWidgets('given the selected object, then its noun and picture are '
        'shown', (tester) async {
      controller.selectTool(ObjectTool(ObjectType.craftingTable));
      await showBadge(tester);

      expect(find.text(ObjectType.craftingTable.germanNoun), findsOneWidget);
      expect(find.byType(ObjectPicture), findsOneWidget);
    });

    testWidgets('given the selected person, then the formatted name and '
        'skin are shown', (tester) async {
      controller.selectTool(const CharacterTool(0));
      await showBadge(tester);

      expect(find.text('Anton (Er)'), findsOneWidget);
      expect(find.byType(SkinPicture), findsOneWidget);
    });

    testWidgets('given the selected eraser, then its name and icon are '
        'shown', (tester) async {
      controller.selectTool(const EraserTool());
      await showBadge(tester);

      expect(find.text('Radierer'), findsOneWidget);
      expect(find.byIcon(Icons.auto_fix_normal), findsOneWidget);
    });

    testWidgets('when the selection changes, then the badge shows the newly '
        'selected tool', (tester) async {
      await showBadge(tester);
      expect(find.text('Wald'), findsOneWidget);

      controller.selectTool(const EraserTool());
      await tester.pump();

      expect(find.text('Radierer'), findsOneWidget);
      expect(find.text('Wald'), findsNothing);
    });

    testWidgets('when the selected person is re-rolled, then the new name '
        'is shown', (tester) async {
      controller.selectTool(const CharacterTool(0));
      await showBadge(tester);
      expect(find.text('Anton (Er)'), findsOneWidget);

      controller.changeCharacter(
        controller.rerolledCharacter(controller.puzzle.characters.first),
      );
      await tester.pump();

      expect(find.text('Anton (Er)'), findsNothing);
      expect(find.text('Anna (Sie)'), findsOneWidget);
    });

    testWidgets('when a new room is created, then its name is shown', (
      tester,
    ) async {
      await showBadge(tester);

      controller.createRoomDefinition(
        name: 'Küche',
        texture: RoomTexture('wasser'),
      );
      await tester.pump();

      expect(find.text('Küche'), findsOneWidget);
      expect(find.text('Wald'), findsNothing);
    });

    testWidgets('given the selected room is deleted, then the eraser is '
        'shown', (tester) async {
      controller.createRoomDefinition(
        name: 'Küche',
        texture: RoomTexture('wasser'),
      );
      await showBadge(tester);
      expect(find.text('Küche'), findsOneWidget);

      controller.deleteRoomDefinition(1);
      await tester.pump();

      expect(find.text('Radierer'), findsOneWidget);
      expect(find.text('Küche'), findsNothing);
    });

    testWidgets('then the selection is announced as "Ausgewählt: <name>"', (
      tester,
    ) async {
      controller.selectTool(const CharacterTool(0));
      await showBadge(tester);

      expect(find.bySemanticsLabel('Ausgewählt: Anton (Er)'), findsOneWidget);
      expect(find.bySemanticsLabel('Anton (Er)'), findsNothing);
    });

    testWidgets('when the selection changes, then only the new selection is '
        'announced', (tester) async {
      await showBadge(tester);

      controller.selectTool(const EraserTool());
      await tester.pump();

      expect(find.bySemanticsLabel(RegExp('Ausgewählt: .*')), findsOneWidget);
      expect(find.bySemanticsLabel('Ausgewählt: Radierer'), findsOneWidget);
      expect(find.bySemanticsLabel('Ausgewählt: Raum'), findsNothing);
    });

    testWidgets('when the badge is tapped, then the tap reaches the widget '
        'beneath', (tester) async {
      var tapsBeneath = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Stack(
            children: [
              Positioned.fill(
                child: TextButton(
                  onPressed: () => tapsBeneath += 1,
                  child: const Text('Darunter'),
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: EditorPreviewBadge(controller: controller),
              ),
            ],
          ),
        ),
      );

      await tester.tapAt(tester.getCenter(find.byType(EditorPreviewBadge)));
      await tester.pump();

      expect(tapsBeneath, 1);
    });

    testWidgets('given a multi-cell object, then the composed object in its '
        'current orientation and both rotation buttons are shown', (
      tester,
    ) async {
      var counterClockwiseTaps = 0;
      var clockwiseTaps = 0;
      controller.selectTool(
        ObjectTool(ObjectType.bed, orientation: CardinalDirection.west),
      );
      await showPreviewBadge(
        tester,
        EditorPreviewBadge(
          controller: controller,
          onRotateCounterClockwise: () => counterClockwiseTaps += 1,
          onRotateClockwise: () => clockwiseTaps += 1,
        ),
      );

      expect(find.text(ObjectType.bed.germanNoun), findsOneWidget);
      expect(
        find.bySemanticsLabel('Ausgewählt: ${ObjectType.bed.germanNoun}'),
        findsOneWidget,
      );
      final picture = tester.widget<ObjectPicture>(find.byType(ObjectPicture));
      expect(picture.orientation, CardinalDirection.west);
      for (final partIndex in [0, 1]) {
        expect(
          find.image(
            AssetImage(
              objectPartAssetPath(
                ObjectType.bed,
                ObjectType.bed.defaultVariant,
                CardinalDirection.west,
                partIndex,
              ),
            ),
          ),
          findsOneWidget,
        );
      }

      await tester.tap(find.byIcon(Icons.rotate_left_rounded));
      await tester.tap(find.byIcon(Icons.rotate_right_rounded));
      await tester.pump();

      expect(counterClockwiseTaps, 1);
      expect(clockwiseTaps, 1);
    });

    testWidgets('given a large chest, then it is composed from its parts '
        'without rotation buttons', (tester) async {
      controller.selectTool(
        ObjectTool(
          ObjectType.chest,
          variant: multiCellVariantOf(ObjectType.chest),
        ),
      );
      await showPreviewBadge(
        tester,
        EditorPreviewBadge(
          controller: controller,
          onRotateCounterClockwise: () {},
          onRotateClockwise: () {},
        ),
      );

      for (final partIndex in [0, 1]) {
        expect(
          find.image(
            AssetImage(
              objectPartAssetPath(
                ObjectType.chest,
                multiCellVariantOf(ObjectType.chest),
                ObjectType.defaultOrientation,
                partIndex,
              ),
            ),
          ),
          findsOneWidget,
        );
      }
      expect(find.byIcon(Icons.rotate_left_rounded), findsNothing);
      expect(find.byIcon(Icons.rotate_right_rounded), findsNothing);
    });

    for (final (label, tool) in [
      ('a room', const RoomTool(0)),
      ('a single-cell object', ObjectTool(ObjectType.craftingTable)),
      ('a window', ObjectTool(ObjectType.window)),
      ('a person', const CharacterTool(0)),
      ('the eraser', const EraserTool()),
    ]) {
      testWidgets('given $label, then no rotation buttons are shown', (
        tester,
      ) async {
        controller.selectTool(tool);
        await showPreviewBadge(
          tester,
          EditorPreviewBadge(
            controller: controller,
            onRotateCounterClockwise: () {},
            onRotateClockwise: () {},
          ),
        );

        expect(find.byIcon(Icons.rotate_left_rounded), findsNothing);
        expect(find.byIcon(Icons.rotate_right_rounded), findsNothing);
      });
    }

    testWidgets('given window, then its noun and horizontal picture are shown '
        'without rotation', (tester) async {
      controller.selectTool(ObjectTool(ObjectType.window));
      await showBadge(tester);

      expect(find.text(ObjectType.window.germanNoun), findsOneWidget);
      expect(
        find.bySemanticsLabel('Ausgewählt: ${ObjectType.window.germanNoun}'),
        findsOneWidget,
      );
      expect(
        find.image(
          AssetImage(objectAssetPath(ObjectType.window.defaultVariant)),
        ),
        findsOneWidget,
      );
      expect(find.byType(RotatedBox), findsNothing);
    });
  });
}
