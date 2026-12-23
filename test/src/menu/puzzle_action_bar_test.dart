import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/menu/index.dart';

void main() {
  group('PuzzleActionBar', () {
    late List<PuzzleAction> selectedActions;

    setUp(() {
      selectedActions = [];
    });

    Future<void> showBar(
      WidgetTester tester, {
      bool valid = true,
      bool movable = false,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PuzzleActionBar(
              valid: valid,
              movable: movable,
              onSelected: selectedActions.add,
            ),
          ),
        ),
      );
    }

    Future<void> openMenu(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Weitere Aktionen'));
      await tester.pumpAndSettle();
    }

    group('given a valid puzzle', () {
      testWidgets('triggers play when Spielen is tapped', (tester) async {
        await showBar(tester, valid: true);

        await tester.tap(find.text('Spielen'));

        expect(selectedActions, [PuzzleAction.play]);
      });
    });

    group('given an invalid puzzle', () {
      testWidgets('disables Spielen', (tester) async {
        await showBar(tester, valid: false);

        final playButton = tester.widget<ButtonStyleButton>(
          find.ancestor(
            of: find.text('Spielen'),
            matching: find.bySubtype<ButtonStyleButton>(),
          ),
        );
        expect(playButton.enabled, isFalse);
      });
    });

    testWidgets('triggers edit when Bearbeiten is tapped', (tester) async {
      await showBar(tester);

      await tester.tap(find.text('Bearbeiten'));

      expect(selectedActions, [PuzzleAction.edit]);
    });

    group('when the overflow menu is opened', () {
      for (final (label, expectedAction) in [
        ('Einstellungen', PuzzleAction.settings),
        ('Kopieren', PuzzleAction.copy),
        ('Herunterladen', PuzzleAction.download),
        ('Löschen', PuzzleAction.delete),
      ]) {
        testWidgets('triggers $expectedAction when $label is tapped', (
          tester,
        ) async {
          await showBar(tester);
          await openMenu(tester);

          await tester.tap(find.text(label));
          await tester.pumpAndSettle();

          expect(selectedActions, [expectedAction]);
        });
      }

      group('given not movable', () {
        testWidgets('hides Verschieben', (tester) async {
          await showBar(tester, movable: false);

          await openMenu(tester);

          expect(find.text('Verschieben'), findsNothing);
        });
      });

      group('given movable', () {
        testWidgets('offers Verschieben and triggers move', (tester) async {
          await showBar(tester, movable: true);

          await openMenu(tester);

          await tester.tap(find.text('Verschieben'));
          await tester.pumpAndSettle();

          expect(selectedActions, [PuzzleAction.move]);
        });
      });
    });
  });
}
