import 'package:murdoku_crafter/src/domain/index.dart';

import 'create_test_skin_picker.dart';
import 'domain/name_source_fake.dart';
import 'random_stub.dart';

/// A new 4 by 4 puzzle with the given [id] and [name].
Puzzle createTestPuzzle({required String id, required String name}) =>
    PuzzleFactory(
      skinPicker: createTestSkinPicker(),
      nameGenerator: CharacterNameGenerator(
        random: RandomStub(0),
        nameSource: const NameSourceFake(),
      ),
      generatePuzzleId: () => id,
    ).createPuzzle(name: name, columnCount: 4, rowCount: 4);
