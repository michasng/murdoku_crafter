import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/menu/index.dart';

void main() {
  group('GroupCard', () {
    late int openCount;
    late List<GroupAction> selectedActions;

    setUp(() {
      openCount = 0;
      selectedActions = [];
    });

    Future<void> showCard(
      WidgetTester tester, {
      PuzzleGroup group = const PuzzleGroup(id: 'g1', name: 'Krimis'),
      int puzzleCount = 0,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReorderableListView(
              onReorderItem: (_, _) {},
              children: [
                GroupCard(
                  key: ValueKey(group.id),
                  group: group,
                  puzzleCount: puzzleCount,
                  index: 0,
                  onOpen: () => openCount++,
                  onActionSelected: selectedActions.add,
                ),
              ],
            ),
          ),
        ),
      );
    }

    Future<void> openMenu(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Weitere Aktionen'));
      await tester.pumpAndSettle();
    }

    for (final count in [0, 1, 3]) {
      testWidgets('displays group name and $count Rätsel subtitle', (
        tester,
      ) async {
        await showCard(tester, puzzleCount: count);

        expect(find.text('Krimis'), findsOneWidget);
        expect(find.text('$count Rätsel'), findsOneWidget);
      });
    }

    testWidgets(
      'places drag handle on the left and overflow menu on the right',
      (tester) async {
        await showCard(tester);

        final dragHandleLeft = tester
            .getTopLeft(find.byIcon(Icons.drag_handle))
            .dx;
        final titleLeft = tester.getTopLeft(find.text('Krimis')).dx;
        final menuLeft = tester
            .getTopLeft(find.byTooltip('Weitere Aktionen'))
            .dx;

        expect(dragHandleLeft, lessThan(titleLeft));
        expect(titleLeft, lessThan(menuLeft));
      },
    );

    testWidgets('calls onOpen when tapped', (tester) async {
      await showCard(tester);

      await tester.tap(find.text('Krimis'));

      expect(openCount, 1);
    });

    group('when the overflow menu is opened', () {
      testWidgets('triggers rename when Umbenennen is tapped', (tester) async {
        await showCard(tester);
        await openMenu(tester);

        await tester.tap(find.text('Umbenennen'));
        await tester.pumpAndSettle();

        expect(selectedActions, [GroupAction.rename]);
      });

      group('given an empty group', () {
        testWidgets('enables Löschen and triggers delete when tapped', (
          tester,
        ) async {
          await showCard(tester, puzzleCount: 0);
          await openMenu(tester);

          await tester.tap(find.text('Löschen'));
          await tester.pumpAndSettle();

          expect(selectedActions, [GroupAction.delete]);
        });
      });

      group('given a non-empty group', () {
        testWidgets('disables Löschen with an explanation tooltip', (
          tester,
        ) async {
          await showCard(tester, puzzleCount: 2);
          await openMenu(tester);

          final deleteItem = tester.widget<PopupMenuItem<GroupAction>>(
            find.ancestor(
              of: find.text('Löschen'),
              matching: find.byType(PopupMenuItem<GroupAction>),
            ),
          );
          expect(deleteItem.enabled, isFalse);
          expect(
            find.byTooltip('Nur leere Gruppen können gelöscht werden'),
            findsOneWidget,
          );
        });
      });
    });
  });
}
