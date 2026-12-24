import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/menu/index.dart';
import 'package:murdoku_crafter/src/persistence/index.dart';
import 'package:murdoku_crafter/src/theme/index.dart';

import '../create_test_puzzle.dart';
import '../create_test_skin_picker.dart';
import '../domain/name_source_fake.dart';
import '../file_exchange/file_exchange_fake.dart';
import '../persistence/puzzle_repository_fake.dart';
import '../print/puzzle_printer_spy.dart';
import '../random_stub.dart';

void main() {
  group('PuzzleMenuController', () {
    late PuzzleRepositoryFake repository;
    late FileExchangeFake fileExchange;
    late PuzzlePrinterSpy printer;
    late PuzzleMenuController controller;

    PuzzleMenuController createController(PuzzleJsonCodec codec) {
      var uploadCount = 0;
      return PuzzleMenuController(
        repository: repository,
        puzzleFactory: PuzzleFactory(
          skinPicker: createTestSkinPicker(),
          nameGenerator: PersonNameGenerator(
            random: RandomStub(0),
            nameSource: const NameSourceFake(),
          ),
          generatePuzzleId: () => 'new-id',
        ),
        codec: codec,
        fileExchange: fileExchange,
        printer: printer,
        generatePuzzleId: () => 'uploaded-${++uploadCount}',
      );
    }

    setUp(() {
      repository = PuzzleRepositoryFake();
      fileExchange = FileExchangeFake();
      printer = PuzzlePrinterSpy();
      controller = createController(const PuzzleJsonCodec());
    });

    test(
      'when settings are changed, then the puzzle is stored and listed',
      () async {
        final puzzle = createTestPuzzle(id: '1', name: 'Villa');
        repository.puzzlesById['1'] = puzzle;

        await controller.changePuzzleSettings(
          puzzle,
          PuzzleSettings(
            name: 'Schloss',
            description: 'Ein Krimi',
            colorScheme: AppColorScheme.sageOat,
          ),
        );

        final stored = await repository.getPuzzle('1');
        expect(stored?.name, 'Schloss');
        expect(stored?.description, 'Ein Krimi');
        expect(stored?.colorScheme, AppColorScheme.sageOat);
        expect(controller.puzzles, [stored]);
      },
    );

    group('given valid, invalid, and unchecked stored puzzles', () {
      Puzzle createStored(String id, {required PuzzleStatus status}) =>
          createTestPuzzle(id: id, name: 'Fall $id').copyWith(status: status);

      setUp(() async {
        await repository.savePuzzle(
          createStored('1', status: PuzzleStatus.valid),
        );
        await repository.savePuzzle(
          createStored('2', status: PuzzleStatus.invalid),
        );
        await repository.savePuzzle(
          createStored('3', status: PuzzleStatus.valid),
        );
        await repository.savePuzzle(
          createStored('4', status: PuzzleStatus.unchecked),
        );
        await controller.loadPuzzles();
      });

      test('when all are selected, then all readable puzzles are selected', () {
        controller.toggleAllSelected();

        expect(controller.selectedPuzzleIds, {'1', '2', '3', '4'});
        expect(controller.selectedPuzzles.map((puzzle) => puzzle.id), [
          '1',
          '2',
          '3',
          '4',
        ]);
        expect(controller.allSelected, isTrue);
        expect(controller.isSelected('1'), isTrue);
        expect(controller.isSelected('2'), isTrue);
        expect(controller.isSelected('4'), isTrue);
        expect(controller.printable, isFalse);
      });

      test('when all are selected again, then none are', () {
        controller
          ..toggleAllSelected()
          ..toggleAllSelected();

        expect(controller.selectedPuzzleIds, isEmpty);
        expect(controller.allSelected, isFalse);
        expect(controller.printable, isFalse);
      });

      test(
        'when an invalid or unchecked puzzle is toggled, then it is selected '
        'but not printable',
        () {
          controller.togglePuzzleSelected('2');
          expect(controller.selectedPuzzleIds, {'2'});
          expect(controller.printable, isFalse);

          controller.togglePuzzleSelected('4');
          expect(controller.selectedPuzzleIds, {'2', '4'});
          expect(controller.printable, isFalse);
        },
      );

      test('when only valid puzzles are selected, then it is printable', () {
        controller
          ..togglePuzzleSelected('1')
          ..togglePuzzleSelected('3');

        expect(controller.printable, isTrue);
      });

      test('when a valid and an invalid puzzle are selected, then printing is '
          'refused', () async {
        controller
          ..togglePuzzleSelected('1')
          ..togglePuzzleSelected('2');

        expect(controller.printable, isFalse);

        await controller.printSelected();

        expect(printer.printedBatches, isEmpty);
      });

      test(
        'when a selected puzzle is deleted, then it is deselected',
        () async {
          controller
            ..togglePuzzleSelected('1')
            ..togglePuzzleSelected('3');

          await controller.deletePuzzle('1');

          expect(controller.selectedPuzzleIds, {'3'});
        },
      );

      test('when a selected puzzle becomes invalid, then it stays selected and '
          'becomes unprintable', () async {
        controller
          ..togglePuzzleSelected('1')
          ..togglePuzzleSelected('3');

        await repository.savePuzzle(
          createStored('1', status: PuzzleStatus.invalid),
        );
        await controller.loadPuzzles();

        expect(controller.selectedPuzzleIds, {'1', '3'});
        expect(controller.printable, isFalse);
      });

      test(
        'when selected are printed, then they print in menu order',
        () async {
          controller
            ..togglePuzzleSelected('1')
            ..togglePuzzleSelected('3');
          await controller.moveTopLevelItem(oldIndex: 0, newIndex: 2);

          await controller.printSelected();

          expect(printer.printedBatches.single.map((puzzle) => puzzle.id), [
            '3',
            '1',
          ]);
        },
      );

      test('when nothing is selected, then nothing is printed', () async {
        expect(controller.printable, isFalse);

        await controller.printSelected();

        expect(printer.printedBatches, isEmpty);
      });

      test(
        'when printing selected, then progress is set until it ends',
        () async {
          printer.batchProgress = (page: 3, pageCount: 12);
          printer.dialog = Completer<void>();
          controller
            ..togglePuzzleSelected('1')
            ..togglePuzzleSelected('3');

          final printing = controller.printSelected();

          expect(controller.printProgress, (page: 3, pageCount: 12));
          expect(controller.printing, isTrue);

          printer.dialog?.complete();
          await printing;

          expect(controller.printProgress, isNull);
          expect(controller.printing, isFalse);
        },
      );

      test('when printing selected fails, then printing ends', () async {
        printer.failure = StateError('no printer');
        controller.togglePuzzleSelected('1');

        await expectLater(controller.printSelected(), throwsStateError);

        expect(controller.printing, isFalse);
      });

      test(
        'when printing selected while already printing, then it is refused',
        () async {
          printer.dialog = Completer<void>();
          controller.togglePuzzleSelected('1');

          final printing = controller.printSelected();
          await controller.printSelected();
          printer.dialog?.complete();
          await printing;

          expect(printer.printedBatches, hasLength(1));
        },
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

    test('when a puzzle is deleted, then it is removed from storage and the '
        'list', () async {
      await repository.savePuzzle(createTestPuzzle(id: '1', name: 'Villa'));
      await repository.savePuzzle(createTestPuzzle(id: '2', name: 'Schloss'));
      await controller.loadPuzzles();

      await controller.deletePuzzle('1');

      expect(await repository.getPuzzle('1'), isNull);
      expect(controller.puzzles.map((puzzle) => puzzle.id), ['2']);
    });

    test('when a puzzle is downloaded, then its JSON is offered as a file '
        'named after it', () async {
      final puzzle = createTestPuzzle(id: '1', name: 'Villa');

      await controller.downloadPuzzle(puzzle);

      final [downloadedFile] = fileExchange.downloadedFiles;
      expect(downloadedFile.fileName, 'Villa.json');
      expect(const PuzzleJsonCodec().decode(downloadedFile.contents), puzzle);
    });

    group('when a puzzle file is uploaded', () {
      test('then it is stored and listed with a fresh ID', () async {
        fileExchange.pickedContents = const PuzzleJsonCodec().encode(
          createTestPuzzle(id: '1', name: 'Villa'),
        );

        await controller.uploadPuzzle();

        expect((await repository.getPuzzle('uploaded-1'))?.name, 'Villa');
        expect(await repository.getPuzzle('1'), isNull);
        expect(controller.puzzles.map((puzzle) => puzzle.id), ['uploaded-1']);
      });

      test('twice, then two puzzles with different IDs are stored', () async {
        fileExchange.pickedContents = const PuzzleJsonCodec().encode(
          createTestPuzzle(id: '1', name: 'Villa'),
        );

        await controller.uploadPuzzle();
        await controller.uploadPuzzle();

        expect(repository.puzzlesById.keys, ['uploaded-1', 'uploaded-2']);
      });

      test('but picking is cancelled, then nothing changes', () async {
        await controller.uploadPuzzle();

        expect(repository.puzzlesById, isEmpty);
        expect(controller.puzzles, isEmpty);
      });

      for (final (description, contents) in [
        ('invalid JSON', '{not json'),
        ('JSON that is no puzzle', '{"name": "Villa"}'),
        ('an unsupported schema version', '{"schemaVersion": 99}'),
      ]) {
        test('with $description, then it fails and nothing changes', () async {
          await repository.savePuzzle(createTestPuzzle(id: '1', name: 'Villa'));
          await controller.loadPuzzles();
          fileExchange.pickedContents = contents;

          await expectLater(controller.uploadPuzzle(), throwsFormatException);

          expect(repository.puzzlesById.keys, ['1']);
          expect(controller.puzzles.map((puzzle) => puzzle.id), ['1']);
        });
      }
    });

    group('given unreadable puzzles', () {
      const migratingCodec = PuzzleJsonCodec(
        migrations: SchemaMigrationRegistry(
          latestVersion: PuzzleJsonCodec.schemaVersion,
          steps: {PuzzleJsonCodec.schemaVersion - 1: _keepJson},
        ),
      );
      const supportedVersion = PuzzleJsonCodec.schemaVersion - 1;

      String encodeAtVersion(String id, String name, int version) =>
          jsonEncode({
            ..._decodeJsonObject(
              migratingCodec.encode(createTestPuzzle(id: id, name: name)),
            ),
            'schemaVersion': version,
          });

      UpgradeablePuzzle upgradeableAt(String id, String name, int version) =>
          UpgradeablePuzzle(
            id: id,
            name: name,
            schemaVersion: version,
            rawJson: encodeAtVersion(id, name, version),
          );

      UnsupportedVersionPuzzle unsupportedAt(
        String id,
        String name,
        int version,
      ) => UnsupportedVersionPuzzle(
        id: id,
        name: name,
        schemaVersion: version,
        rawJson: encodeAtVersion(id, name, version),
      );

      setUp(() {
        controller = createController(migratingCodec);
      });

      test('exposes the codec latest schema version', () {
        expect(controller.latestSchemaVersion, PuzzleJsonCodec.schemaVersion);
      });

      test(
        'when puzzles are loaded, then they are exposed separately',
        () async {
          repository.puzzlesById['1'] = createTestPuzzle(
            id: '1',
            name: 'Villa',
          );
          repository.unreadablePuzzlesById['old'] = upgradeableAt(
            'old',
            'Altbau',
            supportedVersion,
          );
          repository.unreadablePuzzlesById['broken'] = const BrokenPuzzle(
            id: 'broken',
            name: 'Kaputt',
            rawJson: '{bad',
            errorMessage: 'Unexpected person',
          );

          await controller.loadPuzzles();

          expect(controller.puzzles.map((puzzle) => puzzle.id), ['1']);
          expect(controller.unreadablePuzzles.map((puzzle) => puzzle.id), [
            'old',
            'broken',
          ]);
        },
      );

      test('when one is deleted, then it is removed from storage', () async {
        repository.unreadablePuzzlesById['old'] = unsupportedAt(
          'old',
          'Altbau',
          1,
        );
        await controller.loadPuzzles();

        await controller.deletePuzzle('old');

        expect(repository.unreadablePuzzlesById, isEmpty);
        expect(controller.unreadablePuzzles, isEmpty);
      });

      group('when one is downloaded', () {
        for (final (description, puzzle, expectedFileName, expectedContents)
            in [
              (
                'upgradeable',
                upgradeableAt('old', 'Altbau', supportedVersion),
                'Altbau.json',
                encodeAtVersion('old', 'Altbau', supportedVersion),
              ),
              (
                'unsupported version',
                unsupportedAt('legacy', 'Uralt', 1),
                'Uralt.json',
                encodeAtVersion('legacy', 'Uralt', 1),
              ),
              (
                'broken with a name',
                const BrokenPuzzle(
                  id: 'broken-1',
                  name: 'Kaputt',
                  rawJson: '{"name":"Kaputt",',
                  errorMessage: 'Unexpected end of input',
                ),
                'Kaputt.json',
                '{"name":"Kaputt",',
              ),
              (
                'broken without a name',
                const BrokenPuzzle(
                  id: 'broken-id',
                  name: 'broken-id',
                  rawJson: '{bad',
                  errorMessage: 'Unexpected person',
                ),
                'broken-id.json',
                '{bad',
              ),
            ]) {
          test(
            'and it is $description, then its raw JSON is offered as a file',
            () async {
              await controller.downloadUnreadablePuzzle(puzzle);

              final [downloadedFile] = fileExchange.downloadedFiles;
              expect(downloadedFile.fileName, expectedFileName);
              expect(downloadedFile.contents, expectedContents);
            },
          );
        }
      });

      group('when an upgradeable one is upgraded', () {
        late UpgradeablePuzzle upgradeable;

        setUp(() async {
          upgradeable = upgradeableAt('old', 'Altbau', supportedVersion);
          repository.unreadablePuzzlesById['old'] = upgradeable;
        });

        test('then it is stored with a new ID and its original name', () async {
          await controller.upgradePuzzle(upgradeable);

          final upgraded = controller.puzzles.single;
          expect(upgraded.id, 'uploaded-1');
          expect(upgraded.name, 'Altbau');
        });

        test('then the original unreadable puzzle is deleted', () async {
          await controller.upgradePuzzle(upgradeable);

          expect(repository.unreadablePuzzlesById, isEmpty);
          expect(controller.unreadablePuzzles, isEmpty);
        });

        test('and another puzzle already has that name, then the original name '
            'is kept', () async {
          repository.puzzlesById['1'] = createTestPuzzle(
            id: '1',
            name: 'Altbau',
          );

          await controller.upgradePuzzle(upgradeable);

          expect(controller.puzzles.map((puzzle) => (puzzle.id, puzzle.name)), [
            ('1', 'Altbau'),
            ('uploaded-1', 'Altbau'),
          ]);
        });
        test(
          'and saving fails, then it throws and leaves the original untouched',
          () async {
            await controller.loadPuzzles();
            repository.saveFailure = StateError('disk full');

            await expectLater(
              controller.upgradePuzzle(upgradeable),
              throwsStateError,
            );

            expect(repository.unreadablePuzzlesById['old'], upgradeable);
            expect(controller.unreadablePuzzles, [upgradeable]);
            expect(repository.puzzlesById, isEmpty);
          },
        );
      });

      test('when upgrading fails, then it throws and leaves the original '
          'untouched', () async {
        final unmigratable = upgradeableAt('old', 'Altbau', 1);
        repository.unreadablePuzzlesById['old'] = unmigratable;
        await controller.loadPuzzles();

        await expectLater(
          controller.upgradePuzzle(unmigratable),
          throwsFormatException,
        );

        expect(repository.unreadablePuzzlesById['old'], unmigratable);
        expect(controller.unreadablePuzzles, [unmigratable]);
        expect(repository.puzzlesById, isEmpty);
      });

      test('when a supported older file is uploaded, then it is stored as-is '
          'among the unreadable puzzles', () async {
        final json = encodeAtVersion('file', 'Altbau', supportedVersion);
        fileExchange.pickedContents = json;

        await controller.uploadPuzzle();

        final stored = switch (repository.unreadablePuzzlesById['uploaded-1']) {
          final UpgradeablePuzzle entry => entry,
          final other => fail('Expected UpgradeablePuzzle, got $other'),
        };
        expect(stored.name, 'Altbau');
        expect(stored.schemaVersion, supportedVersion);
        expect(jsonDecode(stored.rawJson), {
          ..._decodeJsonObject(json),
          'id': 'uploaded-1',
        });
        expect(controller.puzzles, isEmpty);
        expect(controller.unreadablePuzzles.map((puzzle) => puzzle.id), [
          'uploaded-1',
        ]);
      });

      for (final (description, contents) in [
        ('an unsupported older version', encodeAtVersion('file', 'Alt', 1)),
        (
          'a future version',
          encodeAtVersion('file', 'Zukunft', PuzzleJsonCodec.schemaVersion + 1),
        ),
        ('a broken current-schema puzzle', '{"schemaVersion":5,"name":"X"}'),
        (
          'a broken upgradeable-schema puzzle',
          '{"schemaVersion":$supportedVersion}',
        ),
        ('malformed JSON', '{not json'),
      ]) {
        test('when $description is uploaded, then it is rejected', () async {
          fileExchange.pickedContents = contents;

          await expectLater(controller.uploadPuzzle(), throwsFormatException);

          expect(repository.unreadablePuzzlesById, isEmpty);
          expect(repository.puzzlesById, isEmpty);
        });
      }

      test('when a broken v4 file is uploaded with the default codec, then it '
          'is rejected', () async {
        final defaultController = createController(const PuzzleJsonCodec());
        fileExchange.pickedContents = '{"schemaVersion":4}';

        await expectLater(
          defaultController.uploadPuzzle(),
          throwsFormatException,
        );

        expect(repository.unreadablePuzzlesById, isEmpty);
        expect(repository.puzzlesById, isEmpty);
      });
    });

    group('given puzzle groups', () {
      late Puzzle p1;
      late Puzzle p2;
      late Puzzle p3;

      Puzzle createStored(
        String id,
        String name, {
        PuzzleStatus status = PuzzleStatus.valid,
      }) => createTestPuzzle(id: id, name: name).copyWith(status: status);

      setUp(() async {
        p1 = createStored('p1', 'Villa');
        p2 = createStored('p2', 'Schloss');
        p3 = createStored('p3', 'Burg');
        await repository.savePuzzle(p1);
        await repository.savePuzzle(p2);
        await repository.savePuzzle(p3);
        await repository.saveGroup(
          const PuzzleGroup(id: 'g1', name: 'Krimis', puzzleIds: ['p2']),
        );
        await repository.saveGroup(const PuzzleGroup(id: 'g2', name: 'Leer'));
        await repository.saveTopLevelOrder(const [
          GroupOrderEntry('g1'),
          PuzzleOrderEntry('p1'),
          GroupOrderEntry('g2'),
          PuzzleOrderEntry('p3'),
        ]);
        await controller.loadPuzzles();
      });

      test('when loaded, then top-level items preserve interleaved order', () {
        expect(controller.topLevelItems, [
          GroupMenuItem(
            group: const PuzzleGroup(
              id: 'g1',
              name: 'Krimis',
              puzzleIds: ['p2'],
            ),
            puzzles: [p2],
          ),
          PuzzleMenuItem(p1),
          const GroupMenuItem(
            group: PuzzleGroup(id: 'g2', name: 'Leer'),
            puzzles: [],
          ),
          PuzzleMenuItem(p3),
        ]);
        expect(controller.activeGroupId, isNull);
        expect(controller.activeGroup, isNull);
        expect(controller.activeGroupPuzzles, isEmpty);
        expect(controller.visiblePuzzles.map((puzzle) => puzzle.id), [
          'p1',
          'p3',
        ]);
      });

      test('when a group is created, then it is stored empty at the bottom '
          'and duplicate names are allowed', () async {
        await controller.createGroup('Krimis');

        expect(controller.groups.map((group) => (group.id, group.name)), [
          ('g1', 'Krimis'),
          ('g2', 'Leer'),
          ('uploaded-1', 'Krimis'),
        ]);
        expect(
          controller.topLevelItems.last,
          const GroupMenuItem(
            group: PuzzleGroup(id: 'uploaded-1', name: 'Krimis'),
            puzzles: [],
          ),
        );
      });

      test('when a group is renamed, then the new name is persisted', () async {
        await controller.renameGroup('g1', 'Klassiker');

        expect(repository.groupsById['g1']?.name, 'Klassiker');
        expect(controller.groups.first.name, 'Klassiker');
      });

      test('when an empty group is deleted, then it is removed', () async {
        await controller.deleteGroup('g2');

        expect(repository.groupsById.containsKey('g2'), isFalse);
        expect(controller.groups.map((group) => group.id), ['g1']);
      });

      test('when a non-empty group is deleted, then it fails', () async {
        await expectLater(controller.deleteGroup('g1'), throwsStateError);

        expect(repository.groupsById.containsKey('g1'), isTrue);
      });

      test('when entering and exiting a group, then active view updates and '
          'selection clears', () {
        controller.togglePuzzleSelected('p1');
        expect(controller.selectedPuzzleIds, {'p1'});

        controller.enterGroup('g1');

        expect(controller.activeGroupId, 'g1');
        expect(controller.activeGroup?.name, 'Krimis');
        expect(controller.activeGroupPuzzles.map((puzzle) => puzzle.id), [
          'p2',
        ]);
        expect(controller.visiblePuzzles.map((puzzle) => puzzle.id), ['p2']);
        expect(controller.selectedPuzzleIds, isEmpty);

        controller.togglePuzzleSelected('p2');
        expect(controller.selectedPuzzleIds, {'p2'});

        controller.exitGroup();

        expect(controller.activeGroupId, isNull);
        expect(controller.activeGroup, isNull);
        expect(controller.selectedPuzzleIds, isEmpty);
      });

      test('when entering an unknown group, then nothing changes', () {
        controller.togglePuzzleSelected('p1');

        controller.enterGroup('missing');

        expect(controller.activeGroupId, isNull);
        expect(controller.selectedPuzzleIds, {'p1'});
      });

      test('when the active group is deleted, then nothing changes', () async {
        controller.enterGroup('g2');

        await controller.deleteGroup('g2');

        expect(repository.groupsById.containsKey('g2'), isTrue);
        expect(controller.activeGroupId, 'g2');
        expect(controller.activeGroup?.id, 'g2');
      });

      test('exposes move target groups excluding the active group', () {
        expect(controller.moveTargetGroups.map((group) => group.id), [
          'g1',
          'g2',
        ]);

        controller.enterGroup('g1');

        expect(controller.moveTargetGroups.map((group) => group.id), ['g2']);
      });

      test('selection is scoped to the current view', () {
        controller.toggleAllSelected();
        expect(controller.selectedPuzzleIds, {'p1', 'p3'});
        expect(controller.allSelected, isTrue);

        controller.togglePuzzleSelected('p2');
        expect(controller.isSelected('p2'), isFalse);

        controller.enterGroup('g1');
        controller.toggleAllSelected();
        expect(controller.selectedPuzzleIds, {'p2'});
        expect(controller.allSelected, isTrue);

        controller.togglePuzzleSelected('p1');
        expect(controller.isSelected('p1'), isFalse);
      });

      test('movable is true at top level when groups exist', () {
        expect(controller.movable, isTrue);
      });

      test('movable is true inside the only group', () async {
        await controller.deleteGroup('g2');
        controller.enterGroup('g1');

        expect(controller.movable, isTrue);
      });

      test('movable is false at top level when no groups exist', () async {
        await controller.movePuzzles(['p2'], const UngroupedDestination());
        await controller.deleteGroup('g1');
        await controller.deleteGroup('g2');

        expect(controller.movable, isFalse);
      });

      test('when top-level puzzles are moved to a group, then they append in '
          'relative view order and leave selection', () async {
        controller
          ..togglePuzzleSelected('p3')
          ..togglePuzzleSelected('p1');

        await controller.movePuzzles([
          'p3',
          'p1',
        ], const GroupDestination('g1'));

        expect(repository.groupsById['g1']?.puzzleIds, ['p2', 'p1', 'p3']);
        expect(controller.topLevelItems.map((item) => item.id), ['g1', 'g2']);
        expect(controller.selectedPuzzleIds, isEmpty);
      });

      test('when puzzles inside a group are moved to another group, then they '
          'append in relative view order and leave selection', () async {
        await repository.savePuzzle(createStored('p4', 'Turm'));
        await repository.saveGroup(
          const PuzzleGroup(id: 'g1', name: 'Krimis', puzzleIds: ['p4', 'p2']),
        );
        await controller.loadPuzzles();
        controller
          ..enterGroup('g1')
          ..toggleAllSelected();

        await controller.movePuzzles([
          'p2',
          'p4',
        ], const GroupDestination('g2'));

        expect(repository.groupsById['g1']?.puzzleIds, isEmpty);
        expect(repository.groupsById['g2']?.puzzleIds, ['p4', 'p2']);
        expect(controller.activeGroupPuzzles, isEmpty);
        expect(controller.selectedPuzzleIds, isEmpty);
      });

      test('when puzzles are moved to ungrouped, then they append to top-level '
          'order in relative view order and leave selection', () async {
        await repository.savePuzzle(createStored('p4', 'Turm'));
        await repository.saveGroup(
          const PuzzleGroup(id: 'g1', name: 'Krimis', puzzleIds: ['p4', 'p2']),
        );
        await controller.loadPuzzles();
        controller
          ..enterGroup('g1')
          ..toggleAllSelected();

        await controller.movePuzzles([
          'p2',
          'p4',
        ], const UngroupedDestination());

        expect(repository.groupsById['g1']?.puzzleIds, isEmpty);
        expect(controller.topLevelItems.map((item) => item.id), [
          'g1',
          'p1',
          'g2',
          'p3',
          'p4',
          'p2',
        ]);
        expect(repository.topLevelOrder, const [
          GroupOrderEntry('g1'),
          PuzzleOrderEntry('p1'),
          GroupOrderEntry('g2'),
          PuzzleOrderEntry('p3'),
          PuzzleOrderEntry('p4'),
          PuzzleOrderEntry('p2'),
        ]);
        expect(controller.selectedPuzzleIds, isEmpty);
      });

      test('when a top-level item is moved, then interleaved order is '
          'persisted', () async {
        await controller.moveTopLevelItem(oldIndex: 0, newIndex: 2);

        expect(controller.topLevelItems.map((item) => item.id), [
          'p1',
          'g2',
          'g1',
          'p3',
        ]);
        expect(repository.topLevelOrder, const [
          PuzzleOrderEntry('p1'),
          GroupOrderEntry('g2'),
          GroupOrderEntry('g1'),
          PuzzleOrderEntry('p3'),
        ]);
      });

      test('when a puzzle inside the active group is moved, then group order '
          'is persisted', () async {
        await repository.savePuzzle(createStored('p4', 'Turm'));
        await repository.saveGroup(
          const PuzzleGroup(id: 'g1', name: 'Krimis', puzzleIds: ['p2', 'p4']),
        );
        await controller.loadPuzzles();
        controller.enterGroup('g1');

        await controller.moveGroupPuzzle(oldIndex: 1, newIndex: 0);

        expect(controller.activeGroupPuzzles.map((puzzle) => puzzle.id), [
          'p4',
          'p2',
        ]);
        expect(repository.groupsById['g1']?.puzzleIds, ['p4', 'p2']);
      });

      test(
        'when moveGroupPuzzle is called at top level, then nothing changes',
        () async {
          await controller.moveGroupPuzzle(oldIndex: 0, newIndex: 1);

          expect(controller.topLevelItems.map((item) => item.id), [
            'g1',
            'p1',
            'g2',
            'p3',
          ]);
        },
      );

      test('when a puzzle is created inside a group, then it is appended to '
          'the active group', () async {
        controller.enterGroup('g1');

        await controller.createPuzzle(
          name: 'Turm',
          columnCount: 5,
          rowCount: 4,
        );

        expect(repository.groupsById['g1']?.puzzleIds, ['p2', 'new-id']);
        expect(controller.activeGroupPuzzles.map((puzzle) => puzzle.id), [
          'p2',
          'new-id',
        ]);
        expect(
          controller.topLevelItems.any((item) => item.id == 'new-id'),
          isFalse,
        );
      });

      test('when a readable puzzle is uploaded inside a group, then it is '
          'appended to the active group', () async {
        fileExchange.pickedContents = const PuzzleJsonCodec().encode(
          createTestPuzzle(id: 'external', name: 'Turm'),
        );
        controller.enterGroup('g1');

        await controller.uploadPuzzle();

        expect(repository.groupsById['g1']?.puzzleIds, ['p2', 'uploaded-1']);
        expect(controller.activeGroupPuzzles.map((puzzle) => puzzle.id), [
          'p2',
          'uploaded-1',
        ]);
        expect(
          controller.topLevelItems.any((item) => item.id == 'uploaded-1'),
          isFalse,
        );
      });

      test('when an upgradeable puzzle is uploaded inside a group, then it '
          'stays top-level unreadable and is not added to the group', () async {
        const migratingCodec = PuzzleJsonCodec(
          migrations: SchemaMigrationRegistry(
            latestVersion: PuzzleJsonCodec.schemaVersion,
            steps: {PuzzleJsonCodec.schemaVersion - 1: _keepJson},
          ),
        );
        final migratingController = createController(migratingCodec);
        await migratingController.loadPuzzles();
        migratingController.enterGroup('g1');
        fileExchange.pickedContents = jsonEncode({
          ..._decodeJsonObject(
            migratingCodec.encode(createTestPuzzle(id: 'file', name: 'Altbau')),
          ),
          'schemaVersion': PuzzleJsonCodec.schemaVersion - 1,
        });

        await migratingController.uploadPuzzle();

        expect(repository.groupsById['g1']?.puzzleIds, ['p2']);
        expect(
          migratingController.unreadablePuzzles.map((puzzle) => puzzle.id),
          ['uploaded-1'],
        );
      });

      test('when puzzles are copied to ungrouped, then independent copies '
          'keep their data and names, append in relative view order, and '
          'leave selection', () async {
        final original = p1.copyWith(
          description: 'Geheim',
          colorScheme: () => AppColorScheme.sageOat,
          difficulty: () => 3,
        );
        await repository.savePuzzle(original);
        await controller.loadPuzzles();
        controller
          ..togglePuzzleSelected('p3')
          ..togglePuzzleSelected('p1');

        await controller.copyPuzzles([
          'p3',
          'p1',
        ], const UngroupedDestination());

        expect(
          await repository.getPuzzle('uploaded-1'),
          original.copyWith(id: 'uploaded-1'),
        );
        expect(
          await repository.getPuzzle('uploaded-2'),
          p3.copyWith(id: 'uploaded-2'),
        );
        expect(controller.topLevelItems.map((item) => item.id), [
          'g1',
          'p1',
          'g2',
          'p3',
          'uploaded-1',
          'uploaded-2',
        ]);
        expect(repository.topLevelOrder, const [
          GroupOrderEntry('g1'),
          PuzzleOrderEntry('p1'),
          GroupOrderEntry('g2'),
          PuzzleOrderEntry('p3'),
          PuzzleOrderEntry('uploaded-1'),
          PuzzleOrderEntry('uploaded-2'),
        ]);
        expect(controller.selectedPuzzleIds, isEmpty);
      });

      test(
        'when puzzles are copied to a group, then copies append in '
        'relative view order with original names and originals stay put',
        () async {
          controller
            ..togglePuzzleSelected('p3')
            ..togglePuzzleSelected('p1');

          await controller.copyPuzzles([
            'p3',
            'p1',
          ], const GroupDestination('g1'));

          expect(repository.groupsById['g1']?.puzzleIds, [
            'p2',
            'uploaded-1',
            'uploaded-2',
          ]);
          expect((await repository.getPuzzle('uploaded-1'))?.name, 'Villa');
          expect((await repository.getPuzzle('uploaded-2'))?.name, 'Burg');
          expect(controller.topLevelItems.map((item) => item.id), [
            'g1',
            'p1',
            'g2',
            'p3',
          ]);
          expect(controller.selectedPuzzleIds, isEmpty);
        },
      );

      test(
        'when puzzles inside a group are copied to the same group, then '
        'copies append at the end of that group with original names',
        () async {
          await repository.savePuzzle(createStored('p4', 'Turm'));
          await repository.saveGroup(
            const PuzzleGroup(
              id: 'g1',
              name: 'Krimis',
              puzzleIds: ['p2', 'p4'],
            ),
          );
          await controller.loadPuzzles();
          controller
            ..enterGroup('g1')
            ..toggleAllSelected();

          await controller.copyPuzzles([
            'p4',
            'p2',
          ], const GroupDestination('g1'));

          expect(repository.groupsById['g1']?.puzzleIds, [
            'p2',
            'p4',
            'uploaded-1',
            'uploaded-2',
          ]);
          expect(
            controller.activeGroupPuzzles.map(
              (puzzle) => (puzzle.id, puzzle.name),
            ),
            [
              ('p2', 'Schloss'),
              ('p4', 'Turm'),
              ('uploaded-1', 'Schloss'),
              ('uploaded-2', 'Turm'),
            ],
          );
          expect(controller.selectedPuzzleIds, isEmpty);
        },
      );

      test(
        'when puzzles are copied to an unknown group, then nothing changes',
        () async {
          await controller.copyPuzzles([
            'p1',
          ], const GroupDestination('missing'));

          expect(controller.puzzles.map((puzzle) => puzzle.id).toSet(), {
            'p1',
            'p2',
            'p3',
          });
        },
      );
    });
  });
}

Map<String, Object?> _decodeJsonObject(String json) =>
    switch (jsonDecode(json)) {
      final Map<String, Object?> object => object,
      final other => fail('Expected JSON object, got $other'),
    };

Map<String, Object?> _keepJson(Map<String, Object?> json) => json;
