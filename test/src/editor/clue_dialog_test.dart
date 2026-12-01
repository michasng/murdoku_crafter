import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/editor/index.dart';

import 'fake_condition_strategy.dart';

const _anton = Character(
  id: 0,
  name: 'Anton',
  gender: Gender.man,
  avatar: Avatar.standard,
  isVictim: false,
);
const _bianka = Character(
  id: 1,
  name: 'Bianka',
  gender: Gender.woman,
  avatar: Avatar.standard,
  isVictim: false,
);
const _otto = Character(
  id: 2,
  name: 'Otto',
  gender: Gender.man,
  avatar: Avatar.standard,
  isVictim: true,
);
const _kitchen = AreaDefinition(
  id: 1,
  name: 'Küche',
  gender: GrammaticalGender.feminine,
  texture: AreaTexture.checkeredTiles,
);
const _hall = AreaDefinition(
  id: 2,
  name: 'Flur',
  gender: GrammaticalGender.masculine,
  texture: AreaTexture.woodPlanks,
);

void main() {
  group('ClueDialog', () {
    late Future<EditedClue?> editedClue;

    Future<void> openDialog(
      WidgetTester tester, {
      required List<ConditionStrategy> strategies,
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
                    gender: _anton.gender,
                    avatar: _anton.avatar,
                    isVictim: false,
                    clue: clue,
                  ),
                  characters: const [_anton, _bianka, _otto],
                  columnCount: 5,
                  rowCount: 4,
                  areaDefinitions: const [_kitchen, _hall],
                  strategies: strategies,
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
          acceptsCondition: (condition) => condition is AtWallCondition,
          buildCondition: (state, context) => AtWallCondition(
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
            AtWallCondition(isUnique: false, isNegated: false),
            AtWallCondition(isUnique: false, isNegated: false),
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
          acceptsCondition: (condition) => condition is AtWallCondition,
          readCondition: (_) => const ConditionFormState(),
          buildCondition: (state, context) => AtWallCondition(
            isUnique: state.isUnique,
            isNegated: state.isNegated,
          ),
        );
        final beta = FakeConditionStrategy(
          label: 'Beta',
          acceptsCondition: (condition) => condition is InCornerCondition,
          readCondition: (_) => const ConditionFormState(),
          buildCondition: (state, context) => InCornerCondition(
            isUnique: state.isUnique,
            isNegated: state.isNegated,
          ),
        );
        await openDialog(
          tester,
          strategies: [alpha, beta],
          clue: const Clue([
            AtWallCondition(isUnique: false, isNegated: false),
            InCornerCondition(isUnique: false, isNegated: false),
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

        await tester.tap(find.widgetWithText(FilterChip, 'Pflanze'));
        await tester.tap(find.widgetWithText(FilterChip, 'Stuhl'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Besetzbar'));
        await tester.pumpAndSettle();

        expect(find.widgetWithText(FilterChip, 'Pflanze'), findsNothing);
        expect(find.widgetWithText(FilterChip, 'Stuhl'), findsOneWidget);

        await tester.tap(find.text('Alle'));
        await tester.pumpAndSettle();

        expect(
          tester
              .widget<FilterChip>(find.widgetWithText(FilterChip, 'Pflanze'))
              .selected,
          isFalse,
        );
        expect(
          tester
              .widget<FilterChip>(find.widgetWithText(FilterChip, 'Stuhl'))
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
            AreasField(selectionMode: MultiSelectMode.one),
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
        expect(find.widgetWithText(InputDecorator, 'Bereiche'), findsOneWidget);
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
          acceptsCondition: (condition) => condition is AtWallCondition,
          readCondition: (_) => const ConditionFormState(),
          buildCondition: (_, _) =>
              const AtWallCondition(isUnique: false, isNegated: false),
        );
        const initialClue = Clue([
          AtWallCondition(isUnique: false, isNegated: false),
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
            objectTypes: {ObjectType.plant},
            isUnique: true,
            isNegated: false,
          ),
          const ColumnWithCondition(
            objectTypes: {ObjectType.chair, ObjectType.table},
            isUnique: false,
            isNegated: true,
          ),
          InAreaCondition(
            areas: {AreaReference.of(_kitchen)},
            isUnique: true,
            isNegated: false,
          ),
          const WithObjectsCondition(
            objectTypes: {ObjectType.plant},
            isUnique: false,
            isNegated: true,
          ),
          const BesideCondition(
            objectTypes: {ObjectType.table},
            isUnique: true,
            isNegated: false,
          ),
          OnCondition(
            objectTypes: {ObjectType.chair, ObjectType.carpet},
            isUnique: false,
            isNegated: true,
          ),
          InFrontOfCondition(
            objectTypes: const {ObjectType.window, ObjectType.door},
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
            objectType: ObjectType.plant,
            isUnique: false,
          ),
          const AtWallCondition(isUnique: true, isNegated: true),
          const InCornerCondition(isUnique: false, isNegated: true),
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
                        id: _anton.id,
                        name: _anton.name,
                        gender: _anton.gender,
                        avatar: _anton.avatar,
                        isVictim: false,
                        clue: Clue([condition]),
                      ),
                      characters: const [_anton, _bianka, _otto],
                      columnCount: 5,
                      rowCount: 4,
                      areaDefinitions: const [_kitchen, _hall],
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
      'then Vor shows only border objects and Neben and Auf exclude them',
      (tester) async {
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
                    character: _anton,
                    characters: const [_anton, _bianka, _otto],
                    columnCount: 5,
                    rowCount: 4,
                    areaDefinitions: const [_kitchen, _hall],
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

        // Im gleichen Bereich: includes cell objects and border objects.
        expect(find.widgetWithText(FilterChip, 'Stuhl'), findsOneWidget);
        expect(find.widgetWithText(FilterChip, 'Tisch'), findsOneWidget);
        expect(find.widgetWithText(FilterChip, 'Fenster'), findsOneWidget);
        expect(find.widgetWithText(FilterChip, 'Tür'), findsOneWidget);

        // Neben: excludes border objects.
        await tester.tap(find.text('Neben'));
        await tester.pumpAndSettle();
        expect(find.widgetWithText(FilterChip, 'Stuhl'), findsOneWidget);
        expect(find.widgetWithText(FilterChip, 'Tisch'), findsOneWidget);
        expect(find.widgetWithText(FilterChip, 'Fenster'), findsNothing);
        expect(find.widgetWithText(FilterChip, 'Tür'), findsNothing);

        // Auf: occupiable only (excludes non-occupiable and border objects).
        await tester.tap(find.text('Auf'));
        await tester.pumpAndSettle();
        expect(find.widgetWithText(FilterChip, 'Stuhl'), findsOneWidget);
        expect(find.widgetWithText(FilterChip, 'Tisch'), findsNothing);
        expect(find.widgetWithText(FilterChip, 'Fenster'), findsNothing);
        expect(find.widgetWithText(FilterChip, 'Tür'), findsNothing);

        // Vor: border objects only, with "Alle davon" / "Keines davon".
        await tester.tap(find.text('Vor'));
        await tester.pumpAndSettle();
        expect(find.widgetWithText(FilterChip, 'Fenster'), findsOneWidget);
        expect(find.widgetWithText(FilterChip, 'Tür'), findsOneWidget);
        expect(find.widgetWithText(FilterChip, 'Stuhl'), findsNothing);
        expect(find.widgetWithText(FilterChip, 'Tisch'), findsNothing);
        expect(find.text('Alle davon'), findsOneWidget);

        await tester.tap(find.widgetWithText(FilterChip, 'Fenster'));
        await tester.tap(find.widgetWithText(FilterChip, 'Tür'));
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
              objectTypes: const {ObjectType.window, ObjectType.door},
              isUnique: true,
              isNegated: true,
            ),
          ]),
        );
      },
    );

    testWidgets(
      'when adding conditions in the default dialog, then windows and doors '
      'are selectable for Im gleichen Bereich, Zeile / Spalte, and '
      'Himmelsrichtung',
      (tester) async {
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
                    character: _anton,
                    characters: const [_anton, _bianka, _otto],
                    columnCount: 5,
                    rowCount: 4,
                    areaDefinitions: const [_kitchen, _hall],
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
        await tester.tap(find.widgetWithText(FilterChip, 'Fenster'));
        await tester.tap(find.widgetWithText(FilterChip, 'Tür'));
        await tester.pumpAndSettle();
        await confirmCondition(tester);

        await addCondition(tester);
        await choose(tester, 'Bedingung', 'Zeile / Spalte');
        await tester.tap(find.text('Objekte'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilterChip, 'Tür'));
        await tester.pumpAndSettle();
        await confirmCondition(tester);

        await addCondition(tester);
        await choose(tester, 'Bedingung', 'Zeile / Spalte');
        await tester.tap(find.text('Spalte'));
        await tester.tap(find.text('Objekte'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilterChip, 'Fenster'));
        await tester.pumpAndSettle();
        await confirmCondition(tester);

        await addCondition(tester);
        await choose(tester, 'Bedingung', 'Himmelsrichtung');
        await tester.tap(find.text('Objekt'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilterChip, 'Norden'));
        await tester.pumpAndSettle();
        await openOptions(tester, 'Objekt');
        expect(find.text('Fenster'), findsOneWidget);
        expect(find.text('Tür'), findsOneWidget);
        await tester.tap(find.text('Fenster').last);
        await tester.pumpAndSettle();
        await confirmCondition(tester);

        await tester.tap(find.text('Übernehmen'));
        await tester.pumpAndSettle();

        expect(
          (await editedClue)?.clue,
          const Clue([
            WithObjectsCondition(
              objectTypes: {ObjectType.window, ObjectType.door},
              isUnique: false,
              isNegated: false,
            ),
            RowWithCondition(
              objectTypes: {ObjectType.door},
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
      },
    );
  });
}
