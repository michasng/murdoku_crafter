import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../editor/condition_strategy/index.dart';
import 'clue_chip_selection.dart';
import 'clue_dialog_frame.dart';
import 'clue_dropdown.dart';

const _fieldSpacingPixels = 16.0;

/// Creates or changes one condition of the clue of [character]; calls
/// [onApply] with the [Condition] or [onCancel] when cancelled.
class ConditionForm extends StatefulWidget {
  /// Creates the form for [character], offering [strategies] to choose from,
  /// starting from [initial].
  const ConditionForm({
    super.key,
    required this.onApply,
    required this.onCancel,
    required this.strategies,
    this.initial,
    required this.character,
    required this.characters,
    required this.columnCount,
    required this.rowCount,
    this.areaDefinitions = const [],
  });

  /// The character whose clue is edited.
  final Character character;

  /// The whole cast, including the victim.
  final List<Character> characters;

  /// The number of columns of the map.
  final int columnCount;

  /// The number of rows of the map.
  final int rowCount;

  /// The area definitions of the map.
  final List<AreaDefinition> areaDefinitions;

  /// Called with the finished condition.
  final ValueChanged<Condition> onApply;

  /// Called when the form is abandoned.
  final VoidCallback onCancel;

  /// The condition strategies offered in the dropdown.
  final List<ConditionStrategy> strategies;

  /// The condition being changed; `null` when a new one is created.
  final Condition? initial;

  @override
  State<ConditionForm> createState() => _ConditionFormState();
}

class _ConditionFormState extends State<ConditionForm> {
  ConditionStrategy? _strategy;
  ConditionFormState _state = const ConditionFormState();

