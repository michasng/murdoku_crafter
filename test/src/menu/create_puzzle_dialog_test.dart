import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/menu/index.dart';

void main() {
  group('CreatePuzzleDialog', () {
    late Future<NewPuzzleSettings?> result;

    Future<void> openDialog(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => result = showDialog<NewPuzzleSettings>(
                context: context,
                builder: (context) => const CreatePuzzleDialog(),
              ),
              child: const Text('Öffnen'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Öffnen'));
      await tester.pumpAndSettle();
    }

    Future<void> selectSize(WidgetTester tester, String label, int size) async {
      await tester.tap(
        find.widgetWithText(DropdownButtonFormField<int>, label),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('$size').last);
      await tester.pumpAndSettle();
    }

    testWidgets('when a name and size are entered, then they are returned', (
      tester,
    ) async {
      await openDialog(tester);

      await tester.enterText(find.byType(TextFormField), ' Villa ');
      await selectSize(tester, 'Spalten', 5);
      await selectSize(tester, 'Zeilen', 12);
      await tester.tap(find.text('Erstellen'));
      await tester.pumpAndSettle();

      final settings = await result;
      expect(settings?.name, 'Villa');
      expect(settings?.columnCount, 5);
      expect(settings?.rowCount, 12);
    });

    testWidgets('when cancelled, then nothing is returned', (tester) async {
      await openDialog(tester);

      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();

      expect(await result, isNull);
    });
  });
}
