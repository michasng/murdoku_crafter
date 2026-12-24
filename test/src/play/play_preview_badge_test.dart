import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/grid/index.dart';
import 'package:murdoku_crafter/src/play/index.dart';

import '../show_preview_badge.dart';
import '../solver/build_test_puzzle.dart';

final _puzzle = buildTestPuzzle(
  roomRows: ['aaaa', 'aaaa', 'aaaa', 'aaaa'],
  characters: [anton(inRowClue(1)), bianka(), otto],
);

void main() {
  group('PlayPreviewBadge', () {
    late PlaySessionController controller;

    setUp(() => controller = PlaySessionController(puzzle: _puzzle));

    Future<void> showBadge(WidgetTester tester) =>
        showPreviewBadge(tester, PlayPreviewBadge(controller: controller));

    testWidgets('given the selected person, then the name and skin are '
        'shown', (tester) async {
      await showBadge(tester);

      expect(find.text('Anton'), findsOneWidget);
      expect(find.byType(SkinPicture), findsOneWidget);
    });

    testWidgets('given the exclusion tool, then its name and icon are shown', (
      tester,
    ) async {
      controller.selectTool(const ExclusionTool());
      await showBadge(tester);

      expect(find.text('Ausschließen'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
    });

    testWidgets('given the eraser, then its name and icon are shown', (
      tester,
    ) async {
      controller.selectTool(const PlayEraserTool());
      await showBadge(tester);

      expect(find.text('Radierer'), findsOneWidget);
      expect(find.byIcon(Icons.auto_fix_normal), findsOneWidget);
    });

    testWidgets('when the selection changes, then the badge shows the newly '
        'selected tool', (tester) async {
      await showBadge(tester);
      expect(find.text('Anton'), findsOneWidget);

      controller.selectTool(const PlayCharacterTool(1));
      await tester.pump();

      expect(find.text('Bianka (Sie)'), findsOneWidget);
      expect(find.text('Anton'), findsNothing);
    });

    testWidgets('then the selection is announced as "Ausgewählt: <name>"', (
      tester,
    ) async {
      controller.selectTool(const PlayCharacterTool(1));
      await showBadge(tester);

      expect(find.bySemanticsLabel('Ausgewählt: Bianka (Sie)'), findsOneWidget);
      expect(find.bySemanticsLabel('Bianka (Sie)'), findsNothing);
    });

    testWidgets('when the selection changes, then only the new selection is '
        'announced', (tester) async {
      await showBadge(tester);

      controller.selectTool(const PlayEraserTool());
      await tester.pump();

      expect(find.bySemanticsLabel(RegExp('Ausgewählt: .*')), findsOneWidget);
      expect(find.bySemanticsLabel('Ausgewählt: Radierer'), findsOneWidget);
      expect(find.bySemanticsLabel('Ausgewählt: Anton'), findsNothing);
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
                child: PlayPreviewBadge(controller: controller),
              ),
            ],
          ),
        ),
      );

      await tester.tapAt(tester.getCenter(find.byType(PlayPreviewBadge)));
      await tester.pump();

      expect(tapsBeneath, 1);
    });
  });
}
