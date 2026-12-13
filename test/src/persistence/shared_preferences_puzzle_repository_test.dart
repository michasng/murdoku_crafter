import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/persistence/index.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../create_test_puzzle.dart';

void main() {
  group('SharedPreferencesPuzzleRepository', () {
    late SharedPreferencesAsync preferences;
    late SharedPreferencesPuzzleRepository repository;

    setUp(() {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      preferences = SharedPreferencesAsync();
      repository = SharedPreferencesPuzzleRepository(
        preferences: preferences,
        codec: const PuzzleJsonCodec(),
      );
    });

    test('given nothing stored, then the list is empty', () async {
      expect(await repository.listPuzzles(), isEmpty);
    });

    test('when puzzles are saved, then they are listed by name', () async {
      await repository.savePuzzle(createTestPuzzle(id: '1', name: 'Villa'));
      await repository.savePuzzle(createTestPuzzle(id: '2', name: 'Bahnhof'));

      final puzzles = await repository.listPuzzles();

      expect(puzzles.map((puzzle) => puzzle.name), ['Bahnhof', 'Villa']);
    });

    test('when a puzzle is saved, then it can be read by ID', () async {
      final puzzle = createTestPuzzle(id: '1', name: 'Villa');

      await repository.savePuzzle(puzzle);

      expect(await repository.getPuzzle('1'), puzzle);
      expect(await repository.getPuzzle('2'), isNull);
    });

    test('when a puzzle is saved again, then it is replaced', () async {
      await repository.savePuzzle(createTestPuzzle(id: '1', name: 'Villa'));
      await repository.savePuzzle(createTestPuzzle(id: '1', name: 'Schloss'));

      final puzzles = await repository.listPuzzles();

      expect(puzzles.map((puzzle) => puzzle.name), ['Schloss']);
    });

    test('when a puzzle is deleted, then it is gone', () async {
      await repository.savePuzzle(createTestPuzzle(id: '1', name: 'Villa'));

      await repository.deletePuzzle('1');

      expect(await repository.listPuzzles(), isEmpty);
      expect(await repository.getPuzzle('1'), isNull);
    });

    test('given other stored settings, then only puzzles are listed', () async {
      await preferences.setString('theme', 'pastel');
      await repository.savePuzzle(createTestPuzzle(id: '1', name: 'Villa'));

      final puzzles = await repository.listPuzzles();

      expect(puzzles.map((puzzle) => puzzle.id), ['1']);
    });

    test(
      'given a new repository on the same storage, then puzzles remain',
      () async {
        await repository.savePuzzle(createTestPuzzle(id: '1', name: 'Villa'));

        final restarted = SharedPreferencesPuzzleRepository(
          preferences: SharedPreferencesAsync(),
          codec: const PuzzleJsonCodec(),
        );

        expect(await restarted.getPuzzle('1'), isNotNull);
      },
    );
  });
}
