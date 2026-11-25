import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/editor/index.dart';

const _anton = Character(
  id: 0,
  name: 'Anton',
  avatar: Avatar.standard,
  isVictim: false,
);
const _bianka = Character(
  id: 1,
  name: 'Bianka',
  avatar: Avatar.standard,
  isVictim: false,
);
const _otto = Character(
  id: 2,
  name: 'Otto',
  avatar: Avatar.standard,
  isVictim: true,
);
const _aloneWithBianka = Clue([
  AloneWithCondition(persons: [NamedPerson(1)], isNegated: false),
]);
const _onlyPersonLabel = 'Alleinstellungsmerkmal';
const _negatedLabel = 'Verneinung';

void main() {
  group('ClueDialog', () {
    late Future<EditedClue?> editedClue;

    Future<void> openDialog(
      WidgetTester tester, {
      Clue clue = Clue.none,
    }) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => editedClue = showDialog<EditedClue>(
                context: context,
                builder: (context) => ClueDialog(
                  character: Character(
                    id: _anton.id,
                    name: _anton.name,
                    avatar: _anton.avatar,
                    isVictim: false,
                    clue: clue,
                  ),
                  characters: const [_anton, _bianka, _otto],
                  columnCount: 5,
                  rowCount: 4,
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

    Future<void> addCondition(WidgetTester tester) async {
      await tester.tap(find.text('Bedingung hinzufügen'));
      await tester.pumpAndSettle();
    }

    Future<void> confirmCondition(WidgetTester tester) async {
      await tester.tap(find.text('Übernehmen').last);
      await tester.pumpAndSettle();
    }

    Future<void> choose(
      WidgetTester tester,
      String label,
      String option,
    ) async {
      await tester.tap(find.widgetWithText(InputDecorator, label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(option).last);
      await tester.pumpAndSettle();
    }

    Future<void> openOptions(WidgetTester tester, String label) async {
      await tester.tap(find.widgetWithText(InputDecorator, label));
      await tester.pumpAndSettle();
    }

    Future<void> chooseOrientation(WidgetTester tester, String label) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    SwitchListTile onlyPersonSwitch(WidgetTester tester) =>
        tester.widget(find.widgetWithText(SwitchListTile, _onlyPersonLabel));

    SwitchListTile negatedSwitch(WidgetTester tester) =>
        tester.widget(find.widgetWithText(SwitchListTile, _negatedLabel));

    testWidgets('when "Neben" is chosen with the toggle on, then the clue '
        'describes the only person beside the object', (tester) async {
      await openDialog(tester);
      await addCondition(tester);

      await choose(tester, 'Hinweis', 'Neben');
      await tester.tap(find.widgetWithText(FilterChip, 'Pflanze'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_onlyPersonLabel));
      await tester.pumpAndSettle();
      await confirmCondition(tester);
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      expect(
        (await editedClue)?.clue,
        const Clue([
          BesideCondition(
            objectTypes: {ObjectType.plant},
            isUnique: true,
            isNegated: false,
          ),
        ]),
      );
    });

    testWidgets('when "Auf" is chosen, then only occupiable objects are '
        'offered', (tester) async {
      await openDialog(tester);
      await addCondition(tester);
      await choose(tester, 'Hinweis', 'Auf');

      expect(find.widgetWithText(FilterChip, 'Stuhl'), findsOneWidget);
      expect(find.widgetWithText(FilterChip, 'Pflanze'), findsNothing);
    });

    testWidgets('when "Richtung" is chosen, then other characters including '
        'the victim are offered, but never the character itself', (
      tester,
    ) async {
      await openDialog(tester);
      await addCondition(tester);
      await choose(tester, 'Hinweis', 'Richtung');
      await tester.tap(find.widgetWithText(FilterChip, 'Norden'));
      await tester.pumpAndSettle();

      await openOptions(tester, 'Figur');

      expect(find.text('Bianka'), findsWidgets);
      expect(find.text('Otto'), findsWidgets);
      expect(find.text('Anton'), findsNothing);

      await tester.tap(find.text('Otto').last);
      await tester.pumpAndSettle();
      await confirmCondition(tester);
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();
      expect(
        (await editedClue)?.clue,
        const Clue([
          DirectionCondition(
            directions: {CardinalDirection.north},
            person: NamedPerson(2),
            isUnique: false,
          ),
        ]),
      );
    });

    testWidgets('when "Richtung" refers to "Verdächtiger", then a suspect is '
        'stored', (tester) async {
      await openDialog(tester);
      await addCondition(tester);

      await choose(tester, 'Hinweis', 'Richtung');
      await tester.tap(find.widgetWithText(FilterChip, 'Norden'));
      await tester.pumpAndSettle();
      await choose(tester, 'Figur', 'Verdächtiger');
      await confirmCondition(tester);
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      expect(
        (await editedClue)?.clue,
        const Clue([
          DirectionCondition(
            directions: {CardinalDirection.north},
            person: AnySuspect(),
            isUnique: false,
          ),
        ]),
      );
    });

    testWidgets('when opposite directions are chosen, then the latest wins '
        'and an object can be referenced', (tester) async {
      await openDialog(tester);
      await addCondition(tester);

      await choose(tester, 'Hinweis', 'Richtung');
      for (final direction in ['Norden', 'Osten', 'Süden']) {
        await tester.tap(find.widgetWithText(FilterChip, direction));
        await tester.pumpAndSettle();
      }
      await choose(tester, 'Objekt', 'Pflanze');
      await confirmCondition(tester);
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      expect(
        (await editedClue)?.clue,
        const Clue([
          DirectionCondition(
            directions: {CardinalDirection.east, CardinalDirection.south},
            objectType: ObjectType.plant,
            isUnique: false,
          ),
        ]),
      );
    });

    testWidgets('when "Verdächtiger" is chosen for "Allein mit", then it '
        'replaces names and names replace it', (tester) async {
      await openDialog(tester);
      await addCondition(tester);

      await choose(tester, 'Hinweis', 'Allein mit');
      await tester.tap(find.widgetWithText(FilterChip, 'Bianka'));
      await tester.tap(find.widgetWithText(FilterChip, 'Verdächtiger'));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<FilterChip>(find.widgetWithText(FilterChip, 'Bianka'))
            .selected,
        isFalse,
      );
      await confirmCondition(tester);
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();
      expect(
        (await editedClue)?.clue,
        const Clue([
          AloneWithCondition(persons: [AnySuspect()], isNegated: false),
        ]),
      );
    });

    testWidgets('when "Spalte / Zeile" is chosen, then the unique option is '
        'absent and the row is stored from zero', (tester) async {
      await openDialog(tester);
      await addCondition(tester);

      await choose(tester, 'Hinweis', 'Spalte / Zeile');
      await choose(tester, 'Nummer', '4');

      expect(find.text(_onlyPersonLabel), findsNothing);
      await confirmCondition(tester);
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();
      expect(
        (await editedClue)?.clue,
        const Clue([InRowCondition(row: 3, isNegated: false)]),
      );
    });

    testWidgets('when the orientation changes to an axis with fewer lines, '
        'then the line number is clamped', (tester) async {
      await openDialog(tester);
      await addCondition(tester);

      await choose(tester, 'Hinweis', 'Spalte / Zeile');
      await chooseOrientation(tester, 'Spalte');
      await choose(tester, 'Nummer', '5');
      await chooseOrientation(tester, 'Zeile');
      await confirmCondition(tester);
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      expect(
        (await editedClue)?.clue,
        const Clue([InRowCondition(row: 3, isNegated: false)]),
      );
    });

    testWidgets('when the orientation changes to a valid line number, then '
        'the number is kept', (tester) async {
      await openDialog(tester);
      await addCondition(tester);

      await choose(tester, 'Hinweis', 'Spalte / Zeile');
      await choose(tester, 'Nummer', '2');
      await chooseOrientation(tester, 'Spalte');
      await confirmCondition(tester);
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      expect(
        (await editedClue)?.clue,
        const Clue([InColumnCondition(column: 1, isNegated: false)]),
      );
    });

    testWidgets('when only the column orientation is still available, then '
        'the label names the column', (tester) async {
      await openDialog(
        tester,
        clue: const Clue([InRowCondition(row: 1, isNegated: false)]),
      );
      await addCondition(tester);

      await openOptions(tester, 'Hinweis');

      expect(find.text('Spalte'), findsOneWidget);
      expect(find.text('Spalte / Zeile'), findsNothing);
    });

    testWidgets('when "Allein mit" is chosen without a character, then it '
        'cannot be applied', (tester) async {
      await openDialog(tester);
      await addCondition(tester);

      await choose(tester, 'Hinweis', 'Allein mit');

      final applyButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Übernehmen').last,
      );
      expect(applyButton.onPressed, isNull);
    });

    testWidgets('given a clue, then it is preselected', (tester) async {
      await openDialog(tester, clue: _aloneWithBianka);

      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      expect((await editedClue)?.clue, _aloneWithBianka);
    });

    testWidgets('given a condition, then its delete button is red', (
      tester,
    ) async {
      await openDialog(tester, clue: _aloneWithBianka);

      final button = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.delete_outline),
      );

      expect(
        button.color,
        Theme.of(tester.element(find.byType(ClueDialog))).colorScheme.error,
      );
    });

    testWidgets('given a clue, when its condition is removed, then no clue is '
        'left', (tester) async {
      await openDialog(tester, clue: _aloneWithBianka);

      await tester.tap(find.byTooltip('Bedingung entfernen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      expect((await editedClue)?.clue, Clue.none);
    });

    testWidgets('given a clue, when its condition is edited, then the change '
        'is applied', (tester) async {
      await openDialog(tester, clue: _aloneWithBianka);

      await tester.tap(find.text('War allein mit Bianka.', findRichText: true));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'Bianka'));
      await tester.tap(find.widgetWithText(FilterChip, 'Otto'));
      await tester.pumpAndSettle();
      await confirmCondition(tester);
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      expect(
        (await editedClue)?.clue,
        const Clue([
          AloneWithCondition(persons: [NamedPerson(2)], isNegated: false),
        ]),
      );
    });

    testWidgets('when several objects are selected and the condition is '
        'negated, then the clue holds all of them negated', (tester) async {
      await openDialog(tester);
      await addCondition(tester);

      await choose(tester, 'Hinweis', 'Auf');
      await tester.tap(find.widgetWithText(FilterChip, 'Stuhl'));
      await tester.tap(find.widgetWithText(FilterChip, 'Teppich'));
      await tester.tap(find.text(_negatedLabel));
      await tester.pumpAndSettle();
      await confirmCondition(tester);
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      expect(
        (await editedClue)?.clue,
        Clue([
          OnCondition(
            objectTypes: {ObjectType.chair, ObjectType.carpet},
            isUnique: false,
            isNegated: true,
          ),
        ]),
      );
    });

    testWidgets('when "Richtung" is chosen, then it cannot be negated', (
      tester,
    ) async {
      await openDialog(tester);
      await addCondition(tester);

      await choose(tester, 'Hinweis', 'Richtung');

      expect(find.text(_negatedLabel), findsNothing);
      expect(onlyPersonSwitch(tester).onChanged, isNotNull);
    });

    testWidgets('when "Spalte / Zeile" is chosen, then it can be negated', (
      tester,
    ) async {
      await openDialog(tester);
      await addCondition(tester);

      await choose(tester, 'Hinweis', 'Spalte / Zeile');

      expect(negatedSwitch(tester).onChanged, isNotNull);
    });

    testWidgets('given "Allein" is unique, then it cannot also be negated', (
      tester,
    ) async {
      await openDialog(tester);
      await addCondition(tester);
      await choose(tester, 'Hinweis', 'Allein');

      await tester.tap(find.text(_onlyPersonLabel));
      await tester.pumpAndSettle();

      expect(negatedSwitch(tester).onChanged, isNull);
    });

    testWidgets('when "Allein" is chosen with two other persons, then the '
        'clue holds that count', (tester) async {
      await openDialog(tester);
      await addCondition(tester);

      await choose(tester, 'Hinweis', 'Allein');
      await choose(tester, 'Andere Personen', '2');
      await confirmCondition(tester);
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      expect(
        (await editedClue)?.clue,
        Clue([
          AloneWithCountCondition(count: 2, isUnique: false, isNegated: false),
        ]),
      );
    });

    testWidgets('given "Allein mit" is chosen, then it cannot be unique', (
      tester,
    ) async {
      await openDialog(tester);
      await addCondition(tester);

      await choose(tester, 'Hinweis', 'Allein mit');

      expect(find.text(_onlyPersonLabel), findsNothing);
      expect(negatedSwitch(tester).onChanged, isNotNull);
    });

    testWidgets('when conditions of different kinds are added, then the clue '
        'holds them all', (tester) async {
      await openDialog(tester);

      await addCondition(tester);
      await choose(tester, 'Hinweis', 'Spalte / Zeile');
      await choose(tester, 'Nummer', '2');
      await confirmCondition(tester);
      await addCondition(tester);
      await choose(tester, 'Hinweis', 'Spalte');
      await choose(tester, 'Nummer', '3');
      await confirmCondition(tester);
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      expect(
        (await editedClue)?.clue,
        const Clue([
          InRowCondition(row: 1, isNegated: false),
          InColumnCondition(column: 2, isNegated: false),
        ]),
      );
    });

    testWidgets('when "Spalte / Zeile mit" is chosen for a column, then the '
        'clue holds a column-with condition', (tester) async {
      await openDialog(tester);
      await addCondition(tester);

      await choose(tester, 'Hinweis', 'Spalte / Zeile mit');
      await chooseOrientation(tester, 'Spalte');
      await tester.tap(find.widgetWithText(FilterChip, 'Pflanze'));
      await tester.pumpAndSettle();
      await confirmCondition(tester);
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      expect(
        (await editedClue)?.clue,
        const Clue([
          ColumnWithCondition(
            objectTypes: {ObjectType.plant},
            isUnique: false,
            isNegated: false,
          ),
        ]),
      );
    });

    testWidgets('when the orientation is switched, then the number is kept', (
      tester,
    ) async {
      await openDialog(tester);
      await addCondition(tester);
      await choose(tester, 'Hinweis', 'Spalte / Zeile');
      await choose(tester, 'Nummer', '2');

      await chooseOrientation(tester, 'Spalte');
      await confirmCondition(tester);
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      expect(
        (await editedClue)?.clue,
        const Clue([InColumnCondition(column: 1, isNegated: false)]),
      );
    });

    testWidgets('given a column condition, when it is edited, then "Spalte" '
        'is preselected', (tester) async {
      await openDialog(
        tester,
        clue: const Clue([InColumnCondition(column: 2, isNegated: false)]),
      );

      await tester.tap(find.text('War in Spalte 3.', findRichText: true));
      await tester.pumpAndSettle();
      await choose(tester, 'Nummer', '4');
      await confirmCondition(tester);
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      expect(
        (await editedClue)?.clue,
        const Clue([InColumnCondition(column: 3, isNegated: false)]),
      );
    });

    testWidgets('given the negated option was on, when a kind that cannot be '
        'negated is chosen, then the condition is not negated', (tester) async {
      await openDialog(tester);
      await addCondition(tester);
      await choose(tester, 'Hinweis', 'Neben');
      await tester.tap(find.text(_negatedLabel));
      await tester.pumpAndSettle();

      await choose(tester, 'Hinweis', 'Richtung');
      await tester.tap(find.widgetWithText(FilterChip, 'Norden'));
      await choose(tester, 'Objekt', 'Pflanze');
      await choose(tester, 'Hinweis', 'Neben');

      expect(negatedSwitch(tester).value, isFalse);
    });

    testWidgets('when "Mit Objekt" is chosen, then the old label is gone', (
      tester,
    ) async {
      await openDialog(tester);
      await addCondition(tester);

      await openOptions(tester, 'Hinweis');

      expect(find.text('Mit Objekt'), findsWidgets);
      expect(find.text('Bereich mit'), findsNothing);
    });

    testWidgets('given a kind is already used, then it is not offered again', (
      tester,
    ) async {
      await openDialog(tester, clue: _aloneWithBianka);

      await addCondition(tester);
      await openOptions(tester, 'Hinweis');

      expect(find.text('Neben'), findsWidgets);
      expect(find.text('Allein mit'), findsNothing);
    });

    testWidgets('when a condition is added, then its form replaces the clue '
        'in the same dialog', (tester) async {
      await openDialog(tester, clue: _aloneWithBianka);

      await addCondition(tester);

      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('Bedingung für Anton'), findsOneWidget);
      expect(find.text('Bedingung hinzufügen'), findsNothing);
    });

    testWidgets('when switching between clue and form, then the dialog keeps '
        'its size', (tester) async {
      await openDialog(tester, clue: _aloneWithBianka);
      final clueSize = tester.getSize(find.byType(Dialog));

      await addCondition(tester);

      expect(tester.getSize(find.byType(Dialog)), clueSize);
    });

    testWidgets(
      'when the form is cancelled, then the clue is shown unchanged',
      (tester) async {
        await openDialog(tester, clue: _aloneWithBianka);
        await addCondition(tester);

        await tester.tap(find.text('Abbrechen'));
        await tester.pumpAndSettle();

        expect(find.text('Bedingung hinzufügen'), findsOneWidget);
        expect(find.byType(ListTile), findsOneWidget);
        await tester.tap(find.text('Übernehmen'));
        await tester.pumpAndSettle();
        expect((await editedClue)?.clue, _aloneWithBianka);
      },
    );

    testWidgets('when cancelled, then nothing is edited', (tester) async {
      await openDialog(tester, clue: _aloneWithBianka);

      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();

      expect(await editedClue, isNull);
    });
  });
}
