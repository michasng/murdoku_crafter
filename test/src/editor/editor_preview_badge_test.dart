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
        texture: AreaTexture.water,
      );
      await tester.pump();

      expect(find.text('Küche'), findsOneWidget);
      expect(find.text('Raum'), findsNothing);
    });

    testWidgets('given the selected area is deleted, then the eraser is '
        'shown', (tester) async {
      controller.createAreaDefinition(
        name: 'Küche',
        texture: AreaTexture.water,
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
  });
}
