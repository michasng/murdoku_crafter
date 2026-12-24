import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/persistence/index.dart';
import 'package:murdoku_crafter/src/theme/index.dart';

Map<String, Object?> _cell(int? draftPersonId) => {
  'roomDefinitionId': 0,
  'roomId': 0,
  'objectType': null,
  'draftCharacterId': draftPersonId,
};

final _v5Json = jsonEncode({
  'schemaVersion': 5,
  'id': 'puzzle-1',
  'name': 'Villa',
  'palette': 'sageOat',
  'columnCount': 2,
  'rowCount': 2,
  'cells': [_cell(1), _cell(null), _cell(null), _cell(null)],
  'borderObjects': [
    {
      'orientation': 'horizontal',
      'columnIndex': 0,
      'nextRowIndex': 0,
      'objectType': 'window',
    },
  ],
  'roomDefinitions': [
    {'id': 0, 'name': 'Bad', 'texture': 'bretter_eiche', 'gender': 'neuter'},
  ],
  'characters': [
    {
      'id': 0,
      'name': 'Anton',
      'gender': 'man',
      'skin': 'steve',
      'isVictim': false,
      'clue': [
        {
          'type': 'inRoom',
          'rooms': [
            {'id': 0, 'name': 'Bad', 'gender': 'neuter'},
          ],
          'isUnique': true,
          'isNegated': false,
        },
        {'type': 'atWall', 'isUnique': false, 'isNegated': true},
        {'type': 'inCorner', 'isUnique': true, 'isNegated': false},
      ],
    },
    {
      'id': 1,
      'name': 'Otto',
      'gender': 'man',
      'skin': 'steve',
      'isVictim': true,
      'clue': <Object?>[],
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
  group('migrateV5ToV6', () {
    const codec = PuzzleJsonCodec();
    late Puzzle puzzle;

    setUp(() {
      puzzle = codec.upgrade(
        UpgradeablePuzzle(
          id: 'puzzle-1',
          name: 'Villa',
          schemaVersion: 5,
          rawJson: _v5Json,
        ),
      );
    });

    test('keeps the cells', () {
      expect(
        puzzle.cells.first,
        const Cell(areaDefinitionId: 0, areaId: 0, draftPersonId: 1),
      );
    });

    test('keeps the area definitions, persons and edge objects', () {
      expect(puzzle.areaDefinitions.map((definition) => definition.name), [
        'Bad',
      ]);
      expect(puzzle.persons.map((person) => person.name), ['Anton', 'Otto']);
      expect(puzzle.edgeObjects, {
        const CellEdge.horizontal(columnIndex: 0, nextRowIndex: 0):
            ObjectType.window,
      });
    });

    test('keeps the color scheme', () {
      expect(puzzle.colorScheme, AppColorScheme.sageOat);
    });

    test('keeps the renamed conditions', () {
      expect(puzzle.persons.first.clue.conditions, [
        InAreaCondition(
          areas: {
            const AreaReference(
              id: 0,
              name: 'Bad',
              gender: GrammaticalGender.neuter,
            ),
          },
          isUnique: true,
          isNegated: false,
        ),
        const AtAreaEdgeCondition(isUnique: false, isNegated: true),
        const InAreaCornerCondition(isUnique: true, isNegated: false),
      ]);
    });

    test('preserves status, solution and difficulty', () {
      expect(puzzle.status, PuzzleStatus.valid);
      expect(
        puzzle.solution,
        const Solution({
          0: CellPosition(column: 0, row: 0),
          1: CellPosition(column: 1, row: 1),
        }),
      );
      expect(puzzle.difficulty, 3);
    });
  });
}
