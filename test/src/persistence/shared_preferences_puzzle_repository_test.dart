import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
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

    test(
      'when a puzzle cannot be decoded back, then saving fails an assertion',
      () async {
        final validWithoutDifficulty = createTestPuzzle(
          id: '1',
          name: 'Villa',
        ).copyWith(status: PuzzleStatus.valid);

        await expectLater(
          repository.savePuzzle(validWithoutDifficulty),
          throwsAssertionError,
        );
      },
    );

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
      'given broken entries stored alongside a valid puzzle, then the valid '
      'puzzle still lists and the broken entries appear as unreadable',
      () async {
        await preferences.setString('puzzle.bad', '{"foo":1}');
        await preferences.setString('puzzle.garbage', 'not json');
        await preferences.setString(
          'puzzle.namedBroken',
          '{"schemaVersion":5,"name":"Kaputt"}',
        );
        await repository.savePuzzle(createTestPuzzle(id: '1', name: 'Villa'));

        final puzzles = await repository.listPuzzles();
        final unreadable = await repository.listUnreadablePuzzles();

        expect(puzzles.map((puzzle) => puzzle.id), ['1']);
        expect(unreadable.map((puzzle) => puzzle.id), [
          'bad',
          'garbage',
          'namedBroken',
        ]);
        expect(unreadable.map((puzzle) => puzzle.name), [
          'bad',
          'garbage',
          'Kaputt',
        ]);
        expect(
          unreadable,
          everyElement(
            isA<BrokenPuzzle>().having(
              (puzzle) => puzzle.errorMessage,
              'errorMessage',
              isNotEmpty,
            ),
          ),
        );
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

    group('given unreadable puzzles stored', () {
      late UnsupportedVersionPuzzle unsupported;

      setUp(() {
        unsupported = const UnsupportedVersionPuzzle(
          id: 'old',
          name: 'Altbau',
          schemaVersion: 1,
          rawJson: '{"schemaVersion":1,"id":"old","name":"Altbau"}',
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

        final unreadable = await repository.listUnreadablePuzzles();

        expect(
          {for (final entry in unreadable) entry.id: entry},
          {
            'v4': const UpgradeablePuzzle(
              id: 'v4',
              name: 'Vier',
              schemaVersion: 4,
              rawJson: '{"schemaVersion":4,"id":"v4","name":"Vier"}',
            ),
            'future': const UnsupportedVersionPuzzle(
              id: 'future',
              name: 'Zukunft',
              schemaVersion: 99,
              rawJson: '{"schemaVersion":99,"id":"future","name":"Zukunft"}',
            ),
          },
        );
      });

      test('then listing separates them from normal puzzles', () async {
        await repository.savePuzzle(createTestPuzzle(id: '1', name: 'Villa'));
        await repository.saveUnreadablePuzzle(unsupported);

        final puzzles = await repository.listPuzzles();
        final unreadable = await repository.listUnreadablePuzzles();

        expect(puzzles.map((puzzle) => puzzle.id), ['1']);
        expect(unreadable, [unsupported]);
      });

      test('then they are listed alphabetically by display name', () async {
        await repository.saveUnreadablePuzzle(unsupported);
        await preferences.setString('puzzle.zeta', 'not json');
        await repository.saveUnreadablePuzzle(
          const UnsupportedVersionPuzzle(
            id: 'older',
            name: 'aaa',
            schemaVersion: 1,
            rawJson: '{"schemaVersion":1,"id":"older","name":"aaa"}',
          ),
        );

        final unreadable = await repository.listUnreadablePuzzles();

        expect(unreadable.map((puzzle) => puzzle.id), ['older', 'old', 'zeta']);
      });

      test('then getting one by ID finds no normal puzzle', () async {
        await repository.saveUnreadablePuzzle(unsupported);
        await preferences.setString('puzzle.broken', '{not json');

        expect(await repository.getPuzzle('old'), isNull);
        expect(await repository.getPuzzle('broken'), isNull);
      });

      test('when one is deleted, then it is removed by storage key', () async {
        await preferences.setString(
          'puzzle.storage-id',
          '{"schemaVersion":1,"id":"different-inner-id","name":"Altbau"}',
        );
        await preferences.setString('puzzle.broken-key', 'not json');

        await repository.deletePuzzle('storage-id');
        await repository.deletePuzzle('broken-key');

        expect(await repository.listUnreadablePuzzles(), isEmpty);
      });
    });
  });
}
