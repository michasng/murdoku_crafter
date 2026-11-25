import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'clue_dropdown.dart';
import 'clue_kind.dart';

const _fieldSpacingPixels = 16.0;

/// Creates or changes one condition of the clue of [character]; pops with the
/// [Condition] or `null` when cancelled.
class ConditionDialog extends StatefulWidget {
  /// Creates the dialog for [character], offering the other [characters] as
  /// references, line numbers up to [columnCount] and [rowCount] and the
  /// [kinds] to choose from, starting from [initial].
  const ConditionDialog({
    super.key,
    required this.kinds,
    this.initial,
    required this.character,
    required this.characters,
    required this.columnCount,
    required this.rowCount,
  });

  /// The character whose clue is edited.
  final Character character;

  /// The whole cast, including the victim.
  final List<Character> characters;

  /// The number of columns of the map.
  final int columnCount;

  /// The number of rows of the map.
  final int rowCount;

  /// The kinds offered.
  final List<ClueKind> kinds;

  /// The condition being changed; `null` when a new one is created.
  final Condition? initial;

  @override
  State<ConditionDialog> createState() => _ConditionDialogState();
}

class _ConditionDialogState extends State<ConditionDialog> {
  ClueKind? _kind;
  ObjectType? _objectType;
  CardinalDirection? _direction;
  int? _characterId;
  int? _lineIndex;
  bool _isOnlyPerson = false;

  @override
  void initState() {
    super.initState();
    switch (widget.initial) {
      case BesideCondition(:final objectTypes, :final isUnique):
        _kind = .beside;
        _objectType = objectTypes.firstOrNull;
        _isOnlyPerson = isUnique;
      case OnCondition(:final objectTypes, :final isUnique):
        _kind = .on;
        _objectType = objectTypes.firstOrNull;
        _isOnlyPerson = isUnique;
      case DirectionCondition(
        :final direction,
        :final characterId,
        :final isUnique,
      ):
        _kind = .direction;
        _direction = direction;
        _characterId = characterId;
        _isOnlyPerson = isUnique;
      case InRowCondition(:final row):
        _kind = .inRow;
        _lineIndex = row;
      case InColumnCondition(:final column):
        _kind = .inColumn;
        _lineIndex = column;
      case AloneWithCountCondition():
        _kind = .alone;
      case AloneWithCondition(:final referencedCharacterIds):
        _kind = .aloneWith;
        _characterId = referencedCharacterIds.firstOrNull;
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

  ObjectType? get _selectedObjectType =>
      _objectTypeOptions.contains(_objectType) ? _objectType : null;

  int? get _selectedCharacterId =>
      _characterOptions.any((character) => character.id == _characterId)
      ? _characterId
      : null;

  int? get _selectedLineIndex =>
      _lineIndexOptions.contains(_lineIndex) ? _lineIndex : null;

  bool get _effectiveIsOnlyPerson =>
      _kind?.canToggleOnlyPerson == true && _isOnlyPerson;

  Condition? get _condition {
    final objectType = _selectedObjectType;
    final direction = _direction;
    final characterId = _selectedCharacterId;
    final lineIndex = _selectedLineIndex;
    return switch (_kind) {
      null => null,
      .beside when objectType != null => BesideCondition(
        objectTypes: {objectType},
        isUnique: _effectiveIsOnlyPerson,
        isNegated: false,
      ),
      .on when objectType != null => OnCondition(
        objectTypes: {objectType},
        isUnique: _effectiveIsOnlyPerson,
        isNegated: false,
      ),
      .direction when direction != null && characterId != null =>
        DirectionCondition(
          direction: direction,
          characterId: characterId,
          isUnique: _effectiveIsOnlyPerson,
        ),
      .inRow when lineIndex != null => InRowCondition(
        row: lineIndex,
        isNegated: false,
      ),
      .inColumn when lineIndex != null => InColumnCondition(
        column: lineIndex,
        isNegated: false,
      ),
      .alone => AloneWithCountCondition(
        count: 0,
        isUnique: false,
        isNegated: false,
      ),
      .aloneWith when characterId != null => AloneWithCondition(
        persons: [NamedPerson(characterId)],
        isNegated: false,
      ),
      _ => null,
    };
  }

  void _apply() {
    final condition = _condition;
    if (condition == null) return;
    Navigator.of(context).pop(condition);
  }

  @override
  Widget build(BuildContext context) {
    final kind = _kind;
    final isComplete = _condition != null;
    return AlertDialog(
      title: Text('Bedingung für ${widget.character.name}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _fieldSpacingPixels,
        children: [
          ClueDropdown(
            label: 'Hinweis',
            value: kind,
            options: widget.kinds,
            labelOf: (kind) => kind.germanLabel,
            onChanged: (kind) => setState(() => _kind = kind),
          ),
          if (kind == .beside || kind == .on)
            ClueDropdown(
              label: 'Gegenstand',
              value: _selectedObjectType,
              options: _objectTypeOptions,
              labelOf: (objectType) => objectType.germanNoun,
              onChanged: (objectType) =>
                  setState(() => _objectType = objectType),
            ),
          if (kind == .direction)
            ClueDropdown(
              label: 'Himmelsrichtung',
              value: _direction,
              options: CardinalDirection.values,
              labelOf: (direction) => direction.germanName,
              onChanged: (direction) => setState(() => _direction = direction),
            ),
          if (kind == .direction || kind == .aloneWith)
            ClueDropdown(
              label: 'Figur',
              value: _selectedCharacterId,
              options: [
                for (final character in _characterOptions) character.id,
              ],
              labelOf: (characterId) => _characterOptions
                  .firstWhere((character) => character.id == characterId)
                  .name,
              onChanged: (characterId) =>
                  setState(() => _characterId = characterId),
            ),
          if (kind == .inRow || kind == .inColumn)
            ClueDropdown(
              label: 'Nummer',
              value: _selectedLineIndex,
              options: _lineIndexOptions,
              labelOf: (lineIndex) => '${lineIndex + 1}',
              onChanged: (lineIndex) => setState(() => _lineIndex = lineIndex),
            ),
          SwitchListTile(
            title: const Text('Alleinstellungsmerkmal'),
            subtitle: const Text('Einzige Person'),
            value: _effectiveIsOnlyPerson,
            onChanged: kind?.canToggleOnlyPerson ?? false
                ? (isOnlyPerson) => setState(() => _isOnlyPerson = isOnlyPerson)
                : null,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Abbrechen'),
        ),
        FilledButton(
          onPressed: isComplete ? _apply : null,
          child: const Text('Übernehmen'),
        ),
      ],
    );
  }
}
