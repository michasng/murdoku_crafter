import 'dart:convert';

import '../domain/index.dart';

/// Encodes puzzles as JSON strings and decodes them back.
final class PuzzleJsonCodec {
  /// Creates the codec.
  const PuzzleJsonCodec();

  /// The version of the JSON format written by [encode].
  static const schemaVersion = 1;

  /// The JSON string for [puzzle].
  String encode(Puzzle puzzle) => jsonEncode({
    'schemaVersion': schemaVersion,
    'id': puzzle.id,
    'name': puzzle.name,
    'columnCount': puzzle.columnCount,
    'rowCount': puzzle.rowCount,
    'cells': [for (final cell in puzzle.cells) _encodeCell(cell)],
    'areaDefinitions': [
      for (final definition in puzzle.areaDefinitions)
        _encodeAreaDefinition(definition),
    ],
    'characters': [
      for (final character in puzzle.characters) _encodeCharacter(character),
    ],
    'status': puzzle.status.name,
    'solution': switch (puzzle.solution) {
      null => null,
      final solution => _encodeSolution(solution),
    },
  });

  /// The puzzle in [json]; throws a [FormatException] if [json] is not a
  /// puzzle in a supported schema version.
  Puzzle decode(String json) {
    final decoded = jsonDecode(json);
    if (decoded case {'schemaVersion': final int version}
        when version != schemaVersion) {
      throw FormatException('Unsupported schema version $version');
    }
    if (decoded
        case {
          'schemaVersion': schemaVersion,
          'id': final String id,
          'name': final String name,
          'columnCount': final int columnCount,
          'rowCount': final int rowCount,
          'cells': final List<Object?> cells,
          'areaDefinitions': final List<Object?> areaDefinitions,
          'characters': final List<Object?> characters,
          'status': final String status,
          'solution': final Object? solution,
        }
        when cells.length == columnCount * rowCount) {
      return Puzzle(
        id: id,
        name: name,
        columnCount: columnCount,
        rowCount: rowCount,
        cells: cells.map(_decodeCell).toList(),
        areaDefinitions: areaDefinitions.map(_decodeAreaDefinition).toList(),
        characters: characters.map(_decodeCharacter).toList(),
        status: _decodeEnum(PuzzleStatus.values, status),
        solution: solution == null ? null : _decodeSolution(solution),
      );
    }
    throw const FormatException('Not a puzzle');
  }

  Map<String, Object?> _encodeCell(Cell cell) => {
    'areaDefinitionId': cell.areaDefinitionId,
    'objectType': cell.objectType?.name,
    'draftCharacterId': cell.draftCharacterId,
  };

  Cell _decodeCell(Object? json) {
    if (json case {
      'areaDefinitionId': final int? areaDefinitionId,
      'objectType': final String? objectType,
      'draftCharacterId': final int? draftCharacterId,
    }) {
      return Cell(
        areaDefinitionId: areaDefinitionId,
        objectType: objectType == null
            ? null
            : _decodeEnum(ObjectType.values, objectType),
        draftCharacterId: draftCharacterId,
      );
    }
    throw const FormatException('Not a cell');
  }

  Map<String, Object?> _encodeAreaDefinition(AreaDefinition definition) => {
    'id': definition.id,
    'name': definition.name,
    'texture': definition.texture.name,
  };

  AreaDefinition _decodeAreaDefinition(Object? json) {
    if (json case {
      'id': final int id,
      'name': final String name,
      'texture': final String texture,
    }) {
      return AreaDefinition(
        id: id,
        name: name,
        texture: _decodeEnum(AreaTexture.values, texture),
      );
    }
    throw const FormatException('Not an area definition');
  }

  Map<String, Object?> _encodeCharacter(Character character) => {
    'id': character.id,
    'name': character.name,
    'avatar': character.avatar.name,
    'isVictim': character.isVictim,
    'clue': switch (character.clue) {
      null => null,
      final clue => _encodeClue(clue),
    },
  };

  Character _decodeCharacter(Object? json) {
    if (json
        case {
          'id': final int id,
          'name': final String name,
          'avatar': final String avatar,
          'isVictim': final bool isVictim,
          'clue': final Object? clue,
        }
        when name.isNotEmpty) {
      return Character(
        id: id,
        name: name,
        avatar: _decodeEnum(Avatar.values, avatar),
        isVictim: isVictim,
        clue: clue == null ? null : _decodeClue(clue),
      );
    }
    throw const FormatException('Not a character');
  }

