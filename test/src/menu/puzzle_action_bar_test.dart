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
      bool grouped = false,
      bool groupTargetsAvailable = false,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PuzzleActionBar(
              valid: valid,
              grouped: grouped,
              groupTargetsAvailable: groupTargetsAvailable,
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
        ('Duplizieren', PuzzleAction.duplicate),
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

      group('given no target groups and not grouped', () {
        testWidgets('hides group actions', (tester) async {
          await showBar(tester, grouped: false, groupTargetsAvailable: false);

          await openMenu(tester);

          expect(find.text('In Gruppe verschieben'), findsNothing);
          expect(find.text('Gruppe wechseln'), findsNothing);
          expect(find.text('Aus Gruppe entfernen'), findsNothing);
        });
      });

      group('given target groups and not grouped', () {
        testWidgets('offers In Gruppe verschieben and hides ungroup', (
          tester,
        ) async {
          await showBar(tester, grouped: false, groupTargetsAvailable: true);

          await openMenu(tester);

          expect(find.text('In Gruppe verschieben'), findsOneWidget);
          expect(find.text('Gruppe wechseln'), findsNothing);
          expect(find.text('Aus Gruppe entfernen'), findsNothing);

          await tester.tap(find.text('In Gruppe verschieben'));
          await tester.pumpAndSettle();

          expect(selectedActions, [PuzzleAction.moveToGroup]);
        });
      });

      group('given a grouped puzzle with no other target groups', () {
        testWidgets('offers Aus Gruppe entfernen and hides Gruppe wechseln', (
          tester,
        ) async {
          await showBar(tester, grouped: true, groupTargetsAvailable: false);

          await openMenu(tester);

          expect(find.text('In Gruppe verschieben'), findsNothing);
          expect(find.text('Gruppe wechseln'), findsNothing);
          expect(find.text('Aus Gruppe entfernen'), findsOneWidget);

          await tester.tap(find.text('Aus Gruppe entfernen'));
          await tester.pumpAndSettle();

          expect(selectedActions, [PuzzleAction.removeFromGroup]);
        });
      });

      group('given a grouped puzzle with other target groups', () {
        testWidgets('offers Gruppe wechseln and Aus Gruppe entfernen', (
          tester,
        ) async {
          await showBar(tester, grouped: true, groupTargetsAvailable: true);

          await openMenu(tester);

          expect(find.text('In Gruppe verschieben'), findsNothing);
          expect(find.text('Gruppe wechseln'), findsOneWidget);
          expect(find.text('Aus Gruppe entfernen'), findsOneWidget);

          await tester.tap(find.text('Gruppe wechseln'));
          await tester.pumpAndSettle();

          expect(selectedActions, [PuzzleAction.moveToGroup]);
        });
      });
    });
  });
}
