import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/editor/index.dart';

import 'fake_condition_strategy.dart';

const _kitchen = RoomDefinition(
  id: 1,
  name: 'Küche',
  gender: GrammaticalGender.feminine,
  texture: RoomTexture('steinziegel'),
);
final _kitchenRoom = Room(
  id: 1,
  definition: _kitchen,
  cells: const {},
  label: 'Küche',
  labelCells: const [],
);
final _hallRoom = Room(
  id: 2,
  definition: const RoomDefinition(
    id: 2,
    name: 'Flur',
    gender: GrammaticalGender.masculine,
    texture: RoomTexture('bretter_eiche'),
  ),
  cells: const {},
  label: 'Flur',
  labelCells: const [],
);

void main() {
  group('ClueDialog', () {
    const anton = Character(
      id: 0,
      name: 'Anton',
      gender: Gender.man,
      skin: Skin.defaultSkin,
      isVictim: false,
    );
    const bianka = Character(
      id: 1,
      name: 'Bianka',
      gender: Gender.woman,
      skin: Skin.defaultSkin,
      isVictim: false,
    );
    const otto = Character(
      id: 2,
      name: 'Otto',
      gender: Gender.man,
      skin: Skin.defaultSkin,
      isVictim: true,
    );
    late Future<EditedClue?> editedClue;

    Future<void> openDialog(
      WidgetTester tester, {
      required List<ConditionStrategy> strategies,
      Clue clue = Clue.none,
      List<Room>? rooms,
      Set<int> conflictingConditionIndices = const {},
      Set<int> redundantConditionIndices = const {},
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
                    id: anton.id,
                    name: anton.name,
                    gender: anton.gender,
                    skin: anton.skin,
                    isVictim: false,
                    clue: clue,
                  ),
                  characters: const [anton, bianka, otto],
                  columnCount: 5,
                  rowCount: 4,
                  rooms: rooms ?? [_kitchenRoom, _hallRoom],
                  strategies: strategies,
                  conflictingConditionIndices: conflictingConditionIndices,
                  redundantConditionIndices: redundantConditionIndices,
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

    SwitchListTile uniqueSwitch(WidgetTester tester) =>
        tester.widget(find.widgetWithText(SwitchListTile, 'Einzigartig'));

    SwitchListTile negatedSwitch(WidgetTester tester) =>
        tester.widget(find.widgetWithText(SwitchListTile, 'Nicht'));

    testWidgets(
      'when the same strategy is added twice, then identical conditions are '
      'kept and adding more stays available',
      (tester) async {
        final strategy = FakeConditionStrategy(
          label: 'Alpha',
          acceptsCondition: (condition) => condition is AtAreaEdgeCondition,
          buildCondition: (state, context) => AtAreaEdgeCondition(
            isUnique: state.isUnique,
            isNegated: state.isNegated,
          ),
        );
        await openDialog(tester, strategies: [strategy]);

        await addCondition(tester);
        await choose(tester, 'Bedingung', 'Alpha');
        await confirmCondition(tester);

        expect(find.text('Bedingung hinzufügen'), findsOneWidget);
        await addCondition(tester);
        await choose(tester, 'Bedingung', 'Alpha');
        await confirmCondition(tester);

        expect(find.text('Bedingung hinzufügen'), findsOneWidget);
        await tester.tap(find.text('Übernehmen'));
        await tester.pumpAndSettle();

        expect(
          (await editedClue)?.clue,
          const Clue([
            AtAreaEdgeCondition(isUnique: false, isNegated: false),
            AtAreaEdgeCondition(isUnique: false, isNegated: false),
          ]),
        );
      },
    );

    testWidgets(
      'given existing conditions, when editing one, then all strategies remain '
      'selectable',
      (tester) async {
        final alpha = FakeConditionStrategy(
          label: 'Alpha',
          acceptsCondition: (condition) => condition is AtAreaEdgeCondition,
          readCondition: (_) => const ConditionFormState(),
          buildCondition: (state, context) => AtAreaEdgeCondition(
            isUnique: state.isUnique,
            isNegated: state.isNegated,
          ),
        );
        final beta = FakeConditionStrategy(
          label: 'Beta',
          acceptsCondition: (condition) => condition is InAreaCornerCondition,
          readCondition: (_) => const ConditionFormState(),
          buildCondition: (state, context) => InAreaCornerCondition(
            isUnique: state.isUnique,
            isNegated: state.isNegated,
          ),
        );
        await openDialog(
          tester,
          strategies: [alpha, beta],
          clue: const Clue([
            AtAreaEdgeCondition(isUnique: false, isNegated: false),
            InAreaCornerCondition(isUnique: false, isNegated: false),
          ]),
        );

        await tester.tap(find.byType(ListTile).first);
        await tester.pumpAndSettle();
        await openOptions(tester, 'Bedingung');

        expect(find.text('Alpha'), findsWidgets);
        expect(find.text('Beta'), findsWidgets);
      },
    );

    testWidgets(
      'when a segmented toggle switches between mutually exclusive single '
      'selectors, then only the active selector is shown without a multi-select '
      'hint',
      (tester) async {
        final strategy = FakeConditionStrategy(
          label: 'Richtungstest',
          toggles: (_) => const [
            ConditionToggle(
              id: 'target',
              options: [
                ConditionToggleOption(id: 'person', label: 'Person'),
                ConditionToggleOption(id: 'object', label: 'Objekt'),
              ],
            ),
          ],
          fields: (state, _) => [
            const DirectionsField(),
            if (state.toggleValue('target', 'person') == 'object')
              const ObjectField()
            else
              const PersonField(),
          ],
          buildCondition: (state, _) {
            if (state.directions.isEmpty) return null;
            if (state.toggleValue('target', 'person') == 'object') {
              final objectType = state.referencedObjectType;
              if (objectType == null) return null;
              return DirectionCondition(
                directions: state.directions,
                objectType: objectType,
                isUnique: false,
              );
            }
            final person = state.person;
            if (person == null) return null;
            return DirectionCondition(
              directions: state.directions,
              person: person,
              isUnique: false,
            );
          },
        );
        await openDialog(tester, strategies: [strategy]);
        await addCondition(tester);
        await choose(tester, 'Bedingung', 'Richtungstest');

        expect(find.widgetWithText(InputDecorator, 'Person'), findsOneWidget);
        expect(find.widgetWithText(InputDecorator, 'Objekt'), findsNothing);
        expect(find.text('Alle davon'), findsNothing);
        expect(find.text('Eines davon'), findsNothing);
        expect(find.text('Keines davon'), findsNothing);

        await tester.tap(find.text('Objekt'));
        await tester.pumpAndSettle();

        expect(find.widgetWithText(InputDecorator, 'Objekt'), findsOneWidget);
        expect(find.widgetWithText(InputDecorator, 'Person'), findsNothing);

        for (final direction in ['Norden', 'Osten', 'Süden']) {
          await tester.tap(find.widgetWithText(FilterChip, direction));
          await tester.pumpAndSettle();
        }
        await choose(tester, 'Objekt', ObjectType.craftingTable.germanNoun);
        await confirmCondition(tester);
        await tester.tap(find.text('Übernehmen'));
        await tester.pumpAndSettle();

        expect(
          (await editedClue)?.clue,
          const Clue([
            DirectionCondition(
              directions: {CardinalDirection.east, CardinalDirection.south},
              objectType: ObjectType.craftingTable,
              isUnique: false,
            ),
          ]),
        );
      },
    );

    testWidgets(
      'when switching a toggle to an occupiable-only objects field, then '
      'non-occupiable selections are dropped and hidden',
      (tester) async {
        final strategy = FakeConditionStrategy(
          label: 'Objekttest',
          toggles: (_) => const [
            ConditionToggle(
              id: 'mode',
              options: [
                ConditionToggleOption(id: 'all', label: 'Alle'),
                ConditionToggleOption(id: 'occupiable', label: 'Besetzbar'),
              ],
            ),
          ],
          fields: (state, _) => [
            ObjectsField(
              selectionMode: state.toggleValue('mode', 'all') == 'occupiable'
                  ? MultiSelectMode.one
                  : MultiSelectMode.all,
              filter: state.toggleValue('mode', 'all') == 'occupiable'
                  ? ObjectTypeFilter.occupiableOnly
                  : ObjectTypeFilter.all,
            ),
          ],
          buildCondition: (state, _) {
            if (state.objectTypes.isEmpty) return null;
            return state.toggleValue('mode', 'all') == 'occupiable'
                ? OnCondition(
                    objectTypes: state.objectTypes,
                    isUnique: false,
                    isNegated: false,
                  )
                : BesideCondition(
                    objectTypes: state.objectTypes,
                    isUnique: false,
                    isNegated: false,
                  );
          },
        );
        await openDialog(tester, strategies: [strategy]);
        await addCondition(tester);
        await choose(tester, 'Bedingung', 'Objekttest');

        await tester.tap(
          find.widgetWithText(FilterChip, ObjectType.craftingTable.germanNoun),
        );
        await tester.tap(
          find.widgetWithText(FilterChip, ObjectType.flower.germanNoun),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Besetzbar'));
        await tester.pumpAndSettle();

        expect(
          find.widgetWithText(FilterChip, ObjectType.craftingTable.germanNoun),
          findsNothing,
        );
        expect(
          find.widgetWithText(FilterChip, ObjectType.flower.germanNoun),
          findsOneWidget,
        );

        await tester.tap(find.text('Alle'));
        await tester.pumpAndSettle();

        expect(
          tester
              .widget<FilterChip>(
                find.widgetWithText(
                  FilterChip,
                  ObjectType.craftingTable.germanNoun,
                ),
              )
              .selected,
          isFalse,
        );
        expect(
          tester
              .widget<FilterChip>(
                find.widgetWithText(FilterChip, ObjectType.flower.germanNoun),
              )
              .selected,
          isTrue,
        );
      },
    );

    testWidgets(
      'when switching a line-number toggle to a shorter axis, then the line '
      'number is clamped',
      (tester) async {
        final strategy = FakeConditionStrategy(
          label: 'Linientest',
          toggles: (_) => const [
            ConditionToggle(
              id: 'axis',
              options: [
                ConditionToggleOption(id: 'row', label: 'Zeile'),
                ConditionToggleOption(id: 'column', label: 'Spalte'),
              ],
            ),
          ],
          fields: (state, context) => [
            LineNumberField(
              lineCount: state.toggleValue('axis', 'row') == 'column'
                  ? context.columnCount
                  : context.rowCount,
            ),
          ],
          buildCondition: (state, _) {
            final index = state.lineIndex;
            if (index == null) return null;
            return state.toggleValue('axis', 'row') == 'column'
                ? InColumnCondition(column: index, isNegated: false)
                : InRowCondition(row: index, isNegated: false);
          },
        );
        await openDialog(tester, strategies: [strategy]);
        await addCondition(tester);
        await choose(tester, 'Bedingung', 'Linientest');

        await tester.tap(find.text('Spalte'));
        await tester.pumpAndSettle();
        await choose(tester, 'Nummer', '5');
        await tester.tap(find.text('Zeile'));
        await tester.pumpAndSettle();
        await confirmCondition(tester);
        await tester.tap(find.text('Übernehmen'));
        await tester.pumpAndSettle();

        expect(
          (await editedClue)?.clue,
          const Clue([InRowCondition(row: 3, isNegated: false)]),
        );
      },
    );

    testWidgets(
      'when multi-select fields are shown, then plural labels and live '
      'selection-mode hints react to negation',
      (tester) async {
        final allStrategy = FakeConditionStrategy(
          label: 'Alle-Modus',
          fields: (_, _) => const [
            ObjectsField(selectionMode: MultiSelectMode.all),
            PersonsField(selectionMode: MultiSelectMode.all),
          ],
          flags: (_) => const ConditionFlags(canBeNegated: true),
          buildCondition: (_, _) => null,
        );
        final oneStrategy = FakeConditionStrategy(
          label: 'Eines-Modus',
          fields: (_, _) => const [
            RoomsField(selectionMode: MultiSelectMode.one),
          ],
          flags: (_) => const ConditionFlags(canBeNegated: true),
          buildCondition: (_, _) => null,
        );
        await openDialog(tester, strategies: [allStrategy, oneStrategy]);
        await addCondition(tester);

        await choose(tester, 'Bedingung', 'Alle-Modus');
        expect(find.widgetWithText(InputDecorator, 'Objekte'), findsOneWidget);
        expect(find.widgetWithText(InputDecorator, 'Personen'), findsOneWidget);
        expect(find.text('Alle davon'), findsNWidgets(2));
        expect(find.text('Keines davon'), findsNothing);

        await tester.tap(find.text('Nicht'));
        await tester.pumpAndSettle();
        expect(find.text('Keines davon'), findsNWidgets(2));
        expect(find.text('Alle davon'), findsNothing);

        await tester.tap(find.text('Nicht'));
        await tester.pumpAndSettle();
        expect(find.text('Alle davon'), findsNWidgets(2));

        await choose(tester, 'Bedingung', 'Eines-Modus');
        expect(find.widgetWithText(InputDecorator, 'Räume'), findsOneWidget);
        expect(find.text('Eines davon'), findsOneWidget);

        await tester.tap(find.text('Nicht'));
        await tester.pumpAndSettle();
        expect(find.text('Keines davon'), findsOneWidget);
        expect(find.text('Eines davon'), findsNothing);
      },
    );

    testWidgets(
      'when a persons multi-select field is used, then Verdächtiger replaces '
      'named persons and the edited character is excluded',
      (tester) async {
        final strategy = FakeConditionStrategy(
          label: 'Personentest',
          fields: (_, _) => const [
            PersonsField(selectionMode: MultiSelectMode.all),
          ],
          buildCondition: (state, _) => state.persons.isEmpty
              ? null
              : AloneWithCondition(
                  persons: state.persons.toList(),
                  isNegated: false,
                ),
        );
        await openDialog(tester, strategies: [strategy]);
        await addCondition(tester);
        await choose(tester, 'Bedingung', 'Personentest');

        expect(find.widgetWithText(FilterChip, 'Anton'), findsNothing);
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
      },
    );

    testWidgets(
      'when a gender chip is selected, then it stands alone beside named '
      'persons',
      (tester) async {
        final strategy = FakeConditionStrategy(
          label: 'Personentest',
          fields: (_, _) => const [
            PersonsField(selectionMode: MultiSelectMode.all),
          ],
          buildCondition: (state, _) => state.persons.isEmpty
              ? null
              : AloneWithCondition(
                  persons: state.persons.toList(),
                  isNegated: false,
                ),
        );
        await openDialog(tester, strategies: [strategy]);
        await addCondition(tester);
        await choose(tester, 'Bedingung', 'Personentest');

        expect(find.widgetWithText(FilterChip, 'Mann'), findsOneWidget);
        expect(find.widgetWithText(FilterChip, 'Frau'), findsOneWidget);

        await tester.tap(find.widgetWithText(FilterChip, 'Bianka'));
        await tester.tap(find.widgetWithText(FilterChip, 'Frau'));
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
            AloneWithCondition(
              persons: [AnyPersonOfGender(Gender.woman)],
              isNegated: false,
            ),
          ]),
        );
      },
    );

    testWidgets(
      'when a named person is selected, then it replaces a gender chip',
      (tester) async {
        final strategy = FakeConditionStrategy(
          label: 'Personentest',
          fields: (_, _) => const [
            PersonsField(selectionMode: MultiSelectMode.all),
          ],
          buildCondition: (state, _) => state.persons.isEmpty
              ? null
              : AloneWithCondition(
                  persons: state.persons.toList(),
                  isNegated: false,
                ),
        );
        await openDialog(tester, strategies: [strategy]);
        await addCondition(tester);
        await choose(tester, 'Bedingung', 'Personentest');

        await tester.tap(find.widgetWithText(FilterChip, 'Mann'));
        await tester.tap(find.widgetWithText(FilterChip, 'Bianka'));
        await tester.pumpAndSettle();

        expect(
          tester
              .widget<FilterChip>(find.widgetWithText(FilterChip, 'Mann'))
              .selected,
          isFalse,
        );
        await confirmCondition(tester);
        await tester.tap(find.text('Übernehmen'));
        await tester.pumpAndSettle();

        expect(
          (await editedClue)?.clue,
          const Clue([
            AloneWithCondition(persons: [NamedPerson(1)], isNegated: false),
          ]),
        );
      },
    );

    testWidgets(
      'when flags vary by toggle and forbid combining unique with negated, '
      'then switches enforce visibility, mutual exclusion, and reset on change',
      (tester) async {
        final strategy = FakeConditionStrategy(
          label: 'Flaggentest',
          toggles: (_) => const [
            ConditionToggle(
              id: 'variant',
              options: [
                ConditionToggleOption(id: 'exclusive', label: 'Exklusiv'),
                ConditionToggleOption(id: 'uniqueOnly', label: 'Nur einzig'),
              ],
            ),
          ],
          flags: (state) =>
              state.toggleValue('variant', 'exclusive') == 'uniqueOnly'
              ? const ConditionFlags(canBeUnique: true, canBeNegated: false)
              : const ConditionFlags(
                  canBeUnique: true,
                  canBeNegated: true,
                  canBeUniqueAndNegated: false,
                ),
          buildCondition: (_, _) => null,
        );
        await openDialog(tester, strategies: [strategy]);
        await addCondition(tester);
        await choose(tester, 'Bedingung', 'Flaggentest');

        final applyButton = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Übernehmen').last,
        );
        expect(applyButton.onPressed, isNull);

        await tester.tap(find.text('Einzigartig'));
        await tester.pumpAndSettle();
        expect(negatedSwitch(tester).onChanged, isNull);

        await tester.tap(find.text('Einzigartig'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Nicht'));
        await tester.pumpAndSettle();
        expect(uniqueSwitch(tester).onChanged, isNull);

        await tester.tap(find.text('Nur einzig'));
        await tester.pumpAndSettle();
        expect(find.text('Nicht'), findsNothing);

        await tester.tap(find.text('Exklusiv'));
        await tester.pumpAndSettle();
        expect(negatedSwitch(tester).value, isFalse);
      },
    );

    testWidgets(
      'given an existing condition, when edited, then its matching strategy, '
      'toggle state, and values are prefilled and round-trip cleanly',
      (tester) async {
        final strategy = FakeConditionStrategy(
          label: 'Linien',
          toggles: (_) => const [
            ConditionToggle(
              id: 'axis',
              options: [
                ConditionToggleOption(id: 'row', label: 'Zeile'),
                ConditionToggleOption(id: 'column', label: 'Spalte'),
              ],
            ),
          ],
          fields: (state, context) => [
            LineNumberField(
              lineCount: state.toggleValue('axis', 'row') == 'column'
                  ? context.columnCount
                  : context.rowCount,
            ),
          ],
          flags: (_) => const ConditionFlags(canBeNegated: true),
          acceptsCondition: (condition) =>
              condition is InRowCondition || condition is InColumnCondition,
          readCondition: (condition) => switch (condition) {
            InColumnCondition(:final column, :final isNegated) =>
              ConditionFormState(
                toggles: const {'axis': 'column'},
                lineIndex: column,
                isNegated: isNegated,
              ),
            InRowCondition(:final row, :final isNegated) => ConditionFormState(
              toggles: const {'axis': 'row'},
              lineIndex: row,
              isNegated: isNegated,
            ),
            _ => const ConditionFormState(),
          },
          buildCondition: (state, _) {
            final index = state.lineIndex;
            if (index == null) return null;
            return state.toggleValue('axis', 'row') == 'column'
                ? InColumnCondition(column: index, isNegated: state.isNegated)
                : InRowCondition(row: index, isNegated: state.isNegated);
          },
        );
        await openDialog(
          tester,
          strategies: [strategy],
          clue: const Clue([InColumnCondition(column: 2, isNegated: true)]),
        );

        await tester.tap(find.byType(ListTile));
        await tester.pumpAndSettle();

        expect(negatedSwitch(tester).value, isTrue);
        await choose(tester, 'Nummer', '4');
        await confirmCondition(tester);
        await tester.tap(find.text('Übernehmen'));
        await tester.pumpAndSettle();

        expect(
          (await editedClue)?.clue,
          const Clue([InColumnCondition(column: 3, isNegated: true)]),
        );
      },
    );

    testWidgets(
      'when removing, cancelling the form, or cancelling the dialog, then '
      'dialog size is kept and changes apply only on confirm',
      (tester) async {
        final strategy = FakeConditionStrategy(
          label: 'Wand',
          acceptsCondition: (condition) => condition is AtAreaEdgeCondition,
          readCondition: (_) => const ConditionFormState(),
          buildCondition: (_, _) =>
              const AtAreaEdgeCondition(isUnique: false, isNegated: false),
        );
        const initialClue = Clue([
          AtAreaEdgeCondition(isUnique: false, isNegated: false),
        ]);
        await openDialog(tester, strategies: [strategy], clue: initialClue);

        final deleteButton = tester.widget<IconButton>(
          find.widgetWithIcon(IconButton, Icons.delete_outline),
        );
        expect(
          deleteButton.color,
          Theme.of(tester.element(find.byType(ClueDialog))).colorScheme.error,
        );

        final clueSize = tester.getSize(find.byType(Dialog));
        await addCondition(tester);
        expect(tester.getSize(find.byType(Dialog)), clueSize);

        await tester.tap(find.text('Abbrechen'));
        await tester.pumpAndSettle();
        expect(find.byType(ListTile), findsOneWidget);

        await tester.tap(find.byTooltip('Bedingung entfernen'));
        await tester.pumpAndSettle();
        expect(find.byType(ListTile), findsNothing);

        await tester.tap(find.text('Abbrechen'));
        await tester.pumpAndSettle();
        expect(await editedClue, isNull);
      },
    );

    testWidgets(
      'given every editable domain condition, when opened and confirmed in '
      'the default dialog, then each condition round-trips unchanged',
      (tester) async {
        final conditions = [
          const InRowCondition(row: 1, isNegated: true),
          const InColumnCondition(column: 2, isNegated: false),
          const RowWithCondition(
            objectTypes: {ObjectType.craftingTable},
            isUnique: true,
            isNegated: false,
          ),
          const ColumnWithCondition(
            objectTypes: {ObjectType.flower, ObjectType.cactus},
            isUnique: false,
            isNegated: true,
          ),
          InRoomCondition(
            rooms: {RoomReference.of(_kitchenRoom)},
            isUnique: true,
            isNegated: false,
          ),
          const WithObjectsCondition(
            objectTypes: {ObjectType.craftingTable},
            isUnique: false,
            isNegated: true,
          ),
          const BesideCondition(
            objectTypes: {ObjectType.cactus},
            isUnique: true,
            isNegated: false,
          ),
          OnCondition(
            objectTypes: {ObjectType.flower, ObjectType.rail},
            isUnique: false,
            isNegated: true,
          ),
          InFrontOfCondition(
            objectTypes: const {ObjectType.window},
            isUnique: true,
            isNegated: false,
          ),
          AloneWithCountCondition(count: 2, isUnique: true, isNegated: false),
          const AloneWithCondition(persons: [NamedPerson(1)], isNegated: true),
          const AloneWithCondition(
            persons: [AnyPersonOfGender(Gender.woman)],
            isNegated: false,
          ),
          const DirectionCondition(
            directions: {CardinalDirection.north, CardinalDirection.east},
            person: AnySuspect(),
            isUnique: true,
          ),
          const DirectionCondition(
            directions: {CardinalDirection.north},
            person: AnyPersonOfGender(Gender.man),
            isUnique: false,
          ),
          const DirectionCondition(
            directions: {CardinalDirection.south},
            objectType: ObjectType.craftingTable,
            isUnique: false,
          ),
          const AtAreaEdgeCondition(isUnique: true, isNegated: true),
          const InAreaCornerCondition(isUnique: false, isNegated: true),
        ];

        for (final condition in conditions) {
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
                        id: anton.id,
                        name: anton.name,
                        gender: anton.gender,
                        skin: anton.skin,
                        isVictim: false,
                        clue: Clue([condition]),
                      ),
                      characters: const [anton, bianka, otto],
                      columnCount: 5,
                      rowCount: 4,
                      rooms: [_kitchenRoom, _hallRoom],
                    ),
                  ),
                  child: const Text('Öffnen'),
                ),
              ),
            ),
          );
          await tester.tap(find.text('Öffnen'));
          await tester.pumpAndSettle();

          await tester.tap(find.byType(ListTile));
          await tester.pumpAndSettle();
          await confirmCondition(tester);
          await tester.tap(find.text('Übernehmen'));
          await tester.pumpAndSettle();

          expect((await editedClue)?.clue, Clue([condition]));
        }
      },
    );

    testWidgets(
      'given the default Mit Objekten strategy, when switching relations, '
      'then Vor shows only edge objects and Neben and Auf exclude them',
      (tester) async {
        final flower = ObjectType.flower.germanNoun;
        final cactus = ObjectType.cactus.germanNoun;
        final window = ObjectType.window.germanNoun;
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
                    character: anton,
                    characters: const [anton, bianka, otto],
                    columnCount: 5,
                    rowCount: 4,
                    rooms: [_kitchenRoom, _hallRoom],
                  ),
                ),
                child: const Text('Öffnen'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Öffnen'));
        await tester.pumpAndSettle();

        await addCondition(tester);
        await choose(tester, 'Bedingung', 'Mit Objekten');

        // Im gleichen Raum: includes cell objects and edge objects.
        expect(find.widgetWithText(FilterChip, flower), findsOneWidget);
        expect(find.widgetWithText(FilterChip, cactus), findsOneWidget);
        expect(find.widgetWithText(FilterChip, window), findsOneWidget);

        // Neben: excludes edge objects.
        await tester.tap(find.text('Neben'));
        await tester.pumpAndSettle();
        expect(find.widgetWithText(FilterChip, flower), findsOneWidget);
        expect(find.widgetWithText(FilterChip, cactus), findsOneWidget);
        expect(find.widgetWithText(FilterChip, window), findsNothing);

        // Auf: occupiable only (excludes non-occupiable and edge objects).
        await tester.tap(find.text('Auf'));
        await tester.pumpAndSettle();
        expect(find.widgetWithText(FilterChip, flower), findsOneWidget);
        expect(find.widgetWithText(FilterChip, cactus), findsNothing);
        expect(find.widgetWithText(FilterChip, window), findsNothing);

        // Vor: edge objects only, with "Alle davon" / "Keines davon".
        await tester.tap(find.text('Vor'));
        await tester.pumpAndSettle();
        expect(find.widgetWithText(FilterChip, window), findsOneWidget);
        expect(find.widgetWithText(FilterChip, flower), findsNothing);
        expect(find.widgetWithText(FilterChip, cactus), findsNothing);
        expect(find.text('Alle davon'), findsOneWidget);

        await tester.tap(find.widgetWithText(FilterChip, window));
        await tester.tap(find.text('Einzigartig'));
        await tester.tap(find.text('Nicht'));
        await tester.pumpAndSettle();
        expect(find.text('Keines davon'), findsOneWidget);

        await confirmCondition(tester);
        await tester.tap(find.text('Übernehmen'));
        await tester.pumpAndSettle();

        expect(
          (await editedClue)?.clue,
          Clue([
            InFrontOfCondition(
              objectTypes: const {ObjectType.window},
              isUnique: true,
              isNegated: true,
            ),
          ]),
        );
      },
    );

    testWidgets('when adding conditions in the default dialog, then windows '
        'are selectable for Im gleichen Raum, Zeile / Spalte, and '
        'Himmelsrichtung', (tester) async {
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
                  character: anton,
                  characters: const [anton, bianka, otto],
                  columnCount: 5,
                  rowCount: 4,
                  rooms: [_kitchenRoom, _hallRoom],
                ),
              ),
              child: const Text('Öffnen'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Öffnen'));
      await tester.pumpAndSettle();

      await addCondition(tester);
      await choose(tester, 'Bedingung', 'Mit Objekten');
      await tester.tap(
        find.widgetWithText(FilterChip, ObjectType.window.germanNoun),
      );
      await tester.pumpAndSettle();
      await confirmCondition(tester);

      await addCondition(tester);
      await choose(tester, 'Bedingung', 'Zeile / Spalte');
      await tester.tap(find.text('Objekte'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FilterChip, ObjectType.window.germanNoun),
      );
      await tester.pumpAndSettle();
      await confirmCondition(tester);

      await addCondition(tester);
      await choose(tester, 'Bedingung', 'Zeile / Spalte');
      await tester.tap(find.text('Spalte'));
      await tester.tap(find.text('Objekte'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FilterChip, ObjectType.window.germanNoun),
      );
      await tester.pumpAndSettle();
      await confirmCondition(tester);

      await addCondition(tester);
      await choose(tester, 'Bedingung', 'Himmelsrichtung');
      await tester.tap(find.text('Objekt'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'Norden'));
      await tester.pumpAndSettle();
      await openOptions(tester, 'Objekt');
      expect(find.text(ObjectType.window.germanNoun), findsOneWidget);
      await tester.tap(find.text(ObjectType.window.germanNoun).last);
      await tester.pumpAndSettle();
      await confirmCondition(tester);

      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      expect(
        (await editedClue)?.clue,
        const Clue([
          WithObjectsCondition(
            objectTypes: {ObjectType.window},
            isUnique: false,
            isNegated: false,
          ),
          RowWithCondition(
            objectTypes: {ObjectType.window},
            isUnique: false,
            isNegated: false,
          ),
          ColumnWithCondition(
            objectTypes: {ObjectType.window},
            isUnique: false,
            isNegated: false,
          ),
          DirectionCondition(
            directions: {CardinalDirection.north},
            objectType: ObjectType.window,
            isUnique: false,
          ),
        ]),
      );
    });

    testWidgets(
      'given several rooms of one definition, when a room field is used, '
      'then they are offered by their numbered labels and several can be '
      'selected',
      (tester) async {
        final firstKitchen = Room(
          id: 4,
          definition: _kitchen,
          cells: const {},
          label: 'Küche 1',
          labelCells: const [],
        );
        final secondKitchen = Room(
          id: 9,
          definition: _kitchen,
          cells: const {},
          label: 'Küche 2',
          labelCells: const [],
        );
        final roomStrategy = FakeConditionStrategy(
          label: 'In Räumen',
          acceptsCondition: (condition) => condition is InRoomCondition,
          fields: (_, _) => const [
            RoomsField(selectionMode: MultiSelectMode.one),
          ],
          flags: (_) => const ConditionFlags(),
          buildCondition: (state, context) => InRoomCondition(
            rooms: {
              for (final room in context.rooms)
                if (state.roomIds.contains(room.id)) RoomReference.of(room),
            },
            isUnique: false,
            isNegated: false,
          ),
        );
        await openDialog(
          tester,
          strategies: [roomStrategy],
          rooms: [firstKitchen, secondKitchen],
        );
        await addCondition(tester);

        await choose(tester, 'Bedingung', 'In Räumen');
        await tester.tap(find.text('Küche 1'));
        await tester.tap(find.text('Küche 2'));
        await tester.pumpAndSettle();
        await confirmCondition(tester);
        await tester.tap(find.text('Übernehmen'));
        await tester.pumpAndSettle();

        final condition = (await editedClue)?.clue.conditions.single;
        expect(
          condition,
          InRoomCondition(
            rooms: {
              RoomReference.of(firstKitchen),
              RoomReference.of(secondKitchen),
            },
            isUnique: false,
            isNegated: false,
          ),
        );
      },
    );

    group('condition diagnostics', () {
      const firstCondition = AtAreaEdgeCondition(
        isUnique: false,
        isNegated: false,
      );
      const secondCondition = InAreaCornerCondition(
        isUnique: false,
        isNegated: false,
      );

      testWidgets(
        'given a conflicting condition index, then only that row shows '
        'Widerspruch with error tint',
        (tester) async {
          await openDialog(
            tester,
            strategies: const [],
            clue: const Clue([firstCondition, secondCondition]),
            conflictingConditionIndices: const {1},
          );

          final tiles = tester
              .widgetList<ListTile>(find.byType(ListTile))
              .toList();
          final colorScheme = Theme.of(tester.element(find.byType(ClueDialog)))
              .colorScheme;

          expect(tiles[0].tileColor, isNull);
          expect(tiles[1].tileColor, colorScheme.errorContainer);
          expect(find.text('Widerspruch'), findsOneWidget);
          expect(find.text('Redundant'), findsNothing);
        },
      );

      testWidgets('given a redundant condition index, then only that row shows '
          'Redundant with a tinted background', (tester) async {
        await openDialog(
          tester,
          strategies: const [],
          clue: const Clue([firstCondition, secondCondition]),
          redundantConditionIndices: const {0},
        );

        final tiles = tester
            .widgetList<ListTile>(find.byType(ListTile))
            .toList();
        final colorScheme = Theme.of(tester.element(find.byType(ClueDialog)))
            .colorScheme;

        expect(tiles[0].tileColor, isNotNull);
        expect(tiles[0].tileColor, isNot(colorScheme.errorContainer));
        expect(tiles[1].tileColor, isNull);
        expect(find.text('Redundant'), findsOneWidget);
        expect(find.text('Widerspruch'), findsNothing);
      });

      testWidgets(
        'when an unaffected earlier condition is removed, then the diagnostic '
        'stays attached to the remaining flagged condition',
        (tester) async {
          await openDialog(
            tester,
            strategies: const [],
            clue: const Clue([firstCondition, secondCondition]),
            conflictingConditionIndices: const {1},
          );

          await tester.tap(find.byTooltip('Bedingung entfernen').first);
          await tester.pumpAndSettle();

          expect(find.byType(ListTile), findsOneWidget);
          expect(find.text('Widerspruch'), findsOneWidget);
        },
      );
    });
  });
}
