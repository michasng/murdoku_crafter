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
        palette: null,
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

    Future<void> openPalettePicker(WidgetTester tester) async {
      await tester.tap(find.byType(DropdownButtonFormField<AppPalette?>));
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
      await openPalettePicker(tester);
      await tester.tap(
        find
            .byWidgetPredicate(
              (widget) =>
                  widget is DropdownMenuItem<AppPalette?> &&
                  widget.value == AppPalette.sageOat,
            )
            .last,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      final settings = await result;
      expect(settings?.name, 'Schloss');
      expect(settings?.description, 'Zeile 1\nZeile 2');
      expect(settings?.palette, AppPalette.sageOat);
    });

    testWidgets('given a palette, when "Keins" is chosen, then the palette '
        'is cleared', (tester) async {
      await openDialog(
        tester,
        settings: const PuzzleSettings(
          name: 'Villa',
          description: '',
          palette: AppPalette.sageOat,
        ),
      );

      await openPalettePicker(tester);
      await tester.tap(find.text('Keins').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      expect((await result)?.palette, isNull);
    });

    testWidgets('given the picker is open, then "Keins" precedes all '
        'palettes', (tester) async {
      await openDialog(tester);

      await openPalettePicker(tester);

      final values = tester
          .widgetList<DropdownMenuItem<AppPalette?>>(
            find.byType(DropdownMenuItem<AppPalette?>),
          )
          .map((item) => item.value)
          .toList();
      // The closed field also builds every item, so the open menu comes last.
      expect(values.sublist(values.length - AppPalette.values.length - 1), [
        null,
        ...AppPalette.values,
      ]);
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
