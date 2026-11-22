import 'package:murdoku_maker/src/domain/index.dart';

import 'random_stub.dart';

/// A new 4 by 4 puzzle with the given [id] and [name].
Puzzle createTestPuzzle({required String id, required String name}) =>
    PuzzleFactory(
      nameGenerator: CharacterNameGenerator(RandomStub(0)),
      generatePuzzleId: () => id,
    ).createPuzzle(name: name, columnCount: 4, rowCount: 4);
