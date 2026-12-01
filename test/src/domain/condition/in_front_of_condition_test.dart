import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';

import '../../solver/build_test_puzzle.dart';

void main() {
  group('InFrontOfCondition', () {
    final owner = anton();
    final woman = bianka();
    final characters = [owner, woman, otto];

    MapFacts mapFactsWithBorderObjects(
      Map<BorderEdge, ObjectType> borderObjects, {
      List<String> areaRows = const ['ab', 'ab'],
    }) {
      final base = buildTestPuzzle(areaRows: areaRows, characters: characters);
      return MapFacts(base.copyWith(borderObjects: borderObjects));
    }

    Truth evaluate(
      InFrontOfCondition condition, {
      required CellPosition cell,
      required MapFacts mapFacts,
    }) => condition.evaluate(
      owner: owner,
      cell: cell,
      mapFacts: mapFacts,
      options: const {},
    );

    group('when constructed with a non-border object type', () {
      test('then an ArgumentError is thrown', () {
        expect(
          () => InFrontOfCondition(
            objectTypes: const {ObjectType.chair},
            isUnique: false,
            isNegated: false,
          ),
          throwsArgumentError,
        );
      });
    });

    group('given border objects on inner and outer walls', () {
      final facts = mapFactsWithBorderObjects({
        // Inner vertical wall between (0, 0) and (1, 0)
        const BorderEdge.vertical(nextColumnIndex: 1, rowIndex: 0):
            ObjectType.door,
        // Outer northern wall on (0, 0)
        const BorderEdge.horizontal(columnIndex: 0, nextRowIndex: 0):
            ObjectType.window,
      });

      test('given a single border object on an inner wall, then both touching '
          'cells hold and other cells fail', () {
        final condition = InFrontOfCondition(
          objectTypes: const {ObjectType.door},
          isUnique: false,
          isNegated: false,
        );

        expect(
          evaluate(
            condition,
            cell: const CellPosition(column: 0, row: 0),
            mapFacts: facts,
          ),
          Truth.yes,
        );
        expect(
          evaluate(
            condition,
            cell: const CellPosition(column: 1, row: 0),
            mapFacts: facts,
          ),
          Truth.yes,
        );
        expect(
          evaluate(
            condition,
            cell: const CellPosition(column: 0, row: 1),
            mapFacts: facts,
          ),
          Truth.no,
        );
      });

      test('given a single border object on an outer wall, then only the '
          'single touching cell holds', () {
        final condition = InFrontOfCondition(
          objectTypes: const {ObjectType.window},
          isUnique: false,
          isNegated: false,
        );

        expect(
          evaluate(
            condition,
            cell: const CellPosition(column: 0, row: 0),
            mapFacts: facts,
          ),
          Truth.yes,
        );
        expect(
          evaluate(
            condition,
            cell: const CellPosition(column: 1, row: 0),
            mapFacts: facts,
          ),
          Truth.no,
        );
      });

      test('given multiple border objects affirmatively, then all of them must '
          'touch the cell', () {
        final condition = InFrontOfCondition(
          objectTypes: const {ObjectType.window, ObjectType.door},
          isUnique: false,
          isNegated: false,
        );

        expect(
          evaluate(
            condition,
            cell: const CellPosition(column: 0, row: 0),
            mapFacts: facts,
          ),
          Truth.yes,
        );
        expect(
          evaluate(
            condition,
            cell: const CellPosition(column: 1, row: 0),
            mapFacts: facts,
          ),
          Truth.no,
        );
      });

      test('given multiple border objects negated, then none of them may touch '
          'the cell', () {
        final condition = InFrontOfCondition(
          objectTypes: const {ObjectType.window, ObjectType.door},
          isUnique: false,
          isNegated: true,
        );

        expect(
          evaluate(
            condition,
            cell: const CellPosition(column: 0, row: 0),
            mapFacts: facts,
          ),
          Truth.no,
        );
        expect(
          evaluate(
            condition,
            cell: const CellPosition(column: 1, row: 0),
            mapFacts: facts,
          ),
          Truth.no,
        );
        expect(
          evaluate(
            condition,
            cell: const CellPosition(column: 0, row: 1),
            mapFacts: facts,
          ),
          Truth.yes,
        );
      });
    });

    group('when formatted in German', () {
      test('given one border object, then "vor" and the noun are bold', () {
        final condition = InFrontOfCondition(
          objectTypes: const {ObjectType.window},
          isUnique: false,
          isNegated: false,
        );

        expect(
          formatClue(Clue([condition]), owner: owner, characters: characters),
          const [
            TextSegment.plain('Er war '),
            TextSegment.bold('vor'),
            TextSegment.plain(' einem '),
            TextSegment.bold('Fenster'),
            TextSegment.plain('.'),
          ],
        );
      });

      test('given multiple border objects affirmatively, then they are joined '
          'with "und"', () {
        final condition = InFrontOfCondition(
          objectTypes: const {ObjectType.window, ObjectType.door},
          isUnique: false,
          isNegated: false,
        );

        expect(
          formatClueAsText(
            Clue([condition]),
            owner: woman,
            characters: characters,
          ),
          'Sie war vor einem Fenster und einer Tür.',
        );
      });

      test('given multiple border objects negated, then they are joined with '
          '"oder"', () {
        final condition = InFrontOfCondition(
          objectTypes: const {ObjectType.window, ObjectType.door},
          isUnique: false,
          isNegated: true,
        );

        expect(
          formatClueAsText(
            Clue([condition]),
            owner: owner,
            characters: characters,
          ),
          'Er war nicht vor einem Fenster oder einer Tür.',
        );
      });

      test('given unique, then "die einzige Person" is included', () {
        final condition = InFrontOfCondition(
          objectTypes: const {ObjectType.window},
          isUnique: true,
          isNegated: false,
        );

        expect(
          formatClueAsText(
            Clue([condition]),
            owner: owner,
            characters: characters,
          ),
          'Er war die einzige Person vor einem Fenster.',
        );
      });
    });

    group('when serialized to and from JSON', () {
      test('then a valid condition round-trips unchanged', () {
        final condition = InFrontOfCondition(
          objectTypes: const {ObjectType.window, ObjectType.door},
          isUnique: true,
          isNegated: true,
        );

        final decoded = InFrontOfCondition.fromJson(condition.toJson());

        expect(decoded, condition);
        expect(decoded.type, InFrontOfCondition.typeKey);
      });

      test('given a non-border object type in JSON, then FormatException is '
          'thrown', () {
        expect(
          () => InFrontOfCondition.fromJson(const {
            'type': 'inFrontOf',
            'objectTypes': ['chair'],
            'isUnique': false,
            'isNegated': false,
          }),
          throwsFormatException,
        );
      });

      test('given missing fields in JSON, then FormatException is thrown', () {
        expect(
          () => InFrontOfCondition.fromJson(const {'type': 'inFrontOf'}),
          throwsFormatException,
        );
      });
    });
  });
}
