import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/menu/index.dart';

void main() {
  group('ChooseGroupDialog', () {
    late Future<String?> result;

    const groups = [
      PuzzleGroup(id: 'g1', name: 'Krimis', puzzleIds: ['p1', 'p2']),
      PuzzleGroup(id: 'g2', name: 'Klassiker'),
    ];

    Future<void> openDialog(
      WidgetTester tester, {
      List<PuzzleGroup> choices = groups,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => result = showDialog<String>(
                context: context,
                builder: (context) => ChooseGroupDialog(groups: choices),
              ),
              child: const Text('Öffnen'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Öffnen'));
      await tester.pumpAndSettle();
    }

    testWidgets('returns the chosen group id when a group is tapped', (
      tester,
    ) async {
      await openDialog(tester);

      await tester.tap(find.text('Klassiker'));
      await tester.pumpAndSettle();

      expect(await result, 'g2');
    });

    testWidgets('returns null when cancelled', (tester) async {
      await openDialog(tester);

      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();

      expect(await result, isNull);
    });
  });
}
