import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/menu/index.dart';

void main() {
  group('ChooseDestinationDialog', () {
    late Future<PuzzleDestination?> result;

    const groups = [
      PuzzleGroup(id: 'g1', name: 'Krimis', puzzleIds: ['p1', 'p2']),
      PuzzleGroup(id: 'g2', name: 'Klassiker'),
    ];

    Future<void> openDialog(
      WidgetTester tester, {
      String title = 'Wohin verschieben?',
      List<PuzzleGroup> choices = groups,
      bool ungroupedIncluded = false,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => result = showDialog<PuzzleDestination>(
                context: context,
                builder: (context) => ChooseDestinationDialog(
                  title: title,
                  groups: choices,
                  ungroupedIncluded: ungroupedIncluded,
                ),
              ),
              child: const Text('Öffnen'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Öffnen'));
      await tester.pumpAndSettle();
    }

    group('given ungrouped is included', () {
      testWidgets('offers Ohne Gruppe above groups and returns '
          'UngroupedDestination when tapped', (tester) async {
        await openDialog(tester, ungroupedIncluded: true);

        final ungroupedTop = tester.getTopLeft(find.text('Ohne Gruppe')).dy;
        final firstGroupTop = tester.getTopLeft(find.text('Krimis')).dy;
        expect(ungroupedTop, lessThan(firstGroupTop));

        await tester.tap(find.text('Ohne Gruppe'));
        await tester.pumpAndSettle();

        expect(await result, const UngroupedDestination());
      });
    });

    group('given ungrouped is excluded', () {
      testWidgets('hides Ohne Gruppe', (tester) async {
        await openDialog(tester, ungroupedIncluded: false);

        expect(find.text('Ohne Gruppe'), findsNothing);
      });
    });

    testWidgets('returns GroupDestination when a group is tapped', (
      tester,
    ) async {
      await openDialog(tester);

      await tester.tap(find.text('Klassiker'));
      await tester.pumpAndSettle();

      expect(await result, const GroupDestination('g2'));
    });

    testWidgets('returns null when cancelled', (tester) async {
      await openDialog(tester);

      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();

      expect(await result, isNull);
    });
  });
}