  Map<String, Object?> _encodeClue(Clue clue) => switch (clue) {
    BesideClue(:final objectType, :final isOnlyPerson) => {
      'type': _ClueType.beside.name,
      'objectType': objectType.name,
      'isOnlyPerson': isOnlyPerson,
    },
    OnClue(:final objectType, :final isOnlyPerson) => {
      'type': _ClueType.on.name,
      'objectType': objectType.name,
      'isOnlyPerson': isOnlyPerson,
    },
    DirectionClue(:final direction, :final characterId, :final isOnlyPerson) =>
      {
        'type': _ClueType.direction.name,
        'direction': direction.name,
        'characterId': characterId,
        'isOnlyPerson': isOnlyPerson,
      },
    InRowClue(:final row) => {'type': _ClueType.inRow.name, 'row': row},
    InColumnClue(:final column) => {
      'type': _ClueType.inColumn.name,
      'column': column,
    },
    AloneClue() => {'type': _ClueType.alone.name},
    AloneWithClue(:final characterId) => {
      'type': _ClueType.aloneWith.name,
      'characterId': characterId,
    },
  };

  Clue _decodeClue(Object json) {
    if (json case {'type': final String type}) {
      final clue = switch ((_decodeEnum(_ClueType.values, type), json)) {
        (
          .beside,
          {
            'objectType': final String objectType,
            'isOnlyPerson': final bool isOnlyPerson,
          },
        ) =>
          BesideClue(
            objectType: _decodeEnum(ObjectType.values, objectType),
            isOnlyPerson: isOnlyPerson,
          ),
        (
          .on,
          {
            'objectType': final String objectType,
            'isOnlyPerson': final bool isOnlyPerson,
          },
        ) =>
          _decodeOnClue(objectType, isOnlyPerson),
        (
          .direction,
          {
            'direction': final String direction,
            'characterId': final int characterId,
            'isOnlyPerson': final bool isOnlyPerson,
          },
        ) =>
          DirectionClue(
            direction: _decodeEnum(CardinalDirection.values, direction),
            characterId: characterId,
            isOnlyPerson: isOnlyPerson,
          ),
        (.inRow, {'row': final int row}) => InRowClue(row: row),
        (.inColumn, {'column': final int column}) => InColumnClue(
          column: column,
        ),
        (.alone, _) => const AloneClue(),
        (.aloneWith, {'characterId': final int characterId}) => AloneWithClue(
          characterId: characterId,
        ),
        _ => null,
      };
      if (clue != null) return clue;
    }
    throw const FormatException('Not a clue');
  }

  OnClue _decodeOnClue(String objectType, bool isOnlyPerson) {
    final decodedObjectType = _decodeEnum(ObjectType.values, objectType);
    if (!decodedObjectType.isOccupiable) {
      throw const FormatException('Not an occupiable object');
    }
    return OnClue(objectType: decodedObjectType, isOnlyPerson: isOnlyPerson);
  }

  List<Map<String, Object?>> _encodeSolution(Solution solution) => [
    for (final MapEntry(key: characterId, value: position)
        in solution.positionsByCharacterId.entries)
      {
        'characterId': characterId,
        'column': position.column,
        'row': position.row,
      },
  ];

  Solution _decodeSolution(Object json) {
    if (json is! List<Object?>) throw const FormatException('Not a solution');
    return Solution(Map.fromEntries(json.map(_decodeSolutionEntry)));
  }

  MapEntry<int, CellPosition> _decodeSolutionEntry(Object? json) {
    if (json case {
      'characterId': final int characterId,
      'column': final int column,
      'row': final int row,
    }) {
      return MapEntry(characterId, CellPosition(column: column, row: row));
    }
    throw const FormatException('Not a solution entry');
  }

  T _decodeEnum<T extends Enum>(List<T> values, String name) =>
      values.asNameMap()[name] ??
      (throw FormatException('Unknown ${T.toString()} "$name"'));
}

enum _ClueType { beside, on, direction, inRow, inColumn, alone, aloneWith }
