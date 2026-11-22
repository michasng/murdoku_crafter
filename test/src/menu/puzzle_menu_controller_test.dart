import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/menu/index.dart';

import '../create_test_puzzle.dart';
import '../persistence/puzzle_repository_fake.dart';
import '../random_stub.dart';

void main() {
  group('PuzzleMenuController', () {
    late PuzzleRepositoryFake repository;
    late PuzzleMenuController controller;

    setUp(() {
      repository = PuzzleRepositoryFake();
      controller = PuzzleMenuController(
        repository: repository,
        puzzleFactory: PuzzleFactory(
          nameGenerator: CharacterNameGenerator(RandomStub(0)),
          generatePuzzleId: () => 'new-id',
        ),
      );
    });

    test('given stored puzzles, when loaded, then they are listed', () async {
      await repository.savePuzzle(createTestPuzzle(id: '1', name: 'Villa'));

      await controller.loadPuzzles();

      expect(controller.puzzles.map((puzzle) => puzzle.name), ['Villa']);
    });

    test('when a puzzle is created, then it is stored and listed', () async {
      await controller.createPuzzle(
        name: 'Schloss',
        columnCount: 6,
        rowCount: 5,
      );

      final stored = await repository.getPuzzle('new-id');
      expect(stored?.name, 'Schloss');
      expect(stored?.columnCount, 6);
      expect(stored?.rowCount, 5);
      expect(controller.puzzles.map((puzzle) => puzzle.id), ['new-id']);
    });

    test('when the puzzles change, then listeners are notified', () async {
      var notificationCount = 0;
      controller.addListener(() => notificationCount++);

      await controller.createPuzzle(name: 'Villa', columnCount: 4, rowCount: 4);

      expect(notificationCount, greaterThan(0));
    });
  });
}
