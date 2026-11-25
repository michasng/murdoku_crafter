import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'clue_chip_selection.dart';
import 'clue_dialog_frame.dart';
import 'clue_dropdown.dart';
import 'clue_kind.dart';

const _fieldSpacingPixels = 16.0;

/// Creates or changes one condition of the clue of [character]; calls
/// [onApply] with the [Condition] or [onCancel] when cancelled.
class ConditionForm extends StatefulWidget {
  /// Creates the form for [character], offering the other [characters] as
  /// references, line numbers up to [columnCount] and [rowCount] and the
  /// [kinds] to choose from, starting from [initial].
  const ConditionForm({
    super.key,
    required this.onApply,
    required this.onCancel,
    required this.kinds,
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

  /// The kinds offered.
  final List<ClueKind> kinds;

  /// The condition being changed; `null` when a new one is created.
  final Condition? initial;

  @override
  State<ConditionForm> createState() => _ConditionFormState();
}

class _ConditionFormState extends State<ConditionForm> {
  ClueKind? _kind;
  Set<ObjectType> _objectTypes = {};
  Set<CardinalDirection> _directions = {};
  PersonReference? _person;
  ObjectType? _referencedObjectType;
  Set<PersonReference> _persons = {};
  Set<int> _areaIds = {};
  int? _lineIndex;
  int _otherPersonCount = 0;
  bool _isUnique = false;
  bool _isNegated = false;

  @override
  void initState() {
    super.initState();
    switch (widget.initial) {
      case BesideCondition(
        :final objectTypes,
        :final isUnique,
        :final isNegated,
      ):
        _kind = .beside;
        _objectTypes = {...objectTypes};
        _isUnique = isUnique;
        _isNegated = isNegated;
      case WithObjectsCondition(
        :final objectTypes,
        :final isUnique,
        :final isNegated,
      ):
        _kind = .withObjects;
        _objectTypes = {...objectTypes};
        _isUnique = isUnique;
        _isNegated = isNegated;
      case OnCondition(:final objectTypes, :final isUnique, :final isNegated):
        _kind = .on;
        _objectTypes = {...objectTypes};
        _isUnique = isUnique;
        _isNegated = isNegated;
      case DirectionCondition(
        :final directions,
        :final person,
        :final objectType,
        :final isUnique,
      ):
        _kind = .direction;
        _directions = {...directions};
        _person = person;
        _referencedObjectType = objectType;
        _isUnique = isUnique;
      case InRowCondition(:final row, :final isNegated):
        _kind = .inRow;
        _lineIndex = row;
        _isNegated = isNegated;
      case InColumnCondition(:final column, :final isNegated):
        _kind = .inColumn;
        _lineIndex = column;
        _isNegated = isNegated;
      case InAreaCondition(:final areas, :final isUnique, :final isNegated):
        _kind = .inArea;
        _areaIds = {for (final area in areas) area.id};
        _isUnique = isUnique;
        _isNegated = isNegated;
      case AtWallCondition(:final isUnique, :final isNegated):
        _kind = .atWall;
        _isUnique = isUnique;
        _isNegated = isNegated;
      case InCornerCondition(:final isUnique, :final isNegated):
        _kind = .inCorner;
        _isUnique = isUnique;
        _isNegated = isNegated;
      case RowWithCondition(
        :final objectTypes,
        :final isUnique,
        :final isNegated,
      ):
        _kind = .rowWith;
        _objectTypes = {...objectTypes};
        _isUnique = isUnique;
        _isNegated = isNegated;
      case ColumnWithCondition(
        :final objectTypes,
        :final isUnique,
        :final isNegated,
      ):
        _kind = .columnWith;
        _objectTypes = {...objectTypes};
        _isUnique = isUnique;
        _isNegated = isNegated;
      case AloneWithCountCondition(
        :final count,
        :final isUnique,
        :final isNegated,
      ):
        _kind = .alone;
        _otherPersonCount = count;
        _isUnique = isUnique;
        _isNegated = isNegated;
      case AloneWithCondition(:final persons, :final isNegated):
        _kind = .aloneWith;
        _persons = {...persons};
        _isNegated = isNegated;
      case _:
        break;
    }
  }

  List<ObjectType> get _objectTypeOptions => [
    for (final objectType in ObjectType.values)
      if (_kind != .on || objectType.isOccupiable) objectType,
  ];

  List<Character> get _characterOptions => [
    for (final character in widget.characters)
      if (character.id != widget.character.id) character,
  ];

  List<int> get _lineIndexOptions => List.generate(
    _kind == .inColumn ? widget.columnCount : widget.rowCount,
    (index) => index,
  );

  List<int> get _otherPersonCountOptions =>
      List.generate(_characterOptions.length + 1, (count) => count);

  int get _selectedOtherPersonCount =>
      _otherPersonCountOptions.contains(_otherPersonCount)
      ? _otherPersonCount
      : 0;

  Set<ObjectType> get _selectedObjectTypes => {
    for (final objectType in _objectTypes)
      if (_objectTypeOptions.contains(objectType)) objectType,
  };

  List<PersonReference> get _personOptions => [
    const AnySuspect(),
    for (final character in _characterOptions) NamedPerson(character.id),
  ];

  Set<PersonReference> get _selectedPersons => {
    for (final person in _personOptions)
      if (_persons.contains(person)) person,
  };

  PersonReference? get _selectedPerson =>
      _personOptions.contains(_person) ? _person : null;

  String _labelOfPerson(PersonReference person) => switch (person) {
    AnySuspect() => 'Verdächtiger',
    NamedPerson(:final characterId) =>
      _characterOptions
          .firstWhere((character) => character.id == characterId)
          .name,
  };

  Set<AreaDefinition> get _selectedAreas => {
    for (final area in widget.areaDefinitions)
      if (_areaIds.contains(area.id)) area,
  };

  int? get _selectedLineIndex =>
      _lineIndexOptions.contains(_lineIndex) ? _lineIndex : null;

  bool get _effectiveIsNegated => _kind?.canBeNegated == true && _isNegated;

  bool get _effectiveIsUnique {
    final kind = _kind;
    if (kind == null || !kind.canBeUnique || !_isUnique) return false;
    return kind.canBeUniqueAndNegated || !_effectiveIsNegated;
  }

  Condition? get _condition {
    final objectTypes = _selectedObjectTypes;
    final persons = _selectedPersons;
    final areas = _selectedAreas;
    final directions = _directions;
    final person = _selectedPerson;
    final lineIndex = _selectedLineIndex;
    return switch (_kind) {
      null => null,
      .beside when objectTypes.isNotEmpty => BesideCondition(
        objectTypes: objectTypes,
        isUnique: _effectiveIsUnique,
        isNegated: _effectiveIsNegated,
      ),
      .withObjects when objectTypes.isNotEmpty => WithObjectsCondition(
        objectTypes: objectTypes,
        isUnique: _effectiveIsUnique,
        isNegated: _effectiveIsNegated,
      ),
      .on when objectTypes.isNotEmpty => OnCondition(
        objectTypes: objectTypes,
        isUnique: _effectiveIsUnique,
        isNegated: _effectiveIsNegated,
      ),
      .inArea when areas.isNotEmpty => InAreaCondition(
        areas: {for (final area in areas) AreaReference.of(area)},
        isUnique: _effectiveIsUnique,
        isNegated: _effectiveIsNegated,
      ),
      .direction
          when directions.isNotEmpty &&
              (person != null || _referencedObjectType != null) =>
        DirectionCondition(
          directions: directions,
          person: person,
          objectType: person == null ? _referencedObjectType : null,
          isUnique: _effectiveIsUnique,
        ),
      .inRow when lineIndex != null => InRowCondition(
        row: lineIndex,
        isNegated: _effectiveIsNegated,
      ),
      .inColumn when lineIndex != null => InColumnCondition(
        column: lineIndex,
        isNegated: _effectiveIsNegated,
      ),
      .atWall => AtWallCondition(
        isUnique: _effectiveIsUnique,
        isNegated: _effectiveIsNegated,
      ),
      .inCorner => InCornerCondition(
        isUnique: _effectiveIsUnique,
        isNegated: _effectiveIsNegated,
      ),
      .rowWith when objectTypes.isNotEmpty => RowWithCondition(
        objectTypes: objectTypes,
        isUnique: _effectiveIsUnique,
        isNegated: _effectiveIsNegated,
      ),
      .columnWith when objectTypes.isNotEmpty => ColumnWithCondition(
        objectTypes: objectTypes,
        isUnique: _effectiveIsUnique,
        isNegated: _effectiveIsNegated,
      ),
      .alone => AloneWithCountCondition(
        count: _selectedOtherPersonCount,
        isUnique: _effectiveIsUnique,
        isNegated: _effectiveIsNegated,
      ),
      .aloneWith when persons.isNotEmpty => AloneWithCondition(
        persons: persons.toList(),
        isNegated: _effectiveIsNegated,
      ),
      _ => null,
    };
  }

  bool get _canChangeUnique {
    final kind = _kind;
    if (kind == null || !kind.canBeUnique) return false;
    return kind.canBeUniqueAndNegated || !_effectiveIsNegated;
  }

  bool get _canChangeNegated {
    final kind = _kind;
    if (kind == null || !kind.canBeNegated) return false;
    return kind.canBeUniqueAndNegated || !_effectiveIsUnique;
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
    if (_directions.contains(direction)) {
      return {..._directions}..remove(direction);
    }
    return {..._directions}
      ..remove(direction.opposite)
      ..add(direction);
  }

  List<ClueKind> get _kindOptions => [
    for (final kind in widget.kinds)
      if (!_isMergedAway(kind)) kind,
  ];

  bool _isMergedAway(ClueKind kind) {
    final counterpart = kind.orientationCounterpart;
    final hasCounterpart =
        counterpart != null && widget.kinds.contains(counterpart);
    if (!hasCounterpart) return false;
    return _isColumnKind(kind);
  }

  List<ClueKind> get _orientationOptions {
    final kind = _kind;
    if (kind == null) return [];
    final counterpart = kind.orientationCounterpart;
    if (counterpart == null || !widget.kinds.contains(counterpart)) return [];
    return [
      for (final option in [kind, counterpart]..sort(_byOrientation)) option,
    ];
  }

  int _byOrientation(ClueKind first, ClueKind second) =>
      (_isColumnKind(first) ? 1 : 0) - (_isColumnKind(second) ? 1 : 0);

  String _labelOfKind(ClueKind kind) {
    final counterpart = kind.orientationCounterpart;
    if (counterpart == null || widget.kinds.contains(counterpart)) {
      return kind.germanLabel;
    }
    final label = _isColumnKind(kind) ? 'Spalte' : 'Zeile';
    return kind == .rowWith || kind == .columnWith ? '$label mit' : label;
  }

  bool _isColumnKind(ClueKind kind) => kind == .inColumn || kind == .columnWith;

  void _selectOrientation(ClueKind kind) => setState(() {
    _kind = kind;
    final lineIndex = _lineIndex;
    if (lineIndex != null) {
      _lineIndex = lineIndex.clamp(0, _lineIndexOptions.length - 1);
    }
  });

  void _changeKind(ClueKind kind) => setState(() {
    _kind = kind;
    if (!kind.canBeUnique) _isUnique = false;
    if (!kind.canBeNegated) _isNegated = false;
  });

  void _apply() {
    final condition = _condition;
    if (condition == null) return;
    widget.onApply(condition);
  }

  @override
  Widget build(BuildContext context) {
    final kind = _kind;
    final isComplete = _condition != null;
    return ClueDialogFrame(
      title: 'Bedingung für ${widget.character.name}',
      body: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _fieldSpacingPixels,
          children: [
            ClueDropdown(
              label: 'Hinweis',
              value: _kindOptions.contains(kind)
                  ? kind
                  : kind?.orientationCounterpart,
              options: _kindOptions,
              labelOf: _labelOfKind,
              onChanged: _changeKind,
            ),
            if (kind != null && _orientationOptions.length > 1)
              SegmentedButton<ClueKind>(
                segments: [
                  for (final option in _orientationOptions)
                    ButtonSegment(
                      value: option,
                      label: Text(_isColumnKind(option) ? 'Spalte' : 'Zeile'),
                    ),
                ],
                selected: {kind},
                onSelectionChanged: (selection) =>
                    _selectOrientation(selection.single),
              ),
            if (kind == .beside ||
                kind == .on ||
                kind == .rowWith ||
                kind == .columnWith ||
                kind == .withObjects)
              ClueChipSelection(
                label: 'Objekt',
                selected: _selectedObjectTypes,
                options: _objectTypeOptions,
                labelOf: (objectType) => objectType.germanNoun,
                onToggled: (objectType) => setState(
                  () => _objectTypes = _toggled(_objectTypes, objectType),
                ),
              ),
            if (kind == .inArea)
              ClueChipSelection(
                label: 'Bereich',
                selected: {for (final area in _selectedAreas) area.id},
                options: [for (final area in widget.areaDefinitions) area.id],
                labelOf: (areaId) => widget.areaDefinitions
                    .firstWhere((area) => area.id == areaId)
                    .name,
                onToggled: (areaId) =>
                    setState(() => _areaIds = _toggled(_areaIds, areaId)),
              ),
            if (kind == .direction)
              ClueChipSelection(
                label: 'Himmelsrichtung',
                selected: _directions,
                options: CardinalDirection.values,
                labelOf: (direction) => direction.germanName,
                onToggled: (direction) =>
                    setState(() => _directions = _toggledDirection(direction)),
              ),
            if (kind == .alone)
              ClueDropdown(
                label: 'Andere Personen',
                value: _selectedOtherPersonCount,
                options: _otherPersonCountOptions,
                labelOf: (count) => '$count',
                onChanged: (count) => setState(() => _otherPersonCount = count),
              ),
            if (kind == .aloneWith)
              ClueChipSelection(
                label: 'Figur',
                selected: _selectedPersons,
                options: _personOptions,
                labelOf: _labelOfPerson,
                onToggled: (person) =>
                    setState(() => _persons = _toggledPerson(_persons, person)),
              ),
            if (kind == .direction)
              ClueDropdown(
                label: 'Figur',
                value: _selectedPerson,
                options: _personOptions,
                labelOf: _labelOfPerson,
                onChanged: (person) => setState(() {
                  _person = person;
                  _referencedObjectType = null;
                }),
              ),
            if (kind == .direction)
              ClueDropdown(
                label: 'Objekt',
                value: _referencedObjectType,
                options: ObjectType.values,
                labelOf: (objectType) => objectType.germanNoun,
                onChanged: (objectType) => setState(() {
                  _referencedObjectType = objectType;
                  _person = null;
                }),
              ),
            if (kind == .inRow || kind == .inColumn)
              ClueDropdown(
                label: 'Nummer',
                value: _selectedLineIndex,
                options: _lineIndexOptions,
                labelOf: (lineIndex) => '${lineIndex + 1}',
                onChanged: (lineIndex) =>
                    setState(() => _lineIndex = lineIndex),
              ),
            if (kind?.canBeUnique ?? false)
              SwitchListTile(
                title: const Text('Alleinstellungsmerkmal'),
                subtitle: const Text('Einzige Person'),
                value: _effectiveIsUnique,
                onChanged: _canChangeUnique
                    ? (isUnique) => setState(() => _isUnique = isUnique)
                    : null,
              ),
            if (kind?.canBeNegated ?? false)
              SwitchListTile(
                title: const Text('Verneinung'),
                subtitle: const Text('Nicht'),
                value: _effectiveIsNegated,
                onChanged: _canChangeNegated
                    ? (isNegated) => setState(() => _isNegated = isNegated)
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
