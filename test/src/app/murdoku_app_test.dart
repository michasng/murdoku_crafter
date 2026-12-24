import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/app/index.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/editor/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';
import 'package:murdoku_crafter/src/menu/index.dart';
import 'package:murdoku_crafter/src/persistence/index.dart';
import 'package:murdoku_crafter/src/play/index.dart';
import 'package:murdoku_crafter/src/solver/index.dart';
import 'package:murdoku_crafter/src/theme/index.dart';
import 'package:murdoku_crafter/src/visualization/index.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../create_test_skin_picker.dart';
import '../domain/name_source_fake.dart';
import '../file_exchange/file_exchange_fake.dart';
import '../print/puzzle_printer_spy.dart';
import '../random_stub.dart';
import '../solver/puzzle_solver_stub.dart';
import '../theme/color_scheme_repository_fake.dart';

void main() {
  group('MurdokuApp', () {
    setUp(() {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
    });

    var createdPuzzleCount = 0;

    MurdokuApp startApp({PuzzleSolverStub? solver}) {
      final repository = SharedPreferencesPuzzleRepository(
        preferences: SharedPreferencesAsync(),
        codec: const PuzzleJsonCodec(),
      );
      return MurdokuApp(
        menuController: PuzzleMenuController(
          repository: repository,
          puzzleFactory: PuzzleFactory(
            skinPicker: createTestSkinPicker(),
            nameGenerator: CharacterNameGenerator(
              random: RandomStub(0),
              nameSource: const NameSourceFake(),
            ),
            generatePuzzleId: () => 'new-id-${createdPuzzleCount++}',
          ),
          codec: const PuzzleJsonCodec(),
          fileExchange: FileExchangeFake(),
          printer: PuzzlePrinterSpy(),
          generatePuzzleId: () => 'uploaded-id',
        ),
        createEditorController: (puzzle) => PuzzleEditorController(
          repository: repository,
          skinPicker: createTestSkinPicker(),
          nameGenerator: CharacterNameGenerator(
            random: RandomStub(0),
            nameSource: const NameSourceFake(),
          ),
          solver: (solver ?? PuzzleSolverStub()).solve,
          puzzle: puzzle,
        ),
        createReplayController: (puzzle, result) =>
            SolverReplayController(puzzle: puzzle, result: result),
        createPlayController: (puzzle) => PlaySessionController(puzzle: puzzle),
        themeController: ThemeController(
          repository: ColorSchemeRepositoryFake(),
        ),
      );
    }

    Future<void> createPuzzle(WidgetTester tester, String name) async {
      await tester.tap(find.text('Neues Rätsel'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), name);
      await tester.tap(find.text('Erstellen'));
      await tester.pumpAndSettle();
    }

    Future<void> choosePuzzleAction(WidgetTester tester, Finder action) async {
      await tester.tap(action);
      await tester.pumpAndSettle();
    }

    testWidgets('given the first launch, then the menu is empty', (
      tester,
    ) async {
      await tester.pumpWidget(startApp());
      await tester.pumpAndSettle();

      expect(find.text('Noch keine Rätsel'), findsOneWidget);
    });

    testWidgets('when a puzzle is created, then the menu lists it', (
      tester,
    ) async {
      await tester.pumpWidget(startApp());
      await tester.pumpAndSettle();

      await createPuzzle(tester, 'Villa');

      expect(find.text('Villa'), findsOneWidget);
      expect(find.text('Noch keine Rätsel'), findsNothing);
    });

    testWidgets('when a puzzle is created, then its entry previews the grid', (
      tester,
    ) async {
      await tester.pumpWidget(startApp());
      await tester.pumpAndSettle();

      await createPuzzle(tester, 'Villa');

      expect(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Villa'),
          matching: find.byType(PuzzleGridView),
        ),
        findsOneWidget,
      );
    });

    testWidgets('when the name is left empty, then nothing is created', (
      tester,
    ) async {
      await tester.pumpWidget(startApp());
      await tester.pumpAndSettle();

      await createPuzzle(tester, '  ');

      expect(find.text('Bitte einen Namen eingeben'), findsOneWidget);
    });

    testWidgets('when the app restarts, then created puzzles remain', (
      tester,
    ) async {
      await tester.pumpWidget(startApp());
      await tester.pumpAndSettle();
      await createPuzzle(tester, 'Villa');

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(startApp());
      await tester.pumpAndSettle();

      expect(find.text('Villa'), findsOneWidget);
    });

    testWidgets('when puzzles are created, then new ones are listed last', (
      tester,
    ) async {
      await tester.pumpWidget(startApp());
      await tester.pumpAndSettle();

      await createPuzzle(tester, 'Villa');
      await createPuzzle(tester, 'Anker');

      expect(
        tester.getTopLeft(find.text('Villa')).dy,
        lessThan(tester.getTopLeft(find.text('Anker')).dy),
      );
    });

    testWidgets('when puzzles are reordered and the app restarts, then the '
        'order remains', (tester) async {
      await tester.pumpWidget(startApp());
      await tester.pumpAndSettle();
      await createPuzzle(tester, 'Villa');
      await createPuzzle(tester, 'Anker');
      await tester.drag(
        find.byIcon(Icons.drag_handle).last,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(startApp());
      await tester.pumpAndSettle();

      expect(
        tester.getTopLeft(find.text('Anker')).dy,
        lessThan(tester.getTopLeft(find.text('Villa')).dy),
      );
    });

    testWidgets('when settings are saved and the app restarts, then the '
        'description and color scheme remain', (tester) async {
      await tester.pumpWidget(startApp());
      await tester.pumpAndSettle();
      await createPuzzle(tester, 'Villa');
      await tester.tap(find.byTooltip('Weitere Aktionen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Einstellungen'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Beschreibung'),
        'Ein Krimi',
      );
      await tester.tap(find.byType(DropdownButtonFormField<AppColorScheme?>));
      await tester.pumpAndSettle();
      final menu = find.byType(Scrollable).last;
      final item = find.descendant(
        of: menu,
        matching: find.text(AppColorScheme.sageOat.displayName),
      );
      await tester.scrollUntilVisible(item, 100, scrollable: menu);
      await tester.ensureVisible(item);
      await tester.pumpAndSettle();
      await tester.tap(item);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(startApp());
      await tester.pumpAndSettle();
      final menuBackground = Theme.of(tester.element(find.byType(Scaffold)))
          .scaffoldBackgroundColor;
      await choosePuzzleAction(tester, find.text('Bearbeiten'));
      final editorBackground = Theme.of(
        tester.element(find.byType(Scaffold).last),
      ).scaffoldBackgroundColor;
      await tester.tap(find.byTooltip('Einstellungen'));
      await tester.pumpAndSettle();

      expect(menuBackground, ThemeController.defaultColorScheme.background);
      expect(editorBackground, AppColorScheme.sageOat.background);
      expect(find.text('Ein Krimi'), findsOneWidget);
    });

    testWidgets('when a created puzzle is edited, verified and played, then '
        'its game opens', (tester) async {
      final solver = PuzzleSolverStub()
        ..result = const SolverResult(
          status: SolverStatus.unique,
          solutions: [Solution({})],
          steps: [],
          difficulty: 5,
        );
      await tester.pumpWidget(startApp(solver: solver));
      await tester.pumpAndSettle();
      await createPuzzle(tester, 'Villa');

      await choosePuzzleAction(tester, find.text('Bearbeiten'));
      await tester.tap(find.byTooltip('Prüfen'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Speichern'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await choosePuzzleAction(tester, find.text('Spielen'));

      expect(find.byType(PlayScreen), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'Villa'), findsOneWidget);
    });
  });
}
