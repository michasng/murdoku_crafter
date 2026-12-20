import 'dart:convert';

import '../domain/index.dart';
import '../internal/decode_enum.dart';
import '../theme/app_palette.dart';
import 'condition_decoders.dart';
import 'migrate_v4_to_v5.dart';
import 'schema_migration_registry.dart';
import 'unreadable_puzzle.dart';

sealed class DecodedPuzzleEntry {
  const DecodedPuzzleEntry();
}

final class DecodedPuzzle extends DecodedPuzzleEntry {
  const DecodedPuzzle(this.puzzle);

  final Puzzle puzzle;

  @override
  bool operator ==(Object other) =>
      other is DecodedPuzzle && other.puzzle == puzzle;

  @override
  int get hashCode => Object.hash(DecodedPuzzle, puzzle);
}

final class DecodedUnreadablePuzzle extends DecodedPuzzleEntry {
  const DecodedUnreadablePuzzle(this.puzzle);

  final UnreadablePuzzle puzzle;

  @override
  bool operator ==(Object other) =>
      other is DecodedUnreadablePuzzle && other.puzzle == puzzle;

  @override
  int get hashCode => Object.hash(DecodedUnreadablePuzzle, puzzle);
}

final class PuzzleJsonCodec {
  const PuzzleJsonCodec({
    this.migrations = const SchemaMigrationRegistry(
      latestVersion: schemaVersion,
      steps: {4: migrateV4ToV5},
    ),
  });

  static const schemaVersion = 5;

  final SchemaMigrationRegistry migrations;

  int get latestSchemaVersion => migrations.latestVersion;

