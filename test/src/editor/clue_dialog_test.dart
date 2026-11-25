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

void main() {
  group('ClueDialog', () {
    late Future<EditedClue?> editedClue;

    Future<void> openDialog(
      WidgetTester tester, {
      Clue clue = Clue.none,
    }) async {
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

    SwitchListTile onlyPersonSwitch(WidgetTester tester) =>
        tester.widget(find.widgetWithText(SwitchListTile, _onlyPersonLabel));

    testWidgets('when "Neben" is chosen with the toggle on, then the clue '
        'describes the only person beside the object', (tester) async {
      await openDialog(tester);

      await choose(tester, 'Hinweis', 'Neben');
      await choose(tester, 'Gegenstand', 'Pflanze');
      await tester.tap(find.text(_onlyPersonLabel));
      await tester.pumpAndSettle();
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
      await choose(tester, 'Hinweis', 'Auf');

      await openOptions(tester, 'Gegenstand');

      expect(find.text('Stuhl'), findsWidgets);
      expect(find.text('Pflanze'), findsNothing);
    });

    testWidgets('when "Richtung" is chosen, then other characters including '
        'the victim are offered, but never the character itself', (
      tester,
    ) async {
      await openDialog(tester);
      await choose(tester, 'Hinweis', 'Richtung');
      await choose(tester, 'Himmelsrichtung', 'Norden');

      await openOptions(tester, 'Figur');

      expect(find.text('Bianka'), findsWidgets);
      expect(find.text('Otto'), findsWidgets);
      expect(find.text('Anton'), findsNothing);

      await tester.tap(find.text('Otto').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();
      expect(
        (await editedClue)?.clue,
        const Clue([
          DirectionCondition(
            direction: CardinalDirection.north,
            characterId: 2,
            isUnique: false,
          ),
        ]),
      );
    });

    testWidgets('when "Zeile" is chosen, then the toggle is off and disabled '
        'and the row is stored from zero', (tester) async {
      await openDialog(tester);

      await choose(tester, 'Hinweis', 'Zeile');
      await choose(tester, 'Nummer', '4');

      expect(onlyPersonSwitch(tester).value, isFalse);
      expect(onlyPersonSwitch(tester).onChanged, isNull);
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();
      expect(
        (await editedClue)?.clue,
        const Clue([InRowCondition(row: 3, isNegated: false)]),
      );
    });

    testWidgets('when "Allein mit" is chosen without a character, then it '
        'cannot be applied', (tester) async {
      await openDialog(tester);

      await choose(tester, 'Hinweis', 'Allein mit');

      final applyButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Übernehmen'),
      );
      expect(applyButton.onPressed, isNull);
    });

    testWidgets('given a clue, then it is preselected', (tester) async {
      await openDialog(tester, clue: _aloneWithBianka);

      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      expect((await editedClue)?.clue, _aloneWithBianka);
    });

    testWidgets('given a clue, when cleared, then no clue is left', (
      tester,
    ) async {
      await openDialog(tester, clue: _aloneWithBianka);

      await tester.tap(find.text('Löschen'));
      await tester.pumpAndSettle();

      final result = await editedClue;
      expect(result, isNotNull);
      expect(result?.clue, Clue.none);
    });

    testWidgets('when cancelled, then nothing is edited', (tester) async {
      await openDialog(tester, clue: _aloneWithBianka);

      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();

      expect(await editedClue, isNull);
    });
  });
}
