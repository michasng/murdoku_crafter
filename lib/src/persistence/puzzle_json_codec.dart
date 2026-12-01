import 'dart:convert';

import '../domain/index.dart';
import '../internal/decode_enum.dart';
import 'condition_decoders.dart';

/// Encodes puzzles as JSON strings and decodes them back.
final class PuzzleJsonCodec {
  /// Creates the codec.
  const PuzzleJsonCodec();

  /// The version of the JSON format written by [encode].
  static const schemaVersion = 3;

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
    'difficulty': puzzle.difficulty,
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
          'difficulty': final int? difficulty,
        }
        when cells.length == columnCount * rowCount) {
      final decodedStatus = decodeEnum(PuzzleStatus.values, status);
      if (decodedStatus == PuzzleStatus.valid && difficulty == null) {
        throw const FormatException('A valid puzzle needs a difficulty');
      }
      return Puzzle(
        id: id,
        name: name,
        columnCount: columnCount,
        rowCount: rowCount,
        cells: cells.map(_decodeCell).toList(),
        areaDefinitions: areaDefinitions.map(_decodeAreaDefinition).toList(),
        characters: characters.map(_decodeCharacter).toList(),
        status: decodedStatus,
        solution: solution == null ? null : _decodeSolution(solution),
        difficulty: difficulty,
      );
    }
    throw const FormatException('Not a puzzle');
  }

  Map<String, Object?> _encodeCell(Cell cell) => {
    'areaDefinitionId': cell.areaDefinitionId,
    'objectType': cell.objectType?.name,
    if (cell.objectOrientation case final orientation?)
      'orientation': orientation.name,
    'partIndex': ?cell.objectPartIndex,
    'draftCharacterId': cell.draftCharacterId,
  };

  Cell _decodeCell(Object? json) {
    if (json case {
      'areaDefinitionId': final int? areaDefinitionId,
      'objectType': final String? objectType,
      'draftCharacterId': final int? draftCharacterId,
    }) {
      final decodedObjectType = objectType == null
          ? null
          : decodeEnum(ObjectType.values, objectType);
      if (decodedObjectType == null || !decodedObjectType.isMultiCell) {
        return Cell(
          areaDefinitionId: areaDefinitionId,
          objectType: decodedObjectType,
          draftCharacterId: draftCharacterId,
        );
      }
      final (:orientation, :partIndex) = _decodeMultiCellMetadata(
        json,
        decodedObjectType,
      );
      return Cell(
        areaDefinitionId: areaDefinitionId,
        objectType: decodedObjectType,
        objectOrientation: orientation,
        objectPartIndex: partIndex,
        draftCharacterId: draftCharacterId,
      );
    }
    throw const FormatException('Not a cell');
  }

  ({CardinalDirection orientation, int partIndex}) _decodeMultiCellMetadata(
    Object json,
    ObjectType objectType,
  ) {
    if (json case {
      'orientation': final String orientation,
      'partIndex': final int partIndex,
    }) {
      final decodedOrientation = decodeEnum(
        CardinalDirection.values,
        orientation,
      );
      if (partIndex < 0 || partIndex >= objectType.footprint.length) {
        throw FormatException(
          'Part index $partIndex out of range for ${objectType.name}',
        );
      }
      return (orientation: decodedOrientation, partIndex: partIndex);
    }
    throw FormatException(
      'Multi-cell object ${objectType.name} requires orientation and partIndex',
    );
  }

  Map<String, Object?> _encodeAreaDefinition(AreaDefinition definition) => {
    'id': definition.id,
    'name': definition.name,
    'texture': definition.texture.name,
    'gender': definition.gender.name,
  };

  AreaDefinition _decodeAreaDefinition(Object? json) {
    if (json case {
      'id': final int id,
      'name': final String name,
      'texture': final String texture,
      'gender': final String gender,
    }) {
      return AreaDefinition(
        id: id,
        name: name,
        texture: decodeEnum(AreaTexture.values, texture),
        gender: decodeEnum(GrammaticalGender.values, gender),
      );
    }
    throw const FormatException('Not an area definition');
  }

  Map<String, Object?> _encodeCharacter(Character character) => {
    'id': character.id,
    'name': character.name,
    'gender': character.gender.name,
    'avatar': character.avatar.name,
    'isVictim': character.isVictim,
    'clue': character.isVictim
        ? const <Object?>[]
        : _encodeClue(character.clue),
  };

  Character _decodeCharacter(Object? json) {
    if (json
        case {
          'id': final int id,
          'name': final String name,
          'gender': final String gender,
          'avatar': final String avatar,
          'isVictim': final bool isVictim,
          'clue': final Object? clue,
        }
        when name.isNotEmpty) {
      return Character(
        id: id,
        name: name,
        gender: decodeEnum(Gender.values, gender),
        avatar: decodeEnum(Avatar.values, avatar),
        isVictim: isVictim,
        clue: isVictim ? Clue.victim : _decodeClue(clue),
      );
    }
    throw const FormatException('Not a character');
  }

  List<Map<String, Object?>> _encodeClue(Clue clue) => [
    for (final condition in clue.conditions) condition.toJson(),
  ];

  Clue _decodeClue(Object? json) {
    if (json is! List<Object?>) throw const FormatException('Not a clue');
    final conditions = json.map(_decodeCondition).toList();
    final types = conditions.map((condition) => condition.type);
    if (types.toSet().length != conditions.length) {
      throw const FormatException('A clue repeats a kind of condition');
    }
    return Clue(conditions);
  }

  Condition _decodeCondition(Object? json) {
    if (json case {'type': final String type}
        when json is Map<String, Object?>) {
      final decoder = conditionDecoders[type];
      if (decoder != null) return decoder(json);
    }
    throw const FormatException('Not a condition');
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
}
