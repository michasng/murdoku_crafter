import 'schema_migration_registry.dart';

const _conditionTypes = {
  'inRoom': 'inArea',
  'atWall': 'atAreaEdge',
  'inCorner': 'inAreaCorner',
};

// Only renames keys and condition types; malformed parts are left for the
// decoder to reject.
JsonObject migrateV5ToV6(JsonObject json) => {
  ..._renameKeys(json, const {
    'palette': 'colorScheme',
    'borderObjects': 'edgeObjects',
    'roomDefinitions': 'areaDefinitions',
    'characters': 'persons',
  }),
  'cells': _mapEntries(
    json['cells'],
    (cell) => _renameKeys(cell, const {
      'roomDefinitionId': 'areaDefinitionId',
      'roomId': 'areaId',
      'draftCharacterId': 'draftPersonId',
    }),
  ),
  'persons': _mapEntries(json['characters'], _migratePerson),
  'solution': _mapEntries(
    json['solution'],
    (entry) => _renameKeys(entry, const {'characterId': 'personId'}),
  ),
};

JsonObject _migratePerson(JsonObject person) => {
  ...person,
  'clue': _mapEntries(person['clue'], _migrateCondition),
};

JsonObject _migrateCondition(JsonObject condition) => {
  ..._renameKeys(condition, const {'rooms': 'areas'}),
  'type': _conditionTypes[condition['type']] ?? condition['type'],
};

JsonObject _renameKeys(JsonObject json, Map<String, String> newKeys) => {
  for (final MapEntry(:key, :value) in json.entries) newKeys[key] ?? key: value,
};

Object? _mapEntries(Object? json, JsonObject Function(JsonObject entry) map) =>
    json is List<Object?>
    ? [for (final entry in json) entry is JsonObject ? map(entry) : entry]
    : json;
