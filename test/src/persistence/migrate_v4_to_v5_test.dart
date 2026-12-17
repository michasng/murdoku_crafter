import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/persistence/index.dart';

Map<String, Object?> _cell(int? roomDefinitionId) => {
  'roomDefinitionId': roomDefinitionId,
  'objectType': null,
  'draftCharacterId': null,
};

Map<String, Object?> _definition(int id, String name) => {
  'id': id,
  'name': name,
  'texture': 'bretter_eiche',
  'gender': 'feminine',
};

Map<String, Object?> _roomReference(int id, String name) => {
  'id': id,
  'name': name,
  'gender': 'feminine',
};

Map<String, Object?> _inRoom(List<Map<String, Object?>> rooms) => {
  'type': 'inRoom',
  'rooms': rooms,
  'isUnique': false,
  'isNegated': false,
};

// Definitions: 0 "Zimmer" painted twice, 1 "Bad" painted once, 2 "Keller" unpainted.
String _v4Json(List<Map<String, Object?>> clue) => jsonEncode({
  'schemaVersion': 4,
  'id': 'puzzle-1',
  'name': 'Villa',
  'columnCount': 3,
  'rowCount': 2,
  'cells': [_cell(0), _cell(1), _cell(0), _cell(0), _cell(1), _cell(null)],
  'roomDefinitions': [
    _definition(0, 'Zimmer'),
    _definition(1, 'Bad'),
    _definition(2, 'Keller'),
  ],
  'characters': [
    {
      'id': 0,
      'name': 'Anton',
      'gender': 'man',
      'skin': 'steve',
      'isVictim': false,
      'clue': clue,
    },
    {
      'id': 1,
      'name': 'Otto',
      'gender': 'man',
      'skin': 'steve',
      'isVictim': true,
      'clue': null,
    },
  ],
  'status': 'valid',
  'solution': [
    {'characterId': 0, 'column': 0, 'row': 0},
    {'characterId': 1, 'column': 1, 'row': 1},
  ],
  'difficulty': 3,
});

void main() {
  group('migrateV4ToV5', () {
    const codec = PuzzleJsonCodec();

    Puzzle upgrade(List<Map<String, Object?>> clue) => codec.upgrade(
      OutdatedPuzzle(
        id: 'puzzle-1',
        name: 'Villa',
        schemaVersion: 4,
        upgradeable: true,
        json: _v4Json(clue),
      ),
    );

    InRoomCondition conditionOf(Puzzle puzzle) =>
        puzzle.characters.first.clue.conditions.single as InRoomCondition;

    test('assigns one room id per connected region', () {
      final puzzle = upgrade([]);

      expect(puzzle.cells.map((cell) => cell.roomId), [0, 1, 2, 0, 1, null]);
    });

    test('maps a definition reference to all its painted rooms', () {
      final puzzle = upgrade([
        _inRoom([_roomReference(0, 'Zimmer')]),
      ]);

      expect(conditionOf(puzzle).rooms.map((room) => (room.id, room.name)), [
        (0, 'Zimmer 1'),
        (2, 'Zimmer 2'),
      ]);
    });

    test('keeps the verified status when no reference is dropped', () {
      final puzzle = upgrade([
        _inRoom([_roomReference(1, 'Bad')]),
      ]);

      expect(puzzle.status, PuzzleStatus.valid);
      expect(puzzle.difficulty, 3);
    });

    test('drops references to unpainted definitions and resets the '
        'verification', () {
      final puzzle = upgrade([
        _inRoom([_roomReference(1, 'Bad'), _roomReference(2, 'Keller')]),
      ]);

      expect(conditionOf(puzzle).rooms.map((room) => room.name), ['Bad']);
      expect(puzzle.status, PuzzleStatus.unchecked);
      expect(puzzle.solution, isNull);
      expect(puzzle.difficulty, isNull);
    });

    test('drops a condition left without rooms', () {
      final puzzle = upgrade([
        _inRoom([_roomReference(2, 'Keller')]),
      ]);

      expect(puzzle.characters.first.clue, Clue.none);
      expect(puzzle.status, PuzzleStatus.unchecked);
    });
  });
}
