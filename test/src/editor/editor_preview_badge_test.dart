import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/editor/index.dart';
import 'package:murdoku_maker/src/map/index.dart';

import '../create_test_puzzle.dart';
import '../domain/name_source_fake.dart';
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
        nameGenerator: CharacterNameGenerator(
          random: RandomStub(0),
          nameSource: const NameSourceFake(),
        ),
        puzzle: createTestPuzzle(id: '1', name: 'Villa'),
      );
    });

    Future<void> showBadge(WidgetTester tester) =>
        showPreviewBadge(tester, EditorPreviewBadge(controller: controller));

    testWidgets('given the selected area, then its name and texture are '
        'shown', (tester) async {
      await showBadge(tester);

      expect(find.text('Raum'), findsOneWidget);
      expect(find.byType(AreaTextureSwatch), findsOneWidget);
    });

    testWidgets('given the selected object, then its noun and picture are '
        'shown', (tester) async {
      controller.selectTool(const ObjectTool(ObjectType.plant));
      await showBadge(tester);

      expect(find.text('Pflanze'), findsOneWidget);
      expect(find.byType(ObjectPicture), findsOneWidget);
    });

    testWidgets('given the selected person, then the formatted name and '
        'avatar are shown', (tester) async {
      controller.selectTool(const CharacterTool(0));
      await showBadge(tester);

      expect(find.text('Anton (Er)'), findsOneWidget);
      expect(find.byType(AvatarPicture), findsOneWidget);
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
      expect(find.text('Raum'), findsOneWidget);

      controller.selectTool(const EraserTool());
      await tester.pump();

      expect(find.text('Radierer'), findsOneWidget);
      expect(find.text('Raum'), findsNothing);
    });

    testWidgets('when the selected person is re-rolled, then the new name '
        'is shown', (tester) async {
      controller.selectTool(const CharacterTool(0));
      await showBadge(tester);
      expect(find.text('Anton (Er)'), findsOneWidget);

      controller.rerollCharacter(0);
      await tester.pump();

      expect(find.text('Anton (Er)'), findsNothing);
      expect(find.text('Anna (Sie)'), findsOneWidget);
    });

    testWidgets('when a new area is created, then its name is shown', (
      tester,
    ) async {
      await showBadge(tester);

      controller.createAreaDefinition(
        name: 'Küche',
        texture: AreaTexture.waterStill,
      );
      await tester.pump();

      expect(find.text('Küche'), findsOneWidget);
      expect(find.text('Raum'), findsNothing);
    });

    testWidgets('given the selected area is deleted, then the eraser is '
        'shown', (tester) async {
      controller.createAreaDefinition(
        name: 'Küche',
        texture: AreaTexture.waterStill,
      );
      await showBadge(tester);
      expect(find.text('Küche'), findsOneWidget);

      controller.deleteAreaDefinition(1);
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
        const ObjectTool(ObjectType.bed, orientation: CardinalDirection.west),
      );
      await showPreviewBadge(
        tester,
        EditorPreviewBadge(
          controller: controller,
          onRotateCounterClockwise: () => counterClockwiseTaps += 1,
          onRotateClockwise: () => clockwiseTaps += 1,
        ),
      );

      expect(find.text('Bett'), findsOneWidget);
      expect(find.bySemanticsLabel('Ausgewählt: Bett'), findsOneWidget);
      final picture = tester.widget<ObjectPicture>(find.byType(ObjectPicture));
      expect(picture.orientation, CardinalDirection.west);
      final loaders = tester
          .widgetList<SvgPicture>(find.byType(SvgPicture))
          .map((svg) => svg.bytesLoader);
      expect(
        loaders,
        unorderedEquals([
          const SvgAssetLoader('assets/objects/bed/east_0.svg'),
          const SvgAssetLoader('assets/objects/bed/east_1.svg'),
        ]),
      );

      await tester.tap(find.byIcon(Icons.rotate_left_rounded));
      await tester.tap(find.byIcon(Icons.rotate_right_rounded));
      await tester.pump();

      expect(counterClockwiseTaps, 1);
      expect(clockwiseTaps, 1);
    });

    for (final (label, tool) in [
      ('an area', const AreaTool(0)),
      ('a single-cell object', const ObjectTool(ObjectType.plant)),
      ('a window', const ObjectTool(ObjectType.window)),
      ('a door', const ObjectTool(ObjectType.door)),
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

    for (final (objectType, expectedLabel, expectedAsset) in [
      (ObjectType.window, 'Fenster', 'assets/objects/window.svg'),
      (ObjectType.door, 'Tür', 'assets/objects/door.svg'),
    ]) {
      testWidgets('given ${objectType.name}, then its noun and horizontal SVG '
          'are shown without rotation', (tester) async {
        controller.selectTool(ObjectTool(objectType));
        await showBadge(tester);

        expect(find.text(expectedLabel), findsOneWidget);
        expect(
          find.bySemanticsLabel('Ausgewählt: $expectedLabel'),
          findsOneWidget,
        );
        final svg = tester.widget<SvgPicture>(find.byType(SvgPicture));
        expect(svg.bytesLoader, SvgAssetLoader(expectedAsset));
        expect(find.byType(RotatedBox), findsNothing);
      });
    }
  });
}
