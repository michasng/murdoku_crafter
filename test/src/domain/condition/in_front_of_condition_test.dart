import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

import '../../solver/build_test_puzzle.dart';

void main() {
  group('InFrontOfCondition', () {
    final owner = anton();
    final woman = bianka();
    final characters = [owner, woman, otto];

    GridFacts mapFactsWithEdgeObjects(
      Map<CellEdge, ObjectType> edgeObjects, {
      List<String> roomRows = const ['ab', 'ab'],
    }) {
      final base = buildTestPuzzle(roomRows: roomRows, characters: characters);
      return GridFacts(base.copyWith(edgeObjects: edgeObjects));
    }

    Truth evaluate(
      InFrontOfCondition condition, {
      required CellPosition cell,
      required GridFacts mapFacts,
    }) => condition.evaluate(
      owner: owner,
      cell: cell,
      mapFacts: mapFacts,
      options: const {},
    );

    group('when constructed with a non-edge object type', () {
      test('then an ArgumentError is thrown', () {
        expect(
          () => InFrontOfCondition(
            objectTypes: const {ObjectType.flower},
            isUnique: false,
            isNegated: false,
          ),
          throwsArgumentError,
        );
      });
    });

    group('given edge objects on inner and outer area edges', () {
      // Inner vertical area edge between (0, 0) and (1, 0)
      const innerAreaEdge = CellEdge.vertical(nextColumnIndex: 1, rowIndex: 0);
      // Outer northern area edge on (0, 0)
      const outerAreaEdge = CellEdge.horizontal(
        columnIndex: 0,
        nextRowIndex: 0,
      );
      final facts = mapFactsWithEdgeObjects({
        innerAreaEdge: ObjectType.window,
        outerAreaEdge: ObjectType.window,
      });
      final innerFacts = mapFactsWithEdgeObjects({
        innerAreaEdge: ObjectType.window,
      });
      final outerFacts = mapFactsWithEdgeObjects({
        outerAreaEdge: ObjectType.window,
      });

      test(
        'given a single edge object on an inner area edge, then both touching '
        'cells hold and other cells fail',
        () {
          final condition = InFrontOfCondition(
            objectTypes: const {ObjectType.window},
            isUnique: false,
            isNegated: false,
          );

          expect(
            evaluate(
              condition,
              cell: const CellPosition(column: 0, row: 0),
              mapFacts: innerFacts,
            ),
            Truth.yes,
          );
          expect(
            evaluate(
              condition,
              cell: const CellPosition(column: 1, row: 0),
              mapFacts: innerFacts,
            ),
            Truth.yes,
          );
          expect(
            evaluate(
              condition,
              cell: const CellPosition(column: 0, row: 1),
              mapFacts: innerFacts,
            ),
            Truth.no,
          );
        },
      );

      test('given a single edge object on an outer area edge, then only the '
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
            mapFacts: outerFacts,
          ),
          Truth.yes,
        );
        expect(
          evaluate(
            condition,
            cell: const CellPosition(column: 1, row: 0),
            mapFacts: outerFacts,
          ),
          Truth.no,
        );
      });

      test('given edge objects negated, then none of them may touch '
          'the cell', () {
        final condition = InFrontOfCondition(
          objectTypes: const {ObjectType.window},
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
      test('given one edge object, then "vor" and the noun are bold', () {
        final condition = InFrontOfCondition(
          objectTypes: const {ObjectType.window},
          isUnique: false,
          isNegated: false,
        );

        expect(
          formatClue(Clue([condition]), owner: owner, characters: characters),
          [
            const TextSegment.plain('Er war '),
            const TextSegment.bold('vor'),
            const TextSegment.plain(' einem '),
            TextSegment.bold(ObjectType.window.germanNoun),
            const TextSegment.plain('.'),
          ],
        );
      });

      test('given edge objects negated, then "nicht" precedes the '
          'preposition', () {
        final condition = InFrontOfCondition(
          objectTypes: const {ObjectType.window},
          isUnique: false,
          isNegated: true,
        );

        expect(
          formatClueAsText(
            Clue([condition]),
            owner: owner,
            characters: characters,
          ),
          'Er war nicht vor einem Fenster.',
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
          objectTypes: const {ObjectType.window},
          isUnique: true,
          isNegated: true,
        );

        final decoded = InFrontOfCondition.fromJson(condition.toJson());

        expect(decoded, condition);
        expect(decoded.type, InFrontOfCondition.typeKey);
      });

      test('given a non-edge object type in JSON, then FormatException is '
          'thrown', () {
        expect(
          () => InFrontOfCondition.fromJson(const {
            'type': 'inFrontOf',
            'objectTypes': ['flower'],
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
