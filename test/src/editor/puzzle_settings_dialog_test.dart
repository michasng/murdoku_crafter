import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/editor/index.dart';
import 'package:murdoku_crafter/src/theme/index.dart';

void main() {
  group('PuzzleSettingsDialog', () {
    late Future<PuzzleSettings?> result;

    Future<void> openDialog(
      WidgetTester tester, {
      PuzzleSettings settings = const PuzzleSettings(
        name: 'Villa',
        description: '',
        colorScheme: null,
      ),
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => result = showDialog<PuzzleSettings>(
                context: context,
                builder: (context) => PuzzleSettingsDialog(settings: settings),
              ),
              child: const Text('Öffnen'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Öffnen'));
      await tester.pumpAndSettle();
    }

    Future<void> openColorSchemePicker(WidgetTester tester) async {
      await tester.tap(find.byType(DropdownButtonFormField<AppColorScheme?>));
      await tester.pumpAndSettle();
    }

    Future<void> chooseColorScheme(
      WidgetTester tester,
      String label, {
      double scrollDelta = 100,
    }) async {
      await openColorSchemePicker(tester);
      final menu = find.byType(Scrollable).last;
      final item = find.descendant(of: menu, matching: find.text(label));
      await tester.scrollUntilVisible(item, scrollDelta, scrollable: menu);
      await tester.ensureVisible(item);
      await tester.pumpAndSettle();
      await tester.tap(item);
      await tester.pumpAndSettle();
    }

    testWidgets('when edited and confirmed, then the settings are returned', (
      tester,
    ) async {
      await openDialog(tester);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Name'),
        ' Schloss ',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Beschreibung'),
        'Zeile 1\nZeile 2',
      );
      await chooseColorScheme(tester, AppColorScheme.sageOat.displayName);
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      final settings = await result;
      expect(settings?.name, 'Schloss');
      expect(settings?.description, 'Zeile 1\nZeile 2');
      expect(settings?.colorScheme, AppColorScheme.sageOat);
    });

    testWidgets('given a color scheme, when "Keins" is chosen, then the '
        'color scheme is cleared', (tester) async {
      await openDialog(
        tester,
        settings: const PuzzleSettings(
          name: 'Villa',
          description: '',
          colorScheme: AppColorScheme.sageOat,
        ),
      );

      await chooseColorScheme(tester, 'Keins', scrollDelta: -100);
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      expect((await result)?.colorScheme, isNull);
    });

    testWidgets('when the name is blank, then it is rejected', (tester) async {
      await openDialog(tester);

      await tester.enterText(find.widgetWithText(TextFormField, 'Name'), '   ');
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      expect(find.text('Bitte einen Namen eingeben'), findsOneWidget);
    });

    testWidgets('when cancelled, then nothing is returned', (tester) async {
      await openDialog(tester);

      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();

      expect(await result, isNull);
    });
  });
}
