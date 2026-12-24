import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

import '../create_test_skin_picker.dart';
import '../random_stub.dart';
import 'name_source_fake.dart';

void main() {
  group('PuzzleFactory', () {
    final factory = PuzzleFactory(
      skinPicker: createTestSkinPicker(),
      nameGenerator: PersonNameGenerator(
        random: RandomStub(0),
        nameSource: const NameSourceFake(),
      ),
      generatePuzzleId: () => 'new-id',
    );

    group('when a 5 by 7 puzzle is created', () {
      final puzzle = factory.createPuzzle(
        name: 'Villa',
        columnCount: 5,
        rowCount: 7,
      );

      test('then it has the name, size and a fresh ID', () {
        expect(puzzle.id, 'new-id');
        expect(puzzle.name, 'Villa');
        expect(puzzle.columnCount, 5);
        expect(puzzle.rowCount, 7);
        expect(puzzle.cells, hasLength(35));
      });

      test('then every cell is in the default room "Wald"', () {
        expect(puzzle.roomDefinitions, const [
          RoomDefinition(
            id: 0,
            name: 'Wald',
            texture: RoomTexture.defaultTexture,
            gender: GrammaticalGender.masculine,
          ),
        ]);
        expect(
          puzzle.cells,
          everyElement(const Cell(roomDefinitionId: 0, roomId: 0)),
        );
      });

      test('then it has four suspects A to D and a victim with O', () {
        expect(puzzle.persons.map((person) => person.initial), [
          'A',
          'B',
          'C',
          'D',
          'O',
        ]);
        expect(puzzle.persons.map((person) => person.isVictim), [
          false,
          false,
          false,
          false,
          true,
        ]);
        expect(puzzle.persons.map((person) => person.id).toSet(), hasLength(5));
      });

      test('then all suspects have no clue', () {
        expect(
          puzzle.persons
              .where((person) => !person.isVictim)
              .map((person) => person.clue),
          everyElement(Clue.none),
        );
      });

      test('then every person has a gender and a name of it', () {
        const nameSource = NameSourceFake();
        final puzzle = PuzzleFactory(
          skinPicker: createTestSkinPicker(),
          nameGenerator: PersonNameGenerator(
            random: Random(1),
            nameSource: nameSource,
          ),
          generatePuzzleId: () => 'new-id',
        ).createPuzzle(name: 'Villa', columnCount: 5, rowCount: 7);

        for (final person in puzzle.persons) {
          expect(
            nameSource.namesFor(person.initial, person.gender),
            contains(person.name),
            reason: person.initial,
          );
        }
      });

      test('given enough skins, then every person gets a different skin', () {
        const skins = [
          Skin('a'),
          Skin('b'),
          Skin('c'),
          Skin('d'),
          Skin('e'),
          Skin('f'),
        ];
        final puzzle = PuzzleFactory(
          skinPicker: SkinPicker(random: Random(1), skins: skins),
          nameGenerator: PersonNameGenerator(
            random: Random(1),
            nameSource: const NameSourceFake(),
          ),
          generatePuzzleId: () => 'new-id',
        ).createPuzzle(name: 'Villa', columnCount: 5, rowCount: 7);

        expect(
          puzzle.persons.map((person) => person.skin).toSet(),
          hasLength(5),
        );
      });

      test('then it is unchecked and has no solution', () {
        expect(puzzle.status, PuzzleStatus.unchecked);
        expect(puzzle.solution, isNull);
      });
    });

    test('when a 12 by 12 puzzle is created, then it has 12 persons', () {
      final puzzle = factory.createPuzzle(
        name: 'Schloss',
        columnCount: 12,
        rowCount: 12,
      );

      expect(
        puzzle.persons.map((person) => person.initial).join(),
        'ABCDEFGHIJKO',
      );
    });

    test('when the canvas size is out of range, then it fails', () {
      expect(
        () => factory.createPuzzle(name: 'Klein', columnCount: 3, rowCount: 4),
        throwsArgumentError,
      );
      expect(
        () => factory.createPuzzle(name: 'Groß', columnCount: 4, rowCount: 13),
        throwsArgumentError,
      );
    });
  });
}
