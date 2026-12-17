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

    test('given no saved order, then puzzles are listed by name', () async {
      await preferences.setString(
        'puzzle.1',
        const PuzzleJsonCodec().encode(
          createTestPuzzle(id: '1', name: 'villa'),
        ),
      );
      await preferences.setString(
        'puzzle.2',
        const PuzzleJsonCodec().encode(
          createTestPuzzle(id: '2', name: 'Bahnhof'),
        ),
      );

      final puzzles = await repository.listPuzzles();

      expect(puzzles.map((puzzle) => puzzle.name), ['Bahnhof', 'villa']);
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
      'given entries without puzzle metadata, then they are skipped',
      () async {
        await preferences.setString('puzzle.bad', '{"foo":1}');
        await preferences.setString('puzzle.garbage', 'not json');
        await repository.savePuzzle(createTestPuzzle(id: '1', name: 'Villa'));

        final puzzles = await repository.listPuzzles();
        final outdatedPuzzles = await repository.listOutdatedPuzzles();

        expect(puzzles.map((puzzle) => puzzle.id), ['1']);
        expect(outdatedPuzzles, isEmpty);
      },
    );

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

    Future<void> storeWithoutOrder(String id, String name) =>
        preferences.setString(
          'puzzle.$id',
          const PuzzleJsonCodec().encode(createTestPuzzle(id: id, name: name)),
        );

    Future<List<String>> listIds(
      SharedPreferencesPuzzleRepository source,
    ) async {
      final puzzles = await source.listPuzzles();
      return puzzles.map((puzzle) => puzzle.id).toList();
    }

    group('given a saved order', () {
      test('then puzzles are listed in that order', () async {
        await repository.savePuzzle(createTestPuzzle(id: '1', name: 'Villa'));
        await repository.savePuzzle(createTestPuzzle(id: '2', name: 'Bahnhof'));

        await repository.savePuzzleOrder(['1', '2']);

        expect(await listIds(repository), ['1', '2']);
      });

      test('then the order survives a restart', () async {
        await repository.savePuzzle(createTestPuzzle(id: '1', name: 'Villa'));
        await repository.savePuzzle(createTestPuzzle(id: '2', name: 'Bahnhof'));
        await repository.savePuzzleOrder(['1', '2']);

        final restarted = SharedPreferencesPuzzleRepository(
          preferences: SharedPreferencesAsync(),
          codec: const PuzzleJsonCodec(),
        );

        expect(await listIds(restarted), ['1', '2']);
      });

      test('then unordered puzzles follow alphabetically', () async {
        await repository.savePuzzle(createTestPuzzle(id: '1', name: 'Villa'));
        await storeWithoutOrder('2', 'zoo');
        await storeWithoutOrder('3', 'Arena');
        await repository.savePuzzleOrder(['1']);

        expect(await listIds(repository), ['1', '3', '2']);
      });

      test('when a puzzle is deleted, then it leaves the order', () async {
        await repository.savePuzzle(createTestPuzzle(id: '1', name: 'Villa'));
        await repository.savePuzzle(createTestPuzzle(id: '2', name: 'Bahnhof'));
        await repository.savePuzzleOrder(['2', '1']);

        await repository.deletePuzzle('2');
        await repository.savePuzzle(createTestPuzzle(id: '2', name: 'Bahnhof'));

        expect(await listIds(repository), ['1', '2']);
      });
    });

    test(
      'given legacy puzzles, when a new one is saved, then it is last',
      () async {
        await storeWithoutOrder('1', 'Villa');

        await repository.savePuzzle(createTestPuzzle(id: '2', name: 'Anker'));

        expect(await listIds(repository), ['1', '2']);
      },
    );

    test('when a puzzle is saved again, then its position stays', () async {
      await repository.savePuzzle(createTestPuzzle(id: '1', name: 'Villa'));
      await repository.savePuzzle(createTestPuzzle(id: '2', name: 'Bahnhof'));

      await repository.savePuzzle(createTestPuzzle(id: '1', name: 'Zoo'));

      expect(await listIds(repository), ['1', '2']);
    });

    group('given outdated puzzles stored', () {
      late OutdatedPuzzle outdated;

      setUp(() {
        outdated = const OutdatedPuzzle(
          id: 'old',
          name: 'Altbau',
          schemaVersion: 1,
          upgradeable: false,
          json: '{"schemaVersion":1,"id":"old","name":"Altbau"}',
        );
      });

      test('then only versions with a migration are upgradeable', () async {
        await preferences.setString(
          'puzzle.v4',
          '{"schemaVersion":4,"id":"v4","name":"Vier"}',
        );
        await preferences.setString(
          'puzzle.future',
          '{"schemaVersion":99,"id":"future","name":"Zukunft"}',
        );

        final outdatedPuzzles = await repository.listOutdatedPuzzles();

        expect(
          {for (final p in outdatedPuzzles) p.id: p.upgradeable},
          {'v4': true, 'future': false},
        );
      });

      test('then listing separates them from normal puzzles', () async {
        await repository.savePuzzle(createTestPuzzle(id: '1', name: 'Villa'));
        await repository.saveOutdatedPuzzle(outdated);

        final puzzles = await repository.listPuzzles();
        final outdatedPuzzles = await repository.listOutdatedPuzzles();

        expect(puzzles.map((puzzle) => puzzle.id), ['1']);
        expect(outdatedPuzzles.map((puzzle) => puzzle.id), ['old']);
        expect(outdatedPuzzles.single.name, 'Altbau');
        expect(outdatedPuzzles.single.schemaVersion, 1);
        expect(outdatedPuzzles.single.upgradeable, isFalse);
        expect(outdatedPuzzles.single.json, outdated.json);
      });

      test('then they are listed alphabetically', () async {
        await repository.saveOutdatedPuzzle(outdated);
        await repository.saveOutdatedPuzzle(
          const OutdatedPuzzle(
            id: 'older',
            name: 'aaa',
            schemaVersion: 1,
            upgradeable: false,
            json: '{"schemaVersion":1,"id":"older","name":"aaa"}',
          ),
        );

        final outdatedPuzzles = await repository.listOutdatedPuzzles();

        expect(outdatedPuzzles.map((puzzle) => puzzle.id), ['older', 'old']);
      });

      test('then getting one by ID finds no normal puzzle', () async {
        await repository.saveOutdatedPuzzle(outdated);

        expect(await repository.getPuzzle('old'), isNull);
      });

      test('when one is deleted, then it is gone', () async {
        await repository.saveOutdatedPuzzle(outdated);

        await repository.deletePuzzle('old');

        expect(await repository.listOutdatedPuzzles(), isEmpty);
      });
    });
  });
}
