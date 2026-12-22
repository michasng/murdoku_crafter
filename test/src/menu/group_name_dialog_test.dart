import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/menu/index.dart';

void main() {
  group('GroupNameDialog', () {
    late Future<String?> result;

    Future<void> openDialog(WidgetTester tester, {String? initialName}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => result = showDialog<String>(
                context: context,
                builder: (context) => GroupNameDialog(initialName: initialName),
              ),
              child: const Text('Öffnen'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Öffnen'));
      await tester.pumpAndSettle();
    }

    group('given creating a new group', () {
      testWidgets('returns the trimmed name when confirmed', (tester) async {
        await openDialog(tester);

        await tester.enterText(find.byType(TextFormField), ' Krimis ');
        await tester.tap(find.text('Erstellen'));
        await tester.pumpAndSettle();

        expect(await result, 'Krimis');
      });

      testWidgets('rejects blank names and stays open', (tester) async {
        await openDialog(tester);

        await tester.enterText(find.byType(TextFormField), '   ');
        await tester.tap(find.text('Erstellen'));
        await tester.pumpAndSettle();

        expect(find.text('Bitte einen Namen eingeben'), findsOneWidget);
        expect(find.byType(GroupNameDialog), findsOneWidget);
      });

      testWidgets('returns null when cancelled', (tester) async {
        await openDialog(tester);

        await tester.tap(find.text('Abbrechen'));
        await tester.pumpAndSettle();

        expect(await result, isNull);
      });
    });

    group('given renaming an existing group', () {
      testWidgets('pre-fills the existing name and returns the updated name', (
        tester,
      ) async {
        await openDialog(tester, initialName: 'Krimis');

        expect(find.text('Krimis'), findsOneWidget);
        await tester.enterText(find.byType(TextFormField), ' Klassiker ');
        await tester.tap(find.text('Speichern'));
        await tester.pumpAndSettle();

        expect(await result, 'Klassiker');
      });

      testWidgets('returns null when cancelled', (tester) async {
        await openDialog(tester, initialName: 'Krimis');

        await tester.tap(find.text('Abbrechen'));
        await tester.pumpAndSettle();

        expect(await result, isNull);
      });
    });
  });
}