  ConditionFormContext get _context => ConditionFormContext(
    character: widget.character,
    characters: widget.characters,
    columnCount: widget.columnCount,
    rowCount: widget.rowCount,
    areaDefinitions: widget.areaDefinitions,
  );

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    if (initial == null) return;
    for (final strategy in widget.strategies) {
      if (strategy.accepts(initial)) {
        _strategy = strategy;
        _state = _sanitized(strategy, strategy.readFrom(initial));
        break;
      }
    }
  }

  ConditionFormState _sanitized(
    ConditionStrategy strategy,
    ConditionFormState state,
  ) {
    var next = state;
    final toggles = strategy.togglesFor(next);
    final updatedToggles = {...next.toggles};
    for (final toggle in toggles) {
      if (toggle.options.isEmpty) continue;
      final current = updatedToggles[toggle.id];
      final isValid =
          current != null &&
          toggle.options.any((option) => option.id == current);
      if (!isValid) {
        updatedToggles[toggle.id] = toggle.options.first.id;
      }
    }
    next = next.copyWith(toggles: updatedToggles);

    final flags = strategy.flagsFor(next);
    final isUnique = flags.canBeUnique && next.isUnique;
    var isNegated = flags.canBeNegated && next.isNegated;
    if (!flags.canBeUniqueAndNegated && isUnique && isNegated) {
      isNegated = false;
    }
    next = next.copyWith(isUnique: isUnique, isNegated: isNegated);

    for (final field in strategy.fieldsFor(next, _context)) {
      switch (field) {
        case ObjectsField(occupiableOnly: true):
          next = next.copyWith(
            objectTypes: {
              for (final objectType in next.objectTypes)
                if (objectType.isOccupiable) objectType,
            },
          );
        case LineNumberField(:final lineCount):
          final lineIndex = next.lineIndex;
          if (lineIndex != null) {
            next = lineCount <= 0
                ? next.copyWith(clearLineIndex: true)
                : next.copyWith(lineIndex: lineIndex.clamp(0, lineCount - 1));
          }
        case OtherPersonCountField():
          next = next.copyWith(
            otherPersonCount: next.otherPersonCount.clamp(
              0,
              _context.otherCharacters.length,
            ),
          );
        case ObjectsField() ||
            AreasField() ||
            PersonsField() ||
            DirectionsField() ||
            PersonField() ||
            ObjectField():
          break;
      }
    }
    return next;
  }

  String _labelOfPerson(PersonReference person) => switch (person) {
    AnySuspect() => 'Verdächtiger',
    NamedPerson(:final characterId) =>
      _context.otherCharacters
          .firstWhere((character) => character.id == characterId)
          .name,
  };

  String _selectionHint(MultiSelectMode mode, bool isNegated) {
    if (isNegated) return 'Keines davon';
    return switch (mode) {
      MultiSelectMode.all => 'Alle davon',
      MultiSelectMode.one => 'Eines davon',
    };
  }

  Set<T> _toggled<T>(Set<T> selection, T option) => selection.contains(option)
      ? ({...selection}..remove(option))
      : {...selection, option};

  Set<PersonReference> _toggledPerson(
    Set<PersonReference> selection,
    PersonReference person,
  ) {
    if (selection.contains(person)) return {...selection}..remove(person);
    if (person is AnySuspect) return {person};
    return {...selection.whereType<NamedPerson>(), person};
  }

  Set<CardinalDirection> _toggledDirection(CardinalDirection direction) {
    if (_state.directions.contains(direction)) {
      return {..._state.directions}..remove(direction);
    }
    return {..._state.directions}
      ..remove(direction.opposite)
      ..add(direction);
  }

  void _changeStrategy(ConditionStrategy strategy) => setState(() {
    _strategy = strategy;
    _state = _sanitized(strategy, _state);
  });

  void _changeToggle(String toggleId, String optionId) {
    final strategy = _strategy;
    if (strategy == null) return;
    setState(() {
      _state = _sanitized(strategy, _state.withToggle(toggleId, optionId));
    });
  }

  void _apply() {
    final condition = _strategy?.build(_state, _context);
    if (condition == null) return;
    widget.onApply(condition);
  }

  Widget _buildField(ConditionField field, bool isNegated) => switch (field) {
    ObjectsField(:final label, :final selectionMode, :final occupiableOnly) =>
      ClueChipSelection<ObjectType>(
        label: label,
        selectionHint: _selectionHint(selectionMode, isNegated),
        selected: {
          for (final objectType in _state.objectTypes)
            if (!occupiableOnly || objectType.isOccupiable) objectType,
        },
        options: [
          for (final objectType in ObjectType.values)
            if (!occupiableOnly || objectType.isOccupiable) objectType,
        ],
        labelOf: (objectType) => objectType.germanNoun,
        onToggled: (objectType) => setState(
          () => _state = _state.copyWith(
            objectTypes: _toggled(_state.objectTypes, objectType),
          ),
        ),
      ),
    AreasField(:final label, :final selectionMode) => ClueChipSelection<int>(
      label: label,
      selectionHint: _selectionHint(selectionMode, isNegated),
      selected: {
        for (final area in _context.areaDefinitions)
          if (_state.areaIds.contains(area.id)) area.id,
      },
      options: [for (final area in _context.areaDefinitions) area.id],
      labelOf: (areaId) =>
          _context.areaDefinitions.firstWhere((area) => area.id == areaId).name,
      onToggled: (areaId) => setState(
        () =>
            _state = _state.copyWith(areaIds: _toggled(_state.areaIds, areaId)),
      ),
    ),
    PersonsField(:final label, :final selectionMode) =>
      ClueChipSelection<PersonReference>(
        label: label,
        selectionHint: _selectionHint(selectionMode, isNegated),
        selected: {
          for (final person in _context.personOptions)
            if (_state.persons.contains(person)) person,
        },
        options: _context.personOptions,
        labelOf: _labelOfPerson,
        onToggled: (person) => setState(
          () => _state = _state.copyWith(
            persons: _toggledPerson(_state.persons, person),
          ),
        ),
      ),
    DirectionsField(:final label) => ClueChipSelection<CardinalDirection>(
      label: label,
      selected: _state.directions,
      options: CardinalDirection.values,
      labelOf: (direction) => direction.germanName,
      onToggled: (direction) => setState(
        () =>
            _state = _state.copyWith(directions: _toggledDirection(direction)),
      ),
    ),
    PersonField(:final label) => ClueDropdown<PersonReference>(
      label: label,
      value: _context.personOptions.contains(_state.person)
          ? _state.person
          : null,
      options: _context.personOptions,
      labelOf: _labelOfPerson,
      onChanged: (person) =>
          setState(() => _state = _state.copyWith(person: person)),
    ),
    ObjectField(:final label) => ClueDropdown<ObjectType>(
      label: label,
      value: _state.referencedObjectType,
      options: ObjectType.values,
      labelOf: (objectType) => objectType.germanNoun,
      onChanged: (objectType) => setState(
        () => _state = _state.copyWith(referencedObjectType: objectType),
      ),
    ),
    LineNumberField(:final label, :final lineCount) => ClueDropdown<int>(
      label: label,
      value: switch (_state.lineIndex) {
        final index? when index >= 0 && index < lineCount => index,
        _ => null,
      },
      options: List.generate(lineCount, (index) => index),
      labelOf: (lineIndex) => '${lineIndex + 1}',
      onChanged: (lineIndex) =>
          setState(() => _state = _state.copyWith(lineIndex: lineIndex)),
    ),
    OtherPersonCountField(:final label) => ClueDropdown<int>(
      label: label,
      value: _state.otherPersonCount.clamp(0, _context.otherCharacters.length),
      options: List.generate(
        _context.otherCharacters.length + 1,
        (count) => count,
      ),
      labelOf: (count) => '$count',
      onChanged: (count) =>
          setState(() => _state = _state.copyWith(otherPersonCount: count)),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final strategy = _strategy;
    final toggles = strategy?.togglesFor(_state) ?? const <ConditionToggle>[];
    final fields =
        strategy?.fieldsFor(_state, _context) ?? const <ConditionField>[];
    final flags = strategy?.flagsFor(_state) ?? const ConditionFlags();
    final effectiveIsNegated = flags.canBeNegated && _state.isNegated;
    final effectiveIsUnique =
        flags.canBeUnique &&
        _state.isUnique &&
        (flags.canBeUniqueAndNegated || !effectiveIsNegated);
    final canChangeUnique =
        flags.canBeUnique &&
        (flags.canBeUniqueAndNegated || !effectiveIsNegated);
    final canChangeNegated =
        flags.canBeNegated &&
        (flags.canBeUniqueAndNegated || !effectiveIsUnique);
    final isComplete = strategy?.build(_state, _context) != null;

    return ClueDialogFrame(
      title: 'Bedingung für ${widget.character.name}',
      body: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _fieldSpacingPixels,
          children: [
            ClueDropdown<ConditionStrategy>(
              label: 'Bedingung',
              value: strategy,
              options: widget.strategies,
              labelOf: (entry) => entry.label,
              onChanged: _changeStrategy,
            ),
            for (final toggle in toggles)
              if (toggle.options.length > 1)
                SegmentedButton<String>(
                  segments: [
                    for (final option in toggle.options)
                      ButtonSegment(
                        value: option.id,
                        label: Text(option.label),
                      ),
                  ],
                  selected: {
                    _state.toggleValue(toggle.id, toggle.options.first.id),
                  },
                  onSelectionChanged: (selection) =>
                      _changeToggle(toggle.id, selection.single),
                ),
            for (final field in fields) _buildField(field, effectiveIsNegated),
            if (flags.canBeUnique)
              SwitchListTile(
                title: const Text('Einzigartig'),
                subtitle: const Text('Einzige Person'),
                value: effectiveIsUnique,
                onChanged: canChangeUnique
                    ? (isUnique) => setState(
                        () => _state = _state.copyWith(isUnique: isUnique),
                      )
                    : null,
              ),
            if (flags.canBeNegated)
              SwitchListTile(
                title: const Text('Nicht'),
                value: effectiveIsNegated,
                onChanged: canChangeNegated
                    ? (isNegated) => setState(
                        () => _state = _state.copyWith(isNegated: isNegated),
                      )
                    : null,
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: widget.onCancel, child: const Text('Abbrechen')),
        FilledButton(
          onPressed: isComplete ? _apply : null,
          child: const Text('Übernehmen'),
        ),
      ],
    );
  }
}
