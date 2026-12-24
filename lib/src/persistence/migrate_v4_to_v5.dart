import 'schema_migration_registry.dart';

// Casts are unavoidable: legacy JSON is untyped and only trusted by shape.

// Area identifiers are assigned per connected region of one area definition,
// and each reference to a definition widens to all of its painted areas.
JsonObject migrateV4ToV5(JsonObject json) {
  final columnCount = json['columnCount'] as int;
  final rowCount = json['rowCount'] as int;
  final cells = [
    for (final cell in json['cells'] as List<Object?>)
      cell as Map<String, Object?>,
  ];
  final areaIdByIndex = _assignAreaIds(cells, columnCount, rowCount);
  final definitions = [
    for (final definition in json['roomDefinitions'] as List<Object?>)
      definition as Map<String, Object?>,
  ];
  final areaReferencesByDefinitionId = _areaReferencesByDefinitionId(
    cells,
    areaIdByIndex,
    definitions,
  );
  var anyConditionChanged = false;
  final persons = [
    for (final person in json['characters'] as List<Object?>)
      _migratePerson(
        person as Map<String, Object?>,
        areaReferencesByDefinitionId,
        onConditionChanged: () => anyConditionChanged = true,
      ),
  ];
  return {
    ...json,
    'cells': [
      for (final (index, cell) in cells.indexed)
        {...cell, 'roomId': areaIdByIndex[index]},
    ],
    'characters': persons,
    if (anyConditionChanged) ...{
      'status': 'unchecked',
      'solution': null,
      'difficulty': null,
    },
  };
}

List<int?> _assignAreaIds(
  List<Map<String, Object?>> cells,
  int columnCount,
  int rowCount,
) {
  final areaIdByIndex = List<int?>.filled(cells.length, null);
  var nextAreaId = 0;
  for (var start = 0; start < cells.length; start++) {
    final definitionId = cells[start]['roomDefinitionId'];
    if (definitionId == null || areaIdByIndex[start] != null) continue;
    final areaId = nextAreaId++;
    areaIdByIndex[start] = areaId;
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
        final onGrid =
            neighborColumn >= 0 &&
            neighborColumn < columnCount &&
            neighborRow >= 0 &&
            neighborRow < rowCount;
        if (!onGrid) continue;
        final neighbor = neighborRow * columnCount + neighborColumn;
        if (areaIdByIndex[neighbor] != null ||
            cells[neighbor]['roomDefinitionId'] != definitionId) {
          continue;
        }
        areaIdByIndex[neighbor] = areaId;
        pending.add(neighbor);
      }
    }
  }
  return areaIdByIndex;
}

Map<int, List<Map<String, Object?>>> _areaReferencesByDefinitionId(
  List<Map<String, Object?>> cells,
  List<int?> areaIdByIndex,
  List<Map<String, Object?>> definitions,
) {
  final areaIdsByDefinitionId = <int, List<int>>{};
  for (final (index, cell) in cells.indexed) {
    final definitionId = cell['roomDefinitionId'];
    final areaId = areaIdByIndex[index];
    if (definitionId is! int || areaId == null) continue;
    final areaIds = areaIdsByDefinitionId.putIfAbsent(definitionId, () => []);
    if (!areaIds.contains(areaId)) areaIds.add(areaId);
  }
  return {
    for (final definition in definitions)
      if (areaIdsByDefinitionId[definition['id']] case final areaIds?)
        definition['id'] as int: [
          for (final (position, areaId) in areaIds.indexed)
            {
              'id': areaId,
              'name': areaIds.length == 1
                  ? definition['name']
                  : '${definition['name']} ${position + 1}',
              'gender': definition['gender'],
            },
        ],
  };
}

Map<String, Object?> _migratePerson(
  Map<String, Object?> person,
  Map<int, List<Map<String, Object?>>> areaReferencesByDefinitionId, {
  required void Function() onConditionChanged,
}) {
  final clue = person['clue'];
  if (clue is! List<Object?>) return person;
  final conditions = <Object?>[];
  for (final condition in clue) {
    if (condition is! Map<String, Object?> || condition['type'] != 'inRoom') {
      conditions.add(condition);
      continue;
    }
    final references = [
      for (final reference in condition['rooms'] as List<Object?>)
        ...?areaReferencesByDefinitionId[(reference
            as Map<String, Object?>)['id']],
    ];
    final droppedReference = (condition['rooms'] as List<Object?>).any(
      (reference) => !areaReferencesByDefinitionId.containsKey(
        (reference as Map<String, Object?>)['id'],
      ),
    );
    if (droppedReference) onConditionChanged();
    if (references.isNotEmpty) {
      conditions.add({...condition, 'rooms': references});
    }
  }
  return {...person, 'clue': conditions};
}
