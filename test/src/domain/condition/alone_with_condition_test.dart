import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

import '../../solver/build_test_puzzle.dart';

void main() {
  group('AloneWithCondition', () {
    final gridFacts = GridFacts(
      buildTestPuzzle(
        areaRows: ['aaaaa', 'aaaaa', 'aaaaa', 'bbbbb', 'bbbbb'],
        persons: [anton(), bianka(), carla(), otto],
      ),
    );
    const ownerCell = CellPosition(column: 0, row: 0);
    const companionCell = CellPosition(column: 1, row: 1);
    const extraCell = CellPosition(column: 2, row: 1);
    const elsewhereCell = CellPosition(column: 1, row: 3);
    const elsewhereCellInOtherLine = CellPosition(column: 3, row: 4);
    final elsewhereCells = {elsewhereCell, elsewhereCellInOtherLine};

    Truth evaluateCondition({
      required List<PersonReference> persons,
      required bool isNegated,
      required Map<int, Set<CellPosition>> options,
    }) => AloneWithCondition(persons: persons, isNegated: isNegated).evaluate(
      owner: anton(),
      cell: ownerCell,
      gridFacts: gridFacts,
      options: options,
    );

    Map<int, Set<CellPosition>> optionsOf({
      Set<CellPosition>? biankaCells,
      Set<CellPosition>? carlaCells,
      Set<CellPosition>? ottoCells,
    }) => {
      biankaId: biankaCells ?? elsewhereCells,
      carlaId: carlaCells ?? elsewhereCells,
      ottoId: ottoCells ?? elsewhereCells,
    };

    group('given the clue names Bianka', () {
      test('given Bianka and nobody else is in the area, then the '
          'affirmative clue holds and the negated clue fails', () {
        final options = optionsOf(biankaCells: {companionCell});

        expect(
          evaluateCondition(
            persons: const [NamedPerson(biankaId)],
            isNegated: false,
            options: options,
          ),
          Truth.yes,
        );
        expect(
          evaluateCondition(
            persons: const [NamedPerson(biankaId)],
            isNegated: true,
            options: options,
          ),
          Truth.no,
        );
      });

      test('given Bianka and an extra suspect are in the area, then the '
          'affirmative clue fails and the negated clue holds', () {
        final options = optionsOf(
          biankaCells: {companionCell},
          carlaCells: {extraCell},
        );

        expect(
          evaluateCondition(
            persons: const [NamedPerson(biankaId)],
            isNegated: false,
            options: options,
          ),
          Truth.no,
        );
        expect(
          evaluateCondition(
            persons: const [NamedPerson(biankaId)],
            isNegated: true,
            options: options,
          ),
          Truth.yes,
        );
      });

      test('given Bianka and the victim are in the area, then the negated '
          'clue holds', () {
        expect(
          evaluateCondition(
            persons: const [NamedPerson(biankaId)],
            isNegated: true,
            options: optionsOf(
              biankaCells: {companionCell},
              ottoCells: {extraCell},
            ),
          ),
          Truth.yes,
        );
      });

      test('given an extra suspect is in the area and Bianka could be in or '
          'out, then the negated clue holds', () {
        expect(
          evaluateCondition(
            persons: const [NamedPerson(biankaId)],
            isNegated: true,
            options: optionsOf(
              biankaCells: {companionCell, elsewhereCell},
              carlaCells: {extraCell},
            ),
          ),
          Truth.yes,
        );
      });

      test('given Bianka is elsewhere, then the negated clue holds', () {
        expect(
          evaluateCondition(
            persons: const [NamedPerson(biankaId)],
            isNegated: true,
            options: optionsOf(),
          ),
          Truth.yes,
        );
      });

      test('given Bianka could be in or out, then the negated clue is '
          'undecided', () {
        expect(
          evaluateCondition(
            persons: const [NamedPerson(biankaId)],
            isNegated: true,
            options: optionsOf(biankaCells: {companionCell, elsewhereCell}),
          ),
          Truth.unknown,
        );
      });
    });

    group('given the clue names Bianka and Carla', () {
      test('given both are in the area and nobody else is, then the '
          'affirmative clue holds and the negated clue fails', () {
        final options = optionsOf(
          biankaCells: {companionCell},
          carlaCells: {extraCell},
        );

        expect(
          evaluateCondition(
            persons: const [NamedPerson(biankaId), NamedPerson(carlaId)],
            isNegated: false,
            options: options,
          ),
          Truth.yes,
        );
        expect(
          evaluateCondition(
            persons: const [NamedPerson(biankaId), NamedPerson(carlaId)],
            isNegated: true,
            options: options,
          ),
          Truth.no,
        );
      });

      test('given only Bianka is in the area, then the negated clue '
          'holds', () {
        expect(
          evaluateCondition(
            persons: const [NamedPerson(biankaId), NamedPerson(carlaId)],
            isNegated: true,
            options: optionsOf(biankaCells: {companionCell}),
          ),
          Truth.yes,
        );
      });

      test('given both are elsewhere, then the negated clue holds', () {
        expect(
          evaluateCondition(
            persons: const [NamedPerson(biankaId), NamedPerson(carlaId)],
            isNegated: true,
            options: optionsOf(),
          ),
          Truth.yes,
        );
      });
    });

    group('given the clue names a suspect', () {
      test('given the victim is out and exactly one suspect is in the area, '
          'then the affirmative clue holds and the negated clue fails', () {
        final options = optionsOf(biankaCells: {companionCell});

        expect(
          evaluateCondition(
            persons: const [AnySuspect()],
            isNegated: false,
            options: options,
          ),
          Truth.yes,
        );
        expect(
          evaluateCondition(
            persons: const [AnySuspect()],
            isNegated: true,
            options: options,
          ),
          Truth.no,
        );
      });

      test('given the victim is in the area, then the affirmative clue '
          'fails and the negated clue holds', () {
        final options = optionsOf(
          biankaCells: {extraCell},
          ottoCells: {companionCell},
        );

        expect(
          evaluateCondition(
            persons: const [AnySuspect()],
            isNegated: false,
            options: options,
          ),
          Truth.no,
        );
        expect(
          evaluateCondition(
            persons: const [AnySuspect()],
            isNegated: true,
            options: options,
          ),
          Truth.yes,
        );
      });

      test('given no suspect is in the area, then the affirmative clue '
          'fails and the negated clue holds', () {
        final options = optionsOf();

        expect(
          evaluateCondition(
            persons: const [AnySuspect()],
            isNegated: false,
            options: options,
          ),
          Truth.no,
        );
        expect(
          evaluateCondition(
            persons: const [AnySuspect()],
            isNegated: true,
            options: options,
          ),
          Truth.yes,
        );
      });

      test('given two suspects are in the area, then the affirmative clue '
          'fails and the negated clue holds', () {
        final options = optionsOf(
          biankaCells: {companionCell},
          carlaCells: {extraCell},
        );

        expect(
          evaluateCondition(
            persons: const [AnySuspect()],
            isNegated: false,
            options: options,
          ),
          Truth.no,
        );
        expect(
          evaluateCondition(
            persons: const [AnySuspect()],
            isNegated: true,
            options: options,
          ),
          Truth.yes,
        );
      });

      test('given the suspect count is undecided, then the negated clue is '
          'undecided', () {
        expect(
          evaluateCondition(
            persons: const [AnySuspect()],
            isNegated: true,
            options: optionsOf(biankaCells: {companionCell, elsewhereCell}),
          ),
          Truth.unknown,
        );
      });
    });

    group('given the clue names a woman', () {
      test('given a woman and nobody else is in the area, then the '
          'affirmative clue holds and the negated clue fails', () {
        final options = optionsOf(biankaCells: {companionCell});

        expect(
          evaluateCondition(
            persons: const [AnyPersonOfGender(Gender.woman)],
            isNegated: false,
            options: options,
          ),
          Truth.yes,
        );
        expect(
          evaluateCondition(
            persons: const [AnyPersonOfGender(Gender.woman)],
            isNegated: true,
            options: options,
          ),
          Truth.no,
        );
      });

      test('given two women are in the area, then the affirmative clue '
          'fails and the negated clue holds', () {
        final options = optionsOf(
          biankaCells: {companionCell},
          carlaCells: {extraCell},
        );

        expect(
          evaluateCondition(
            persons: const [AnyPersonOfGender(Gender.woman)],
            isNegated: false,
            options: options,
          ),
          Truth.no,
        );
        expect(
          evaluateCondition(
            persons: const [AnyPersonOfGender(Gender.woman)],
            isNegated: true,
            options: options,
          ),
          Truth.yes,
        );
      });

      test('given a woman and the victim are in the area, then the '
          'affirmative clue fails and the negated clue holds', () {
        final options = optionsOf(
          biankaCells: {companionCell},
          ottoCells: {extraCell},
        );

        expect(
          evaluateCondition(
            persons: const [AnyPersonOfGender(Gender.woman)],
            isNegated: false,
            options: options,
          ),
          Truth.no,
        );
        expect(
          evaluateCondition(
            persons: const [AnyPersonOfGender(Gender.woman)],
            isNegated: true,
            options: options,
          ),
          Truth.yes,
        );
      });

      test('given only the victim is in the area, then the affirmative clue '
          'fails and the negated clue holds', () {
        final options = optionsOf(ottoCells: {companionCell});

        expect(
          evaluateCondition(
            persons: const [AnyPersonOfGender(Gender.woman)],
            isNegated: false,
            options: options,
          ),
          Truth.no,
        );
        expect(
          evaluateCondition(
            persons: const [AnyPersonOfGender(Gender.woman)],
            isNegated: true,
            options: options,
          ),
          Truth.yes,
        );
      });

      test('given a woman could be in or out, then the affirmative clue and '
          'the negated clue are undecided', () {
        final options = optionsOf(biankaCells: {companionCell, elsewhereCell});

        expect(
          evaluateCondition(
            persons: const [AnyPersonOfGender(Gender.woman)],
            isNegated: false,
            options: options,
          ),
          Truth.unknown,
        );
        expect(
          evaluateCondition(
            persons: const [AnyPersonOfGender(Gender.woman)],
            isNegated: true,
            options: options,
          ),
          Truth.unknown,
        );
      });
    });

    group('given the clue names a man', () {
      test('given the victim and nobody else is in the area, then the '
          'affirmative clue holds and the negated clue fails', () {
        final options = optionsOf(ottoCells: {companionCell});

        expect(
          evaluateCondition(
            persons: const [AnyPersonOfGender(Gender.man)],
            isNegated: false,
            options: options,
          ),
          Truth.yes,
        );
        expect(
          evaluateCondition(
            persons: const [AnyPersonOfGender(Gender.man)],
            isNegated: true,
            options: options,
          ),
          Truth.no,
        );
      });

      test('given the victim and a woman are in the area, then the '
          'affirmative clue fails and the negated clue holds', () {
        final options = optionsOf(
          ottoCells: {companionCell},
          biankaCells: {extraCell},
        );

        expect(
          evaluateCondition(
            persons: const [AnyPersonOfGender(Gender.man)],
            isNegated: false,
            options: options,
          ),
          Truth.no,
        );
        expect(
          evaluateCondition(
            persons: const [AnyPersonOfGender(Gender.man)],
            isNegated: true,
            options: options,
          ),
          Truth.yes,
        );
      });
    });
  });
}