  String encode(Puzzle puzzle) => jsonEncode({
    'schemaVersion': schemaVersion,
    'id': puzzle.id,
    'name': puzzle.name,
    if (puzzle.description.isNotEmpty) 'description': puzzle.description,
    if (puzzle.palette case final palette?) 'palette': palette.name,
    'columnCount': puzzle.columnCount,
    'rowCount': puzzle.rowCount,
    'cells': [for (final cell in puzzle.cells) _encodeCell(cell)],
    if (puzzle.borderObjects.isNotEmpty)
      'borderObjects': [
        for (final MapEntry(key: edge, value: objectType)
            in puzzle.borderObjects.entries)
          _encodeBorderObject(edge, objectType),
      ],
    'roomDefinitions': [
      for (final definition in puzzle.roomDefinitions)
        _encodeRoomDefinition(definition),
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

  DecodedPuzzleEntry decodeEntry({
    required String id,
    required String rawJson,
  }) {
    final Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } on FormatException catch (error) {
      return _brokenEntry(id: id, name: id, rawJson: rawJson, error: error);
    }
    final name = _extractName(decoded) ?? id;
    if (decoded case {'schemaVersion': final int version}
        when version != schemaVersion) {
      return DecodedUnreadablePuzzle(
        migrations.supports(version)
            ? UpgradeablePuzzle(
                id: id,
                name: name,
                rawJson: rawJson,
                schemaVersion: version,
              )
            : UnsupportedVersionPuzzle(
                id: id,
                name: name,
                rawJson: rawJson,
                schemaVersion: version,
              ),
      );
    }
    try {
      return DecodedPuzzle(decode(rawJson));
    } on Object catch (error) {
      return _brokenEntry(id: id, name: name, rawJson: rawJson, error: error);
    }
  }

  Puzzle upgrade(UpgradeablePuzzle puzzle) {
    final decoded = jsonDecode(puzzle.rawJson);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Puzzle JSON is not an object');
    }
    return decode(jsonEncode(migrations.migrate(decoded)));
  }

  DecodedUnreadablePuzzle _brokenEntry({
    required String id,
    required String name,
    required String rawJson,
    required Object error,
  }) => DecodedUnreadablePuzzle(
    BrokenPuzzle(
      id: id,
      name: name,
      rawJson: rawJson,
      errorMessage: _formatErrorMessage(error),
    ),
  );

  String? _extractName(Object? decoded) {
    if (decoded case {'name': final String name} when name.trim().isNotEmpty) {
      return name;
    }
    return null;
  }

  String _formatErrorMessage(Object error) => switch (error) {
    FormatException(:final message) when message.isNotEmpty => message,
    _ => error.toString(),
  };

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
          'roomDefinitions': final List<Object?> roomDefinitions,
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
      final puzzle = Puzzle(
        id: id,
        name: name,
        description: switch (decoded) {
          {'description': final String description} => description,
          _ => '',
        },
        palette: switch (decoded) {
          {'palette': final String paletteName} =>
            AppPalette.values.asNameMap()[paletteName],
          _ => null,
        },
        columnCount: columnCount,
        rowCount: rowCount,
        cells: cells.map(_decodeCell).toList(),
        roomDefinitions: roomDefinitions.map(_decodeRoomDefinition).toList(),
        characters: characters.map(_decodeCharacter).toList(),
        status: decodedStatus,
        solution: solution == null ? null : _decodeSolution(solution),
        difficulty: difficulty,
      );
      if (decoded case {'borderObjects': final Object? borderObjects}) {
        return puzzle.copyWith(
          borderObjects: _decodeBorderObjects(borderObjects, puzzle),
        );
      }
      return puzzle;
    }
    throw const FormatException('Not a puzzle');
  }

  Map<String, Object?> _encodeBorderObject(
    BorderEdge edge,
    ObjectType objectType,
  ) => switch (edge.orientation) {
    BorderEdgeOrientation.horizontal => {
      'orientation': edge.orientation.name,
      'columnIndex': edge.column,
      'nextRowIndex': edge.row,
      'objectType': objectType.name,
    },
    BorderEdgeOrientation.vertical => {
      'orientation': edge.orientation.name,
      'nextColumnIndex': edge.column,
      'rowIndex': edge.row,
      'objectType': objectType.name,
    },
  };

  Map<BorderEdge, ObjectType> _decodeBorderObjects(
    Object? json,
    Puzzle puzzle,
  ) {
    if (json is! List<Object?>) {
      throw const FormatException('Not a borderObjects list');
    }
    final result = <BorderEdge, ObjectType>{};
    for (final entry in json) {
      final (edge, objectType) = _decodeBorderObject(entry, puzzle);
      if (result.containsKey(edge)) {
        throw FormatException('Duplicate border object at $edge');
      }
      result[edge] = objectType;
    }
    return result;
  }

  (BorderEdge, ObjectType) _decodeBorderObject(Object? json, Puzzle puzzle) {
    final BorderEdge edge;
    final String rawObjectType;
    switch (json) {
      case {
        'orientation': 'horizontal',
        'columnIndex': final int columnIndex,
        'nextRowIndex': final int nextRowIndex,
        'objectType': final String objectType,
      }:
        edge = BorderEdge.horizontal(
          columnIndex: columnIndex,
          nextRowIndex: nextRowIndex,
        );
        rawObjectType = objectType;
      case {
        'orientation': 'vertical',
        'nextColumnIndex': final int nextColumnIndex,
        'rowIndex': final int rowIndex,
        'objectType': final String objectType,
      }:
        edge = BorderEdge.vertical(
          nextColumnIndex: nextColumnIndex,
          rowIndex: rowIndex,
        );
        rawObjectType = objectType;
      default:
        throw const FormatException('Not a border object');
    }
    final objectType = decodeEnum(ObjectType.values, rawObjectType);
    if (!objectType.isBorderObject) {
      throw FormatException('Object ${objectType.name} is not a border object');
    }
    if (!edge.isWithinBounds(
      columnCount: puzzle.columnCount,
      rowCount: puzzle.rowCount,
    )) {
      throw FormatException('Border object edge $edge is out of bounds');
    }
    if (!edge.isWallOn(puzzle)) {
      throw FormatException('Border object edge $edge is not a wall');
    }
    return (edge, objectType);
  }

  Map<String, Object?> _encodeCell(Cell cell) => {
    'roomDefinitionId': cell.roomDefinitionId,
    'roomId': cell.roomId,
    'objectType': cell.objectType?.name,
    if (cell.objectVariant case final variant?) 'objectVariant': variant.id,
    if (cell.objectOrientation case final orientation?)
      'orientation': orientation.name,
    'partIndex': ?cell.objectPartIndex,
    'draftCharacterId': cell.draftCharacterId,
  };

  Cell _decodeCell(Object? json) {
    if (json case {
      'roomDefinitionId': final int? roomDefinitionId,
      'roomId': final int? roomId,
      'objectType': final String? objectType,
      'draftCharacterId': final int? draftCharacterId,
    }) {
      if ((roomDefinitionId == null) != (roomId == null)) {
        throw const FormatException(
          'A cell has a room definition and a room, or neither',
        );
      }
      final decodedObjectType = objectType == null
          ? null
          : decodeEnum(ObjectType.values, objectType);
      if (decodedObjectType != null && decodedObjectType.isBorderObject) {
        throw FormatException(
          'Border object ${decodedObjectType.name} cannot sit on a cell',
        );
      }
      final objectVariant = _decodeObjectVariant(json, decodedObjectType);
      if (decodedObjectType == null ||
          !(objectVariant ?? decodedObjectType.defaultVariant).isMultiCell) {
        return Cell(
          roomDefinitionId: roomDefinitionId,
          roomId: roomId,
          objectType: decodedObjectType,
          objectVariant: objectVariant,
          draftCharacterId: draftCharacterId,
        );
      }
      final (:orientation, :partIndex) = _decodeMultiCellMetadata(
        json,
        decodedObjectType,
        objectVariant ?? decodedObjectType.defaultVariant,
      );
      return Cell(
        roomDefinitionId: roomDefinitionId,
        roomId: roomId,
        objectType: decodedObjectType,
        objectVariant: objectVariant,
        objectOrientation: orientation,
        objectPartIndex: partIndex,
        draftCharacterId: draftCharacterId,
      );
    }
    throw const FormatException('Not a cell');
  }

  ObjectVariant? _decodeObjectVariant(
    Map<Object?, Object?> json,
    ObjectType? objectType,
  ) {
    if (objectType == null || json['objectVariant'] == null) return null;
    final id = json['objectVariant'];
    final variant = id is String ? objectType.variantWithId(id) : null;
    if (variant == null) {
      throw FormatException(
        'Unknown variant "$id" of object ${objectType.name}',
      );
    }
    return objectType.storedVariant(variant);
  }

  ({CardinalDirection orientation, int partIndex}) _decodeMultiCellMetadata(
    Object json,
    ObjectType objectType,
    ObjectVariant variant,
  ) {
    if (json case {
      'orientation': final String orientation,
      'partIndex': final int partIndex,
    }) {
      final decodedOrientation = decodeEnum(
        CardinalDirection.values,
        orientation,
      );
      if (partIndex < 0 || partIndex >= variant.footprint.length) {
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

  Map<String, Object?> _encodeRoomDefinition(RoomDefinition definition) => {
    'id': definition.id,
    'name': definition.name,
    'texture': definition.texture.fileName,
    'gender': definition.gender.name,
  };

  RoomDefinition _decodeRoomDefinition(Object? json) {
    if (json case {
      'id': final int id,
      'name': final String name,
      'texture': final String texture,
      'gender': final String gender,
    }) {
      return RoomDefinition(
        id: id,
        name: name,
        texture: RoomTexture(texture),
        gender: decodeEnum(GrammaticalGender.values, gender),
      );
    }
    throw const FormatException('Not a room definition');
  }

  Map<String, Object?> _encodeCharacter(Character character) => {
    'id': character.id,
    'name': character.name,
    'gender': character.gender.name,
    'skin': character.skin.fileName,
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
          'isVictim': final bool isVictim,
          'clue': final Object? clue,
        }
        when name.isNotEmpty) {
      return Character(
        id: id,
        name: name,
        gender: decodeEnum(Gender.values, gender),
        skin: _decodeSkin(json),
        isVictim: isVictim,
        clue: isVictim ? Clue.victim : _decodeClue(clue),
      );
    }
    throw const FormatException('Not a character');
  }

  Skin _decodeSkin(Object? characterJson) => switch (characterJson) {
    {'skin': final String fileName} => Skin(fileName),
    _ => Skin.defaultSkin,
  };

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
