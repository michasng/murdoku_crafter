import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/app/index.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/editor/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';
import 'package:murdoku_crafter/src/menu/index.dart';
import 'package:murdoku_crafter/src/persistence/index.dart';
import 'package:murdoku_crafter/src/play/index.dart';
import 'package:murdoku_crafter/src/print/index.dart';
import 'package:murdoku_crafter/src/theme/index.dart';
import 'package:murdoku_crafter/src/visualization/index.dart';

import '../app/app_update_source_fake.dart';
import '../create_test_puzzle.dart';
import '../create_test_skin_picker.dart';
import '../domain/name_source_fake.dart';
import '../file_exchange/file_exchange_fake.dart';
import '../persistence/puzzle_repository_fake.dart';
import '../print/puzzle_printer_spy.dart';
import '../random_stub.dart';
import '../solver/puzzle_solver_stub.dart';
import '../theme/color_scheme_repository_fake.dart';

void main() {
  group('MenuScreen', () {
    late PuzzleRepositoryFake repository;
    late FileExchangeFake fileExchange;
    late PuzzlePrinterSpy printer;

    setUp(() async {
      repository = PuzzleRepositoryFake();
      fileExchange = FileExchangeFake();
      printer = PuzzlePrinterSpy();
      await repository.savePuzzle(createTestPuzzle(id: '1', name: 'Villa'));
    });

    Future<void> showMenu(
      WidgetTester tester, {
      ThemeData? globalTheme,
      PuzzleJsonCodec codec = const PuzzleJsonCodec(),
      AppUpdateController? updateController,
    }) async {
      var generatedIdCount = 0;
      var newPuzzleIdCount = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: globalTheme,
          home: MenuScreen(
            controller: PuzzleMenuController(
              repository: repository,
              puzzleFactory: PuzzleFactory(
                skinPicker: createTestSkinPicker(),
                nameGenerator: PersonNameGenerator(
                  random: RandomStub(0),
                  nameSource: const NameSourceFake(),
                ),
                generatePuzzleId: () => newPuzzleIdCount++ == 0
                    ? 'new-id'
                    : 'new-id-$newPuzzleIdCount',
              ),
              codec: codec,
              fileExchange: fileExchange,
              printer: printer,
              generatePuzzleId: () => generatedIdCount++ == 0
                  ? 'uploaded-id'
                  : 'generated-id-$generatedIdCount',
            ),
            createEditorController: (puzzle) => PuzzleEditorController(
              repository: repository,
              skinPicker: createTestSkinPicker(),
              nameGenerator: PersonNameGenerator(
                random: RandomStub(0),
                nameSource: const NameSourceFake(),
              ),
              solver: PuzzleSolverStub().solve,
              puzzle: puzzle,
            ),
            createReplayController: (puzzle, result) =>
                SolverReplayController(puzzle: puzzle, result: result),
            createPlayController: (puzzle) =>
                PlaySessionController(puzzle: puzzle),
            themeController: ThemeController(
              repository: ColorSchemeRepositoryFake(),
            ),
            updateController: updateController,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> choosePuzzleAction(WidgetTester tester, Finder action) async {
      await tester.tap(action);
      await tester.pumpAndSettle();
    }

    Future<void> choosePuzzleMenuAction(
      WidgetTester tester,
      String label, {
      int index = 0,
    }) async {
      await tester.tap(find.byTooltip('Weitere Aktionen').at(index));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    group('given several puzzles', () {
      setUp(() async {
        await repository.savePuzzle(createTestPuzzle(id: '2', name: 'Anker'));
      });

      Future<List<String>> listedNames(WidgetTester tester) async => [
        for (final tile in tester.widgetList<ListTile>(find.byType(ListTile)))
          (tile.title! as Text).data!,
      ];

      testWidgets('when a drag handle is dragged, then the puzzle moves', (
        tester,
      ) async {
        await showMenu(tester);

        await tester.drag(
          find.byIcon(Icons.drag_handle).first,
          const Offset(0, 100),
        );
        await tester.pumpAndSettle();

        expect(await listedNames(tester), ['Villa', 'Anker']);
        expect(repository.topLevelOrder, const [
          PuzzleOrderEntry('1'),
          PuzzleOrderEntry('2'),
        ]);
      });

      testWidgets('when a card is dragged outside its handle, then the order '
          'stays', (tester) async {
        await showMenu(tester);

        await tester.drag(find.text('Villa'), const Offset(0, 300));
        await tester.pumpAndSettle();

        expect(await listedNames(tester), ['Anker', 'Villa']);
      });
    });

    testWidgets('when a puzzle is deleted and confirmed, then it disappears', (
      tester,
    ) async {
      await showMenu(tester);

      await choosePuzzleMenuAction(tester, 'Löschen');
      await tester.tap(find.widgetWithText(FilledButton, 'Löschen'));
      await tester.pumpAndSettle();

      expect(find.text('Villa'), findsNothing);
      expect(repository.puzzlesById, isEmpty);
    });

    testWidgets('when deleting is cancelled, then the puzzle remains', (
      tester,
    ) async {
      await showMenu(tester);

      await choosePuzzleMenuAction(tester, 'Löschen');
      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();

      expect(find.text('Villa'), findsOneWidget);
      expect(repository.puzzlesById.keys, ['1']);
    });

    testWidgets('when a puzzle is downloaded, then its file is offered', (
      tester,
    ) async {
      await showMenu(tester);

      await choosePuzzleMenuAction(tester, 'Herunterladen');

      expect(fileExchange.downloadedFiles.map((file) => file.fileName), [
        'Villa.json',
      ]);
    });

    group('given valid puzzles', () {
      setUp(() async {
        for (final (id, name) in [('2', 'Schloss'), ('3', 'Burg')]) {
          await repository.savePuzzle(
            createTestPuzzle(
              id: id,
              name: name,
            ).copyWith(status: PuzzleStatus.valid),
          );
        }
      });

      Finder puzzleCheckboxes() => find.descendant(
        of: find.byType(Card),
        matching: find.byType(Checkbox),
      );

      IconButton printSelectedButton(WidgetTester tester) =>
          tester.widget<IconButton>(
            find.ancestor(
              of: find.byTooltip('Ausgewählte drucken'),
              matching: find.byType(IconButton),
            ),
          );

      testWidgets('then every card has an enabled checkbox', (tester) async {
        await showMenu(tester);

        final checkboxes = tester
            .widgetList<Checkbox>(puzzleCheckboxes())
            .toList();

        expect(checkboxes.map((box) => box.onChanged != null), [
          true,
          true,
          true,
        ]);
      });

      testWidgets('when none is selected, then print selected is disabled', (
        tester,
      ) async {
        await showMenu(tester);

        expect(printSelectedButton(tester).onPressed, isNull);
      });

      testWidgets(
        'when select all is toggled, then all puzzles are '
        'selected and print is disabled while an invalid puzzle is selected',
        (tester) async {
          await showMenu(tester);

          await tester.tap(find.byTooltip('Alle auswählen'));
          await tester.pump();

          expect(
            tester.widgetList<Checkbox>(puzzleCheckboxes()).map((b) => b.value),
            [true, true, true],
          );
          expect(printSelectedButton(tester).onPressed, isNull);
        },
      );

      testWidgets('when print selected is pressed and cancelled, then the '
          'preview closes without printing', (tester) async {
        await showMenu(tester);
        await tester.tap(puzzleCheckboxes().at(0));
        await tester.pump();

        await tester.tap(find.byTooltip('Ausgewählte drucken'));
        await tester.pumpAndSettle();

        expect(find.byType(PrintPreviewDialog), findsOneWidget);
        expect(printer.printedBatches, isEmpty);

        await tester.tap(find.text('Abbrechen'));
        await tester.pumpAndSettle();

        expect(find.byType(PrintPreviewDialog), findsNothing);
        expect(printer.printedBatches, isEmpty);
      });

      testWidgets('when print selected is confirmed in the preview, then the '
          'selection prints as a batch with the chosen margins', (
        tester,
      ) async {
        await showMenu(tester);
        await tester.tap(puzzleCheckboxes().at(0));
        await tester.pump();

        await tester.tap(find.byTooltip('Ausgewählte drucken'));
        await tester.pumpAndSettle();
        tester
            .widget<Slider>(
              find.descendant(
                of: find.ancestor(
                  of: find.textContaining('Links:'),
                  matching: find.byType(Row),
                ),
                matching: find.byType(Slider),
              ),
            )
            .onChanged
            ?.call(3.0);
        await tester.pump();
        await tester.tap(find.text('Drucken'));
        await tester.pumpAndSettle();

        expect(printer.printedBatches.single.map((puzzle) => puzzle.name), [
          'Burg',
        ]);
        expect(
          printer.printedHorizontalMargins.single,
          const PrintHorizontalMargins(leftCentimeters: 3.0),
        );
      });

      testWidgets('when a batch prints, then the preview closes, progress '
          'shows, and print selected is disabled', (tester) async {
        printer.batchProgress = (page: 3, pageCount: 12);
        printer.dialog = Completer<void>();
        await showMenu(tester);
        await tester.tap(puzzleCheckboxes().at(0));
        await tester.pump();
        await tester.tap(puzzleCheckboxes().at(1));
        await tester.pump();

        await tester.tap(find.byTooltip('Ausgewählte drucken'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Drucken'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(PrintPreviewDialog), findsNothing);
        expect(find.text('3 / 12'), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(printSelectedButton(tester).onPressed, isNull);

        printer.dialog?.complete();
        await tester.pumpAndSettle();
      });

      testWidgets('when a selected puzzle is deleted, then it leaves the '
          'selection', (tester) async {
        await showMenu(tester);
        await tester.tap(puzzleCheckboxes().at(0));
        await tester.pump();
        await tester.tap(puzzleCheckboxes().at(1));
        await tester.pump();

        await choosePuzzleMenuAction(tester, 'Löschen', index: 1);
        await tester.tap(find.widgetWithText(FilledButton, 'Löschen'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Ausgewählte drucken'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Drucken'));
        await tester.pumpAndSettle();

        expect(printer.printedBatches.single.map((puzzle) => puzzle.name), [
          'Burg',
        ]);
      });
    });

    testWidgets('given a failing printer, then a failure message shows', (
      tester,
    ) async {
      await repository.savePuzzle(
        createTestPuzzle(
          id: '2',
          name: 'Schloss',
        ).copyWith(status: PuzzleStatus.valid),
      );
      printer.failure = StateError('no printer');
      await showMenu(tester);

      await tester.tap(
        find.descendant(
          of: find.ancestor(
            of: find.text('Schloss'),
            matching: find.byType(Card),
          ),
          matching: find.byType(Checkbox),
        ),
      );
      await tester.pump();
      await tester.tap(find.byTooltip('Ausgewählte drucken'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Drucken'));
      await tester.pumpAndSettle();

      expect(find.text('Drucken fehlgeschlagen'), findsOneWidget);
    });

    testWidgets('when a puzzle file is uploaded, then it is listed', (
      tester,
    ) async {
      fileExchange.pickedContents = const PuzzleJsonCodec().encode(
        createTestPuzzle(id: '1', name: 'Schloss'),
      );
      await showMenu(tester);

      await tester.tap(find.byTooltip('Rätsel hochladen'));
      await tester.pumpAndSettle();

      expect(find.text('Schloss'), findsOneWidget);
    });

    testWidgets('when an invalid file is uploaded, then an error is shown', (
      tester,
    ) async {
      fileExchange.pickedContents = '{not json';
      await showMenu(tester);

      await tester.tap(find.byTooltip('Rätsel hochladen'));
      await tester.pumpAndSettle();

      expect(
        find.text('Die Datei enthält kein gültiges Rätsel.'),
        findsOneWidget,
      );
      expect(repository.puzzlesById.keys, ['1']);
    });

    testWidgets('when a puzzle is edited and saved, then the menu shows it', (
      tester,
    ) async {
      await showMenu(tester);

      await choosePuzzleAction(tester, find.text('Bearbeiten'));
      await tester.tap(find.byTooltip('Einstellungen'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Name'),
        'Schloss',
      );
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Speichern'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.widgetWithText(ListTile, 'Schloss'), findsOneWidget);
    });

    testWidgets('when settings are confirmed, then they are saved at once', (
      tester,
    ) async {
      await showMenu(tester);

      await choosePuzzleMenuAction(tester, 'Einstellungen');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Name'),
        'Schloss',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Beschreibung'),
        'Ein Krimi',
      );
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(ListTile, 'Schloss'), findsOneWidget);
      expect(find.text('Ein Krimi'), findsNothing);
      expect(repository.puzzlesById['1']?.name, 'Schloss');
      expect(repository.puzzlesById['1']?.description, 'Ein Krimi');
    });

    group('given a puzzle with its own color scheme', () {
      Color backgroundOf(WidgetTester tester) =>
          Theme.of(tester.element(find.byType(Scaffold).last))
              .scaffoldBackgroundColor;

      setUp(() async {
        await repository.savePuzzle(
          createTestPuzzle(id: '1', name: 'Villa').copyWith(
            colorScheme: () => AppColorScheme.sageOat,
            status: PuzzleStatus.valid,
            solution: () => const Solution({}),
          ),
        );
      });

      testWidgets('then the menu keeps the global color scheme', (
        tester,
      ) async {
        await showMenu(
          tester,
          globalTheme: buildTheme(ThemeController.defaultColorScheme),
        );

        expect(
          backgroundOf(tester),
          ThemeController.defaultColorScheme.background,
        );
      });

      testWidgets('when it is edited, then the editor uses it', (tester) async {
        await showMenu(tester);

        await choosePuzzleAction(tester, find.text('Bearbeiten'));

        expect(backgroundOf(tester), AppColorScheme.sageOat.background);
      });

      testWidgets('when it is edited and its color scheme is cleared, then '
          'the editor uses the global one', (tester) async {
        await showMenu(tester);
        await choosePuzzleAction(tester, find.text('Bearbeiten'));

        await tester.tap(find.byTooltip('Einstellungen'));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(DropdownButtonFormField<AppColorScheme?>));
        await tester.pumpAndSettle();
        final menu = find.byType(Scrollable).last;
        final item = find.descendant(of: menu, matching: find.text('Keins'));
        await tester.scrollUntilVisible(item, -100, scrollable: menu);
        await tester.ensureVisible(item);
        await tester.pumpAndSettle();
        await tester.tap(item);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Übernehmen'));
        await tester.pumpAndSettle();

        expect(
          backgroundOf(tester),
          ThemeController.defaultColorScheme.background,
        );
      });

      testWidgets('when it is played, then the game uses it', (tester) async {
        tester.view
          ..physicalSize = const Size(1200, 800)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await showMenu(tester);

        await choosePuzzleAction(tester, find.text('Spielen'));

        expect(backgroundOf(tester), AppColorScheme.sageOat.background);
      });
    });

    testWidgets('given a puzzle that is not valid, then it cannot be '
        'played', (tester) async {
      await showMenu(tester);

      final playButton = tester.widget<ButtonStyleButton>(
        find.ancestor(
          of: find.text('Spielen'),
          matching: find.bySubtype<ButtonStyleButton>(),
        ),
      );
      expect(playButton.enabled, isFalse);
    });

    group('given a valid puzzle', () {
      setUp(() async {
        await repository.savePuzzle(
          createTestPuzzle(id: '1', name: 'Villa').copyWith(
            status: PuzzleStatus.valid,
            solution: () => const Solution({}),
          ),
        );
      });

      Finder findPlacedSkins() => find.descendant(
        of: find.byType(PuzzleGridView),
        matching: find.byType(StandingSkinPicture),
      );

      testWidgets('when it is played, left and played again, then the game '
          'starts fresh', (tester) async {
        tester.view
          ..physicalSize = const Size(1200, 800)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await showMenu(tester);

        await choosePuzzleAction(tester, find.text('Spielen'));
        await tester.longPressAt(
          tester.getCenter(
            find.descendant(
              of: find.byType(PuzzleGridView),
              matching: find.byType(CustomPaint),
            ),
          ),
        );
        await tester.pump();
        expect(findPlacedSkins(), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        await choosePuzzleAction(tester, find.text('Spielen'));

        expect(find.byType(PlayScreen), findsOneWidget);
        expect(findPlacedSkins(), findsNothing);
      });
    });

    testWidgets('then each puzzle is labelled with its status or difficulty', (
      tester,
    ) async {
      final villa = createTestPuzzle(id: '1', name: 'Villa');
      await repository.savePuzzle(
        villa.copyWith(
          id: '2',
          name: 'Schloss',
          status: PuzzleStatus.valid,
          solution: () => const Solution({}),
          difficulty: () => 42,
        ),
      );
      await repository.savePuzzle(
        villa.copyWith(id: '3', name: 'Burg', status: PuzzleStatus.invalid),
      );
      await showMenu(tester);

      expect(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Schloss'),
          matching: find.text('Schwierigkeit: 42'),
        ),
        findsOneWidget,
      );
      expect(find.widgetWithText(ListTile, 'ungeprüft'), findsOneWidget);
      expect(find.widgetWithText(ListTile, 'ungültig'), findsOneWidget);
      expect(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Schloss'),
          matching: find.textContaining('ung'),
        ),
        findsNothing,
      );
    });

    group('given unreadable puzzles', () {
      const migratingCodec = PuzzleJsonCodec(
        migrations: SchemaMigrationRegistry(
          latestVersion: PuzzleJsonCodec.schemaVersion,
          steps: {PuzzleJsonCodec.schemaVersion - 1: _keepJson},
        ),
      );
      const latestVersion = PuzzleJsonCodec.schemaVersion;
      const supportedVersion = latestVersion - 1;

      String encodeAtVersion(String id, String name, int version) =>
          jsonEncode({
            ...jsonDecode(
              migratingCodec.encode(createTestPuzzle(id: id, name: name)),
            ) as Map<String, Object?>,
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

      setUp(() async {
        await repository.saveUnreadablePuzzle(
          upgradeableAt('old', 'Altbau', supportedVersion),
        );
      });

      Finder deleteButtonFor(String name) => find.descendant(
        of: find.widgetWithText(Card, name),
        matching: find.byTooltip('Löschen'),
      );

      Finder downloadButtonFor(String name) => find.descendant(
        of: find.widgetWithText(Card, name),
        matching: find.byTooltip('Herunterladen'),
      );

      testWidgets('then they are listed below normal puzzles under a heading', (
        tester,
      ) async {
        await showMenu(tester, codec: migratingCodec);

        expect(
          tester.getTopLeft(find.text('Altbau')).dy,
          greaterThan(tester.getTopLeft(find.text('Villa')).dy),
        );
        expect(find.text('Unlesbare Rätsel'), findsOneWidget);
      });

      testWidgets('given no unreadable puzzles, then the heading is hidden', (
        tester,
      ) async {
        repository.unreadablePuzzlesById.clear();

        await showMenu(tester, codec: migratingCodec);

        expect(find.text('Unlesbare Rätsel'), findsNothing);
      });

      testWidgets('given only unreadable puzzles, then they are still listed', (
        tester,
      ) async {
        repository.puzzlesById.clear();

        await showMenu(tester, codec: migratingCodec);

        expect(find.text('Altbau'), findsOneWidget);
        expect(find.text('Noch keine Rätsel'), findsNothing);
      });

      testWidgets(
        'when upgradeable, then it shows version subtitle, upgrade button, '
        'and delete',
        (tester) async {
          await showMenu(tester, codec: migratingCodec);

          expect(
            find.descendant(
              of: find.widgetWithText(ListTile, 'Altbau'),
              matching: find.text('Veraltet (Version $supportedVersion)'),
            ),
            findsOneWidget,
          );
          expect(
            find.text('Aktualisieren zu Version $latestVersion'),
            findsOneWidget,
          );
          expect(deleteButtonFor('Altbau'), findsOneWidget);
        },
      );

      testWidgets(
        'when unsupported version, then it shows unsupported subtitle and '
        'only delete',
        (tester) async {
          await repository.saveUnreadablePuzzle(
            unsupportedAt('old', 'Altbau', 1),
          );
          await showMenu(tester, codec: migratingCodec);

          expect(
            find.descendant(
              of: find.widgetWithText(ListTile, 'Altbau'),
              matching: find.text('Nicht unterstützte Version (Version 1)'),
            ),
            findsOneWidget,
          );
          expect(find.textContaining('Aktualisieren'), findsNothing);
          expect(deleteButtonFor('Altbau'), findsOneWidget);
        },
      );

      testWidgets('when broken, then it shows error subtitle and only delete', (
        tester,
      ) async {
        repository.unreadablePuzzlesById.clear();
        await repository.saveUnreadablePuzzle(
          const BrokenPuzzle(
            id: 'broken-1',
            name: 'Kaputtes Haus',
            rawJson: '{bad',
            errorMessage: 'Unexpected person',
          ),
        );
        await showMenu(tester, codec: migratingCodec);

        expect(
          find.descendant(
            of: find.widgetWithText(ListTile, 'Kaputtes Haus'),
            matching: find.text('Beschädigt: Unexpected person'),
          ),
          findsOneWidget,
        );
        expect(find.textContaining('Aktualisieren'), findsNothing);
        expect(deleteButtonFor('Kaputtes Haus'), findsOneWidget);
      });

      testWidgets(
        'when Aktualisieren is pressed, then the upgraded puzzle replaces '
        'the outdated one',
        (tester) async {
          await showMenu(tester, codec: migratingCodec);

          await tester.tap(
            find.text('Aktualisieren zu Version $latestVersion'),
          );
          await tester.pumpAndSettle();

          expect(find.text('Altbau'), findsOneWidget);
          expect(find.text('Unlesbare Rätsel'), findsNothing);
          expect(repository.puzzlesById['uploaded-id']?.name, 'Altbau');
          expect(repository.unreadablePuzzlesById, isEmpty);
        },
      );

      testWidgets(
        'when Aktualisieren fails, then the outdated puzzle stays and an '
        'error shows',
        (tester) async {
          final brokenUpgradeable = UpgradeablePuzzle(
            id: 'old',
            name: 'Altbau',
            schemaVersion: supportedVersion,
            rawJson: '{"schemaVersion":$supportedVersion,"name":"Altbau"}',
          );
          await repository.saveUnreadablePuzzle(brokenUpgradeable);
          await showMenu(tester, codec: migratingCodec);

          await tester.tap(
            find.text('Aktualisieren zu Version $latestVersion'),
          );
          await tester.pumpAndSettle();

          expect(
            find.text('Aktualisieren fehlgeschlagen: Not a puzzle'),
            findsOneWidget,
          );
          expect(find.text('Unlesbare Rätsel'), findsOneWidget);
          expect(repository.unreadablePuzzlesById['old'], brokenUpgradeable);
          expect(repository.puzzlesById.keys, ['1']);
        },
      );

      testWidgets('when Delete is confirmed, then it disappears', (
        tester,
      ) async {
        await showMenu(tester, codec: migratingCodec);

        await tester.tap(deleteButtonFor('Altbau'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Löschen'));
        await tester.pumpAndSettle();

        expect(find.text('Altbau'), findsNothing);
        expect(repository.unreadablePuzzlesById, isEmpty);
      });

      group('when Download is pressed', () {
        for (final (description, puzzle, expectedFileName, expectedContents)
            in [
              (
                'on an upgradeable puzzle',
                upgradeableAt('old', 'Altbau', supportedVersion),
                'Altbau.json',
                encodeAtVersion('old', 'Altbau', supportedVersion),
              ),
              (
                'on an unsupported-version puzzle',
                unsupportedAt('legacy', 'Uralt', 1),
                'Uralt.json',
                encodeAtVersion('legacy', 'Uralt', 1),
              ),
              (
                'on a broken puzzle',
                const BrokenPuzzle(
                  id: 'broken-1',
                  name: 'Kaputtes Haus',
                  rawJson: '{"name":"Kaputtes Haus",',
                  errorMessage: 'Unexpected end of input',
                ),
                'Kaputtes Haus.json',
                '{"name":"Kaputtes Haus",',
              ),
              (
                'on a broken puzzle without a name',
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
          testWidgets('$description, then its raw JSON is offered as a file', (
            tester,
          ) async {
            repository.unreadablePuzzlesById.clear();
            await repository.saveUnreadablePuzzle(puzzle);
            await showMenu(tester, codec: migratingCodec);

            await tester.tap(downloadButtonFor(puzzle.name));
            await tester.pumpAndSettle();

            final [downloadedFile] = fileExchange.downloadedFiles;
            expect(downloadedFile.fileName, expectedFileName);
            expect(downloadedFile.contents, expectedContents);
          });
        }
      });
    });

    group('given app updates', () {
      late AppUpdateSourceFake updateSource;
      late AppUpdateController updateController;

      tearDown(() {
        updateController.dispose();
      });

      group('given no update initially', () {
        setUp(() {
          updateSource = AppUpdateSourceFake();
          updateController = AppUpdateController(source: updateSource);
        });

        testWidgets('hides the update banner when no update is available', (
          tester,
        ) async {
          await showMenu(tester, updateController: updateController);

          expect(find.text('Neue Version verfügbar'), findsNothing);
        });

        testWidgets(
          'shows the update banner when an update becomes available and '
          'applies it on Aktualisieren',
          (tester) async {
            await showMenu(tester, updateController: updateController);

            updateSource.notifyUpdateAvailable();
            await tester.pumpAndSettle();

            expect(find.text('Neue Version verfügbar'), findsOneWidget);

            await tester.tap(find.text('Aktualisieren'));
            await tester.pumpAndSettle();

            expect(updateSource.applyUpdateCallCount, 1);
          },
        );
      });

      group('given an update is available', () {
        setUp(() {
          updateSource = AppUpdateSourceFake(updateAvailable: true);
          updateController = AppUpdateController(source: updateSource);
        });

        testWidgets('hides the update banner when dismissed', (tester) async {
          await showMenu(tester, updateController: updateController);
          expect(find.text('Neue Version verfügbar'), findsOneWidget);

          await tester.tap(find.byTooltip('Schließen'));
          await tester.pumpAndSettle();

          expect(find.text('Neue Version verfügbar'), findsNothing);
        });
      });
    });

    group('given groups at the top level', () {
      Future<List<String>> listedTitles(WidgetTester tester) async => [
        for (final tile in tester.widgetList<ListTile>(find.byType(ListTile)))
          (tile.title! as Text).data!,
      ];

      testWidgets('renders groups and puzzles interleaved in top-level order', (
        tester,
      ) async {
        await repository.savePuzzle(createTestPuzzle(id: '2', name: 'Anker'));
        await repository.saveGroup(const PuzzleGroup(id: 'g1', name: 'Leicht'));
        await repository.saveTopLevelOrder(const [
          PuzzleOrderEntry('1'),
          GroupOrderEntry('g1'),
          PuzzleOrderEntry('2'),
        ]);

        await showMenu(tester);

        expect(await listedTitles(tester), ['Villa', 'Leicht', 'Anker']);
        expect(find.byType(GroupCard), findsOneWidget);
        expect(find.byType(PuzzleCard), findsNWidgets(2));
      });

      testWidgets('creates a group from the top-level app bar button', (
        tester,
      ) async {
        await showMenu(tester);

        await tester.tap(find.byTooltip('Neue Gruppe'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField), 'Favoriten');
        await tester.tap(find.text('Erstellen'));
        await tester.pumpAndSettle();

        expect(find.widgetWithText(GroupCard, 'Favoriten'), findsOneWidget);
        expect(repository.groupsById.values.map((g) => g.name), ['Favoriten']);
      });

      testWidgets('renames a group from its menu', (tester) async {
        await repository.saveGroup(const PuzzleGroup(id: 'g1', name: 'Leicht'));
        await showMenu(tester);

        await tester.tap(
          find.descendant(
            of: find.byType(GroupCard),
            matching: find.byTooltip('Weitere Aktionen'),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Umbenennen'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField), 'Schwer');
        await tester.tap(find.text('Speichern'));
        await tester.pumpAndSettle();

        expect(find.widgetWithText(GroupCard, 'Schwer'), findsOneWidget);
        expect(repository.groupsById['g1']?.name, 'Schwer');
      });

      testWidgets('deletes an empty group immediately without confirmation', (
        tester,
      ) async {
        await repository.saveGroup(const PuzzleGroup(id: 'g1', name: 'Leicht'));
        await showMenu(tester);

        await tester.tap(
          find.descendant(
            of: find.byType(GroupCard),
            matching: find.byTooltip('Weitere Aktionen'),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Löschen'));
        await tester.pumpAndSettle();

        expect(find.byType(ConfirmDeleteDialog), findsNothing);
        expect(find.byType(GroupCard), findsNothing);
        expect(repository.groupsById, isEmpty);
      });

      testWidgets('reorders interleaved groups and puzzles via drag handle', (
        tester,
      ) async {
        await repository.saveGroup(const PuzzleGroup(id: 'g1', name: 'Leicht'));
        await repository.saveTopLevelOrder(const [
          PuzzleOrderEntry('1'),
          GroupOrderEntry('g1'),
        ]);
        await showMenu(tester);

        await tester.drag(
          find.byIcon(Icons.drag_handle).last,
          const Offset(0, -150),
        );
        await tester.pumpAndSettle();

        expect(await listedTitles(tester), ['Leicht', 'Villa']);
        expect(repository.topLevelOrder, const [
          GroupOrderEntry('g1'),
          PuzzleOrderEntry('1'),
        ]);
      });
    });

    group('given an active group view', () {
      Future<List<String>> listedTitles(WidgetTester tester) async => [
        for (final tile in tester.widgetList<ListTile>(find.byType(ListTile)))
          (tile.title! as Text).data!,
      ];

      testWidgets(
        'enters a group on tap, shows its title and puzzles, hides Neue Gruppe '
        'and unreadable puzzles, and exits on back',
        (tester) async {
          await repository.savePuzzle(
            createTestPuzzle(id: '2', name: 'Schloss'),
          );
          await repository.saveGroup(
            const PuzzleGroup(id: 'g1', name: 'Favoriten', puzzleIds: ['2']),
          );
          await repository.saveUnreadablePuzzle(
            const BrokenPuzzle(
              id: 'broken-1',
              name: 'Kaputtes Haus',
              rawJson: '{bad',
              errorMessage: 'Unexpected person',
            ),
          );
          await showMenu(tester);

          await tester.tap(find.widgetWithText(GroupCard, 'Favoriten'));
          await tester.pumpAndSettle();

          expect(find.widgetWithText(AppBar, 'Favoriten'), findsOneWidget);
          expect(find.byIcon(Icons.arrow_back), findsOneWidget);
          expect(find.byTooltip('Neue Gruppe'), findsNothing);
          expect(find.text('Schloss'), findsOneWidget);
          expect(find.text('Villa'), findsNothing);
          expect(find.text('Unlesbare Rätsel'), findsNothing);
          expect(find.text('Kaputtes Haus'), findsNothing);

          await tester.tap(find.byIcon(Icons.arrow_back));
          await tester.pumpAndSettle();

          expect(find.byTooltip('Neue Gruppe'), findsOneWidget);
          expect(find.text('Villa'), findsOneWidget);
          expect(find.text('Unlesbare Rätsel'), findsOneWidget);
          expect(find.text('Kaputtes Haus'), findsOneWidget);
        },
      );

      testWidgets('shows an empty state when the group has no puzzles', (
        tester,
      ) async {
        await repository.saveGroup(const PuzzleGroup(id: 'g1', name: 'Leer'));
        await showMenu(tester);

        await tester.tap(find.widgetWithText(GroupCard, 'Leer'));
        await tester.pumpAndSettle();

        expect(find.text('Noch keine Rätsel in dieser Gruppe'), findsOneWidget);
      });

      testWidgets('reorders puzzles inside the group via drag handle', (
        tester,
      ) async {
        await repository.savePuzzle(createTestPuzzle(id: '2', name: 'Schloss'));
        await repository.savePuzzle(createTestPuzzle(id: '3', name: 'Burg'));
        await repository.saveGroup(
          const PuzzleGroup(id: 'g1', name: 'Favoriten', puzzleIds: ['2', '3']),
        );
        await showMenu(tester);
        await tester.tap(find.widgetWithText(GroupCard, 'Favoriten'));
        await tester.pumpAndSettle();

        await tester.drag(
          find.byIcon(Icons.drag_handle).first,
          const Offset(0, 150),
        );
        await tester.pumpAndSettle();

        expect(await listedTitles(tester), ['Burg', 'Schloss']);
        expect(repository.groupsById['g1']?.puzzleIds, ['3', '2']);
      });

      testWidgets('adds a newly created puzzle to the active group', (
        tester,
      ) async {
        await repository.saveGroup(
          const PuzzleGroup(id: 'g1', name: 'Favoriten'),
        );
        await showMenu(tester);
        await tester.tap(find.widgetWithText(GroupCard, 'Favoriten'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Neues Rätsel'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField), 'Turm');
        await tester.tap(find.text('Erstellen'));
        await tester.pumpAndSettle();

        expect(find.widgetWithText(PuzzleCard, 'Turm'), findsOneWidget);
        expect(repository.groupsById['g1']?.puzzleIds, ['new-id']);
      });

      testWidgets('adds an uploaded readable puzzle to the active group', (
        tester,
      ) async {
        await repository.saveGroup(
          const PuzzleGroup(id: 'g1', name: 'Favoriten'),
        );
        fileExchange.pickedContents = const PuzzleJsonCodec().encode(
          createTestPuzzle(id: '9', name: 'Hafen'),
        );
        await showMenu(tester);
        await tester.tap(find.widgetWithText(GroupCard, 'Favoriten'));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Rätsel hochladen'));
        await tester.pumpAndSettle();

        expect(find.widgetWithText(PuzzleCard, 'Hafen'), findsOneWidget);
        expect(repository.groupsById['g1']?.puzzleIds, ['uploaded-id']);
      });
    });

    group('given single-puzzle menu actions', () {
      testWidgets(
        'copies a top-level puzzle via dialog even when no groups exist',
        (tester) async {
          await showMenu(tester);

          await choosePuzzleMenuAction(tester, 'Kopieren');

          expect(find.text('Wohin kopieren?'), findsOneWidget);
          await tester.tap(
            find.descendant(
              of: find.byType(ChooseDestinationDialog),
              matching: find.text('Ohne Gruppe'),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.widgetWithText(PuzzleCard, 'Villa'), findsNWidgets(2));
          expect(repository.puzzlesById.values.map((p) => p.name), [
            'Villa',
            'Villa',
          ]);
          expect(find.text('1 Rätsel kopiert'), findsOneWidget);
        },
      );

      testWidgets('copies a grouped puzzle into the same group via dialog', (
        tester,
      ) async {
        await repository.savePuzzle(createTestPuzzle(id: '2', name: 'Schloss'));
        await repository.saveGroup(
          const PuzzleGroup(id: 'g1', name: 'Favoriten', puzzleIds: ['2']),
        );
        await showMenu(tester);
        await tester.tap(find.widgetWithText(GroupCard, 'Favoriten'));
        await tester.pumpAndSettle();

        await choosePuzzleMenuAction(tester, 'Kopieren');

        expect(
          find.descendant(
            of: find.byType(ChooseDestinationDialog),
            matching: find.text('Ohne Gruppe'),
          ),
          findsOneWidget,
        );
        await tester.tap(
          find.descendant(
            of: find.byType(ChooseDestinationDialog),
            matching: find.text('Favoriten'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.widgetWithText(PuzzleCard, 'Schloss'), findsNWidgets(2));
        expect(repository.groupsById['g1']?.puzzleIds, ['2', 'uploaded-id']);
        expect(find.text('1 Rätsel kopiert'), findsOneWidget);
      });

      testWidgets('hides Verschieben at top level when no groups exist', (
        tester,
      ) async {
        await showMenu(tester);

        await tester.tap(find.byTooltip('Weitere Aktionen'));
        await tester.pumpAndSettle();

        expect(find.text('Verschieben'), findsNothing);
      });

      testWidgets('moves a top-level puzzle into a chosen group', (
        tester,
      ) async {
        await repository.saveGroup(
          const PuzzleGroup(id: 'g1', name: 'Favoriten'),
        );
        await showMenu(tester);

        await tester.tap(
          find.descendant(
            of: find.byType(PuzzleCard),
            matching: find.byTooltip('Weitere Aktionen'),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Verschieben'));
        await tester.pumpAndSettle();

        expect(find.text('Wohin verschieben?'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(ChooseDestinationDialog),
            matching: find.text('Ohne Gruppe'),
          ),
          findsNothing,
        );
        await tester.tap(
          find.descendant(
            of: find.byType(ChooseDestinationDialog),
            matching: find.text('Favoriten'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(PuzzleCard), findsNothing);
        expect(repository.groupsById['g1']?.puzzleIds, ['1']);
        expect(find.text('1 Rätsel verschoben'), findsOneWidget);
      });

      testWidgets(
        'moves a grouped puzzle to ungrouped via dialog when no other group '
        'exists',
        (tester) async {
          await repository.savePuzzle(
            createTestPuzzle(id: '2', name: 'Schloss'),
          );
          await repository.saveGroup(
            const PuzzleGroup(id: 'g1', name: 'Favoriten', puzzleIds: ['2']),
          );
          await showMenu(tester);
          await tester.tap(find.widgetWithText(GroupCard, 'Favoriten'));
          await tester.pumpAndSettle();

          await choosePuzzleMenuAction(tester, 'Verschieben');

          expect(
            find.descendant(
              of: find.byType(ChooseDestinationDialog),
              matching: find.text('Favoriten'),
            ),
            findsNothing,
          );
          await tester.tap(
            find.descendant(
              of: find.byType(ChooseDestinationDialog),
              matching: find.text('Ohne Gruppe'),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(PuzzleCard), findsNothing);
          expect(repository.groupsById['g1']?.puzzleIds, isEmpty);
          expect(find.text('1 Rätsel verschoben'), findsOneWidget);
        },
      );

      testWidgets('moves a grouped puzzle to another group', (tester) async {
        await repository.savePuzzle(createTestPuzzle(id: '2', name: 'Schloss'));
        await repository.saveGroup(
          const PuzzleGroup(id: 'g1', name: 'Leicht', puzzleIds: ['2']),
        );
        await repository.saveGroup(const PuzzleGroup(id: 'g2', name: 'Schwer'));
        await showMenu(tester);
        await tester.tap(find.widgetWithText(GroupCard, 'Leicht'));
        await tester.pumpAndSettle();

        await choosePuzzleMenuAction(tester, 'Verschieben');
        expect(
          find.descendant(
            of: find.byType(ChooseDestinationDialog),
            matching: find.text('Leicht'),
          ),
          findsNothing,
        );
        await tester.tap(
          find.descendant(
            of: find.byType(ChooseDestinationDialog),
            matching: find.text('Schwer'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(PuzzleCard), findsNothing);
        expect(repository.groupsById['g1']?.puzzleIds, isEmpty);
        expect(repository.groupsById['g2']?.puzzleIds, ['2']);
        expect(find.text('1 Rätsel verschoben'), findsOneWidget);
      });
    });

    group('given bulk selection actions', () {
      Finder puzzleCheckboxes() => find.descendant(
        of: find.byType(PuzzleCard),
        matching: find.byType(Checkbox),
      );

      Finder appBarAction(String tooltip) => find.descendant(
        of: find.byType(AppBar),
        matching: find.byTooltip(tooltip),
      );

      IconButton printSelectedButton(WidgetTester tester) =>
          tester.widget<IconButton>(
            find.ancestor(
              of: find.byTooltip('Ausgewählte drucken'),
              matching: find.byType(IconButton),
            ),
          );

      testWidgets('hides bulk copy and move when no puzzle is selected', (
        tester,
      ) async {
        await repository.saveGroup(
          const PuzzleGroup(id: 'g1', name: 'Favoriten'),
        );
        await showMenu(tester);

        expect(appBarAction('Kopieren'), findsNothing);
        expect(appBarAction('Verschieben'), findsNothing);
      });

      testWidgets(
        'offers bulk copy and hides bulk move at top level when no group exists',
        (tester) async {
          await showMenu(tester);

          await tester.tap(puzzleCheckboxes().first);
          await tester.pump();

          expect(appBarAction('Kopieren'), findsOneWidget);
          expect(appBarAction('Verschieben'), findsNothing);
        },
      );

      testWidgets(
        'copies selected top-level puzzles into a chosen group via top bar',
        (tester) async {
          await repository.savePuzzle(
            createTestPuzzle(id: '2', name: 'Schloss'),
          );
          await repository.saveGroup(
            const PuzzleGroup(id: 'g1', name: 'Favoriten'),
          );
          await showMenu(tester);

          await tester.tap(find.byTooltip('Alle auswählen'));
          await tester.pump();

          await tester.tap(appBarAction('Kopieren'));
          await tester.pumpAndSettle();
          await tester.tap(
            find.descendant(
              of: find.byType(ChooseDestinationDialog),
              matching: find.text('Favoriten'),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(PuzzleCard), findsNWidgets(2));
          expect(repository.groupsById['g1']?.puzzleIds, [
            'uploaded-id',
            'generated-id-2',
          ]);
          expect(find.text('2 Rätsel kopiert'), findsOneWidget);
        },
      );

      testWidgets(
        'copies selected puzzles inside a group to ungrouped via top bar',
        (tester) async {
          await repository.savePuzzle(
            createTestPuzzle(id: '2', name: 'Schloss'),
          );
          await repository.savePuzzle(createTestPuzzle(id: '3', name: 'Burg'));
          await repository.saveGroup(
            const PuzzleGroup(id: 'g1', name: 'Leicht', puzzleIds: ['2', '3']),
          );
          await showMenu(tester);
          await tester.tap(find.widgetWithText(GroupCard, 'Leicht'));
          await tester.pumpAndSettle();

          await tester.tap(find.byTooltip('Alle auswählen'));
          await tester.pump();

          await tester.tap(appBarAction('Kopieren'));
          await tester.pumpAndSettle();
          await tester.tap(
            find.descendant(
              of: find.byType(ChooseDestinationDialog),
              matching: find.text('Ohne Gruppe'),
            ),
          );
          await tester.pumpAndSettle();

          expect(repository.groupsById['g1']?.puzzleIds, ['2', '3']);
          expect(repository.puzzlesById['uploaded-id']?.name, 'Schloss');
          expect(repository.puzzlesById['generated-id-2']?.name, 'Burg');
          expect(find.text('2 Rätsel kopiert'), findsOneWidget);
        },
      );

      testWidgets(
        'moves selected top-level puzzles into a chosen group via top bar',
        (tester) async {
          await repository.savePuzzle(
            createTestPuzzle(id: '2', name: 'Schloss'),
          );
          await repository.saveGroup(
            const PuzzleGroup(id: 'g1', name: 'Favoriten'),
          );
          await showMenu(tester);

          await tester.tap(find.byTooltip('Alle auswählen'));
          await tester.pump();

          await tester.tap(appBarAction('Verschieben'));
          await tester.pumpAndSettle();
          await tester.tap(
            find.descendant(
              of: find.byType(ChooseDestinationDialog),
              matching: find.text('Favoriten'),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(PuzzleCard), findsNothing);
          expect(repository.groupsById['g1']?.puzzleIds, ['2', '1']);
          expect(find.text('2 Rätsel verschoben'), findsOneWidget);
        },
      );

      testWidgets(
        'moves selected puzzles inside the only group to ungrouped via dialog',
        (tester) async {
          await repository.savePuzzle(
            createTestPuzzle(id: '2', name: 'Schloss'),
          );
          await repository.savePuzzle(createTestPuzzle(id: '3', name: 'Burg'));
          await repository.saveGroup(
            const PuzzleGroup(id: 'g1', name: 'Leicht', puzzleIds: ['2', '3']),
          );
          await showMenu(tester);
          await tester.tap(find.widgetWithText(GroupCard, 'Leicht'));
          await tester.pumpAndSettle();

          await tester.tap(find.byTooltip('Alle auswählen'));
          await tester.pump();

          await tester.tap(appBarAction('Verschieben'));
          await tester.pumpAndSettle();
          await tester.tap(
            find.descendant(
              of: find.byType(ChooseDestinationDialog),
              matching: find.text('Ohne Gruppe'),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            find.text('Noch keine Rätsel in dieser Gruppe'),
            findsOneWidget,
          );
          expect(repository.groupsById['g1']?.puzzleIds, isEmpty);
          expect(find.text('2 Rätsel verschoben'), findsOneWidget);
        },
      );

      testWidgets(
        'moves selected puzzles inside a group to another group via top bar',
        (tester) async {
          await repository.savePuzzle(
            createTestPuzzle(id: '2', name: 'Schloss'),
          );
          await repository.savePuzzle(createTestPuzzle(id: '3', name: 'Burg'));
          await repository.saveGroup(
            const PuzzleGroup(id: 'g1', name: 'Leicht', puzzleIds: ['2', '3']),
          );
          await repository.saveGroup(
            const PuzzleGroup(id: 'g2', name: 'Schwer'),
          );
          await showMenu(tester);
          await tester.tap(find.widgetWithText(GroupCard, 'Leicht'));
          await tester.pumpAndSettle();

          await tester.tap(find.byTooltip('Alle auswählen'));
          await tester.pump();

          await tester.tap(appBarAction('Verschieben'));
          await tester.pumpAndSettle();
          await tester.tap(
            find.descendant(
              of: find.byType(ChooseDestinationDialog),
              matching: find.text('Schwer'),
            ),
          );
          await tester.pumpAndSettle();

          expect(repository.groupsById['g1']?.puzzleIds, isEmpty);
          expect(repository.groupsById['g2']?.puzzleIds, ['2', '3']);
          expect(find.text('2 Rätsel verschoben'), findsOneWidget);
        },
      );

      testWidgets(
        'scopes select all to the active group and disables print when an '
        'invalid puzzle is selected',
        (tester) async {
          await repository.savePuzzle(
            createTestPuzzle(
              id: '2',
              name: 'Schloss',
            ).copyWith(status: PuzzleStatus.valid),
          );
          await repository.savePuzzle(
            createTestPuzzle(
              id: '3',
              name: 'Burg',
            ).copyWith(status: PuzzleStatus.invalid),
          );
          await repository.saveGroup(
            const PuzzleGroup(id: 'g1', name: 'Mix', puzzleIds: ['2', '3']),
          );
          await showMenu(tester);
          await tester.tap(find.widgetWithText(GroupCard, 'Mix'));
          await tester.pumpAndSettle();

          await tester.tap(puzzleCheckboxes().at(0));
          await tester.pump();
          expect(printSelectedButton(tester).onPressed, isNotNull);

          await tester.tap(find.byTooltip('Alle auswählen'));
          await tester.pump();
          expect(printSelectedButton(tester).onPressed, isNull);
        },
      );
    });

    group('given help', () {
      testWidgets(
        'when help is opened from the top-level menu and printed, then the '
        'help preview uses the global color scheme and prints as Hilfe',
        (tester) async {
          await showMenu(
            tester,
            globalTheme: buildTheme(AppColorScheme.coralSky),
          );

          await tester.tap(
            find.descendant(
              of: find.byType(AppBar),
              matching: find.byTooltip('Hilfe'),
            ),
          );
          await tester.pumpAndSettle();

          final dialog = find.byType(PrintPreviewDialog);
          expect(dialog, findsOneWidget);
          expect(
            find.descendant(of: dialog, matching: find.text('Hilfe')),
            findsOneWidget,
          );
          expect(
            find.descendant(of: dialog, matching: find.text('Begriffe')),
            findsOneWidget,
          );
          expect(
            Theme.of(
              tester.element(find.byType(HelpTermsSheet)),
            ).scaffoldBackgroundColor,
            AppColorScheme.coralSky.background,
          );

          tester
              .widget<Slider>(
                find.descendant(
                  of: find.ancestor(
                    of: find.textContaining('Links:'),
                    matching: find.byType(Row),
                  ),
                  matching: find.byType(Slider),
                ),
              )
              .onChanged
              ?.call(2.5);
          await tester.pump();
          await tester.tap(find.text('Drucken'));
          await tester.pumpAndSettle();

          expect(find.byType(PrintPreviewDialog), findsNothing);
          expect(printer.printedDocumentNames, ['Hilfe']);
          final [page] = printer.printedPages.single;
          expect(page.colorScheme, isNull);
          expect(
            page.sheet,
            isA<HelpTermsSheet>().having(
              (sheet) => sheet.horizontalMargins,
              'horizontalMargins',
              const PrintHorizontalMargins(leftCentimeters: 2.5),
            ),
          );
        },
      );

      testWidgets(
        'when help is opened inside a group and cancelled, then the dialog '
        'closes without printing',
        (tester) async {
          await repository.saveGroup(
            const PuzzleGroup(id: 'g1', name: 'Leicht'),
          );
          await showMenu(tester);
          await tester.tap(find.widgetWithText(GroupCard, 'Leicht'));
          await tester.pumpAndSettle();

          await tester.tap(
            find.descendant(
              of: find.byType(AppBar),
              matching: find.byTooltip('Hilfe'),
            ),
          );
          await tester.pumpAndSettle();

          final dialog = find.byType(PrintPreviewDialog);
          expect(dialog, findsOneWidget);
          expect(
            find.descendant(of: dialog, matching: find.text('Hilfe')),
            findsOneWidget,
          );
          expect(
            find.descendant(of: dialog, matching: find.text('Begriffe')),
            findsOneWidget,
          );

          await tester.tap(find.text('Abbrechen'));
          await tester.pumpAndSettle();

          expect(find.byType(PrintPreviewDialog), findsNothing);
          expect(printer.printedPages, isEmpty);
        },
      );

      testWidgets(
        'given a failing printer, when help is printed, then a failure '
        'message shows',
        (tester) async {
          printer.failure = StateError('no printer');
          await showMenu(tester);

          await tester.tap(
            find.descendant(
              of: find.byType(AppBar),
              matching: find.byTooltip('Hilfe'),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text('Drucken'));
          await tester.pumpAndSettle();

          expect(find.text('Drucken fehlgeschlagen'), findsOneWidget);
        },
      );
    });
  });
}

Map<String, Object?> _keepJson(Map<String, Object?> json) => json;
