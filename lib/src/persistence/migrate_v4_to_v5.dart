import 'schema_migration_registry.dart';

const _inRoomTypeKey = 'inRoom';

// Casts are unavoidable: legacy JSON is untyped and only trusted by shape.

// Room identifiers are assigned per connected region of one room definition,
// and each reference to a definition widens to all of its painted rooms.
JsonObject migrateV4ToV5(JsonObject json) {
  final columnCount = json['columnCount'] as int;
  final rowCount = json['rowCount'] as int;
  final cells = [
    for (final cell in json['cells'] as List<Object?>)
      cell as Map<String, Object?>,
  ];
  final roomIdByIndex = _assignRoomIds(cells, columnCount, rowCount);
  final definitions = [
    for (final definition in json['roomDefinitions'] as List<Object?>)
      definition as Map<String, Object?>,
  ];
  final roomReferencesByDefinitionId = _roomReferencesByDefinitionId(
    cells,
    roomIdByIndex,
    definitions,
  );
  var anyConditionChanged = false;
  final characters = [
    for (final character in json['characters'] as List<Object?>)
      _migrateCharacter(
        character as Map<String, Object?>,
        roomReferencesByDefinitionId,
        onConditionChanged: () => anyConditionChanged = true,
      ),
  ];
  return {
    ...json,
    'cells': [
      for (final (index, cell) in cells.indexed)
        {...cell, 'roomId': roomIdByIndex[index]},
    ],
    'characters': characters,
    if (anyConditionChanged) ...{
      'status': 'unchecked',
      'solution': null,
      'difficulty': null,
    },
  };
}

List<int?> _assignRoomIds(
  List<Map<String, Object?>> cells,
  int columnCount,
  int rowCount,
) {
  final roomIdByIndex = List<int?>.filled(cells.length, null);
  var nextRoomId = 0;
  for (var start = 0; start < cells.length; start++) {
    final definitionId = cells[start]['roomDefinitionId'];
    if (definitionId == null || roomIdByIndex[start] != null) continue;
    final roomId = nextRoomId++;
    roomIdByIndex[start] = roomId;
    final pending = [start];
    while (pending.isNotEmpty) {
      final index = pending.removeLast();
      final column = index % columnCount;
      final row = index ~/ columnCount;
      for (final (neighborColumn, neighborRow) in [
        (column - 1, row),
        (column + 1, row),
        (column, row - 1),
        (column, row + 1),
      ]) {
        final onMap =
            neighborColumn >= 0 &&
            neighborColumn < columnCount &&
            neighborRow >= 0 &&
            neighborRow < rowCount;
        if (!onMap) continue;
        final neighbor = neighborRow * columnCount + neighborColumn;
        if (roomIdByIndex[neighbor] != null ||
            cells[neighbor]['roomDefinitionId'] != definitionId) {
          continue;
        }
        roomIdByIndex[neighbor] = roomId;
        pending.add(neighbor);
      }
    }
  }
  return roomIdByIndex;
}

Map<int, List<Map<String, Object?>>> _roomReferencesByDefinitionId(
  List<Map<String, Object?>> cells,
  List<int?> roomIdByIndex,
  List<Map<String, Object?>> definitions,
) {
  final roomIdsByDefinitionId = <int, List<int>>{};
  for (final (index, cell) in cells.indexed) {
    final definitionId = cell['roomDefinitionId'];
    final roomId = roomIdByIndex[index];
    if (definitionId is! int || roomId == null) continue;
    final roomIds = roomIdsByDefinitionId.putIfAbsent(definitionId, () => []);
    if (!roomIds.contains(roomId)) roomIds.add(roomId);
  }
  return {
    for (final definition in definitions)
      if (roomIdsByDefinitionId[definition['id']] case final roomIds?)
        definition['id'] as int: [
          for (final (position, roomId) in roomIds.indexed)
            {
              'id': roomId,
              'name': roomIds.length == 1
                  ? definition['name']
                  : '${definition['name']} ${position + 1}',
              'gender': definition['gender'],
            },
        ],
  };
}

Map<String, Object?> _migrateCharacter(
  Map<String, Object?> character,
  Map<int, List<Map<String, Object?>>> roomReferencesByDefinitionId, {
  required void Function() onConditionChanged,
}) {
  final clue = character['clue'];
  if (clue is! List<Object?>) return character;
  final conditions = <Object?>[];
  for (final condition in clue) {
    if (condition is! Map<String, Object?> ||
        condition['type'] != _inRoomTypeKey) {
      conditions.add(condition);
      continue;
    }
    final references = [
      for (final reference in condition['rooms'] as List<Object?>)
        ...?roomReferencesByDefinitionId[(reference
            as Map<String, Object?>)['id']],
    ];
    final droppedReference = (condition['rooms'] as List<Object?>).any(
      (reference) => !roomReferencesByDefinitionId.containsKey(
        (reference as Map<String, Object?>)['id'],
      ),
    );
    if (droppedReference) onConditionChanged();
    if (references.isNotEmpty) {
      conditions.add({...condition, 'rooms': references});
    }
  }
  return {...character, 'clue': conditions};
}
