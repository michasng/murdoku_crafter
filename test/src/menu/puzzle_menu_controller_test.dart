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
          nameGenerator: CharacterNameGenerator(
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

    test('when a valid puzzle is printed, then the printer gets it', () async {
      final puzzle = createTestPuzzle(
        id: '1',
        name: 'Villa',
      ).copyWith(status: PuzzleStatus.valid);

      await controller.printPuzzle(puzzle);

      expect(printer.printedPuzzles, [puzzle]);
    });

    test('when a puzzle that is not valid is printed, then it is refused', () {
      final puzzle = createTestPuzzle(id: '1', name: 'Villa');

      expect(() => controller.printPuzzle(puzzle), throwsArgumentError);
      expect(printer.printedPuzzles, isEmpty);
    });

    group('given a valid puzzle', () {
      final puzzle = createTestPuzzle(
        id: '1',
        name: 'Villa',
      ).copyWith(status: PuzzleStatus.valid);

      test('when printing, then it is printing until printing ends', () async {
        printer.dialog = Completer<void>();
        var notificationCount = 0;
        controller.addListener(() => notificationCount++);

        final printing = controller.printPuzzle(puzzle);

        expect(controller.isPrinting('1'), isTrue);
        expect(notificationCount, 1);

        printer.dialog?.complete();
        await printing;

        expect(controller.isPrinting('1'), isFalse);
        expect(notificationCount, 2);
      });

      test('when printing fails, then it is no longer printing', () async {
        printer.failure = StateError('no printer');

        await expectLater(controller.printPuzzle(puzzle), throwsStateError);

        expect(controller.isPrinting('1'), isFalse);
      });

      test(
        'when printing while another print runs, then it is refused',
        () async {
          printer.dialog = Completer<void>();
          final other = puzzle.copyWith(id: '2');

          final printing = controller.printPuzzle(puzzle);
          await controller.printPuzzle(other);
          printer.dialog?.complete();
          await printing;

          expect(printer.printedPuzzles, [puzzle]);
        },
      );
    });

    group('given valid and invalid stored puzzles', () {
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
        await controller.loadPuzzles();
      });

      test('when all are selected, then only valid puzzles are', () {
        controller.toggleAllSelected();

        expect(controller.selectedPuzzleIds, {'1', '3'});
        expect(controller.allSelected, isTrue);
        expect(controller.isSelected('1'), isTrue);
        expect(controller.isSelected('2'), isFalse);
      });

      test('when all are selected again, then none are', () {
        controller
          ..toggleAllSelected()
          ..toggleAllSelected();

        expect(controller.selectedPuzzleIds, isEmpty);
        expect(controller.allSelected, isFalse);
      });

      test('when an invalid puzzle is toggled, then it stays unselected', () {
        controller.togglePuzzleSelected('2');

        expect(controller.selectedPuzzleIds, isEmpty);
      });

      test(
        'when a selected puzzle is deleted, then it is deselected',
        () async {
          controller.toggleAllSelected();

          await controller.deletePuzzle('1');

          expect(controller.selectedPuzzleIds, {'3'});
        },
      );

      test(
        'when a selected puzzle becomes invalid, then it is deselected',
        () async {
          controller.toggleAllSelected();

          await repository.savePuzzle(
            createStored('1', status: PuzzleStatus.invalid),
          );
          await controller.loadPuzzles();

          expect(controller.selectedPuzzleIds, {'3'});
        },
      );

      test(
        'when selected are printed, then they print in menu order',
        () async {
          controller.toggleAllSelected();
          await controller.movePuzzle(oldIndex: 0, newIndex: 2);

          await controller.printSelected();

          expect(printer.printedBatches.single.map((puzzle) => puzzle.id), [
            '3',
            '1',
          ]);
        },
      );

      test('when nothing is selected, then nothing is printed', () async {
        await controller.printSelected();

        expect(printer.printedBatches, isEmpty);
      });

      test(
        'when printing selected, then progress is set until it ends',
        () async {
          printer.batchProgress = (page: 3, pageCount: 12);
          printer.dialog = Completer<void>();
          controller.toggleAllSelected();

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
        controller.toggleAllSelected();

        await expectLater(controller.printSelected(), throwsStateError);

        expect(controller.printing, isFalse);
      });

      test(
        'when a puzzle prints while a batch prints, then it is refused',
        () async {
          printer.dialog = Completer<void>();
          controller.toggleAllSelected();

          final printing = controller.printSelected();
          await controller.printPuzzle(controller.puzzles.first);
          printer.dialog?.complete();
          await printing;

          expect(printer.printedPuzzles, isEmpty);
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
            errorMessage: 'Unexpected character',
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
                  errorMessage: 'Unexpected character',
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
  });
}

Map<String, Object?> _decodeJsonObject(String json) =>
    switch (jsonDecode(json)) {
      final Map<String, Object?> object => object,
      final other => fail('Expected JSON object, got $other'),
    };

Map<String, Object?> _keepJson(Map<String, Object?> json) => json;
