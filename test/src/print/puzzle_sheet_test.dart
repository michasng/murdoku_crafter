import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/character_grid.dart';
import 'package:murdoku_crafter/src/map/index.dart';
import 'package:murdoku_crafter/src/print/index.dart';
import 'package:murdoku_crafter/src/theme/index.dart';

import '../create_test_puzzle.dart';

void main() {
  group('PuzzleSheet', () {
    setUpAll(() async {
      final fontLoader = FontLoader('Nunito');
      for (final weight in ['Regular', 'Bold']) {
        fontLoader.addFont(rootBundle.load('assets/fonts/Nunito-$weight.ttf'));
      }
      await fontLoader.load();
    });

    final puzzle = createTestPuzzle(id: '1', name: 'Villa');

    final puzzleWithCharacters = puzzle.copyWith(
      characters: [
        Character(
          id: 0,
          name: 'Anna',
          gender: Gender.woman,
          skin: Skin.defaultSkin,
          isVictim: false,
          clue: const Clue([InRowCondition(row: 1, isNegated: false)]),
        ),
        Character(
          id: 1,
          name: 'Bert',
          gender: Gender.man,
          skin: Skin.defaultSkin,
          isVictim: false,
        ),
        Character(
          id: 2,
          name: 'Cora',
          gender: Gender.woman,
          skin: Skin.defaultSkin,
          isVictim: true,
        ),
      ],
    );

    Future<void> showCharacters(WidgetTester tester, Puzzle shown) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(
        PuzzleSheet.widthPoints,
        PuzzleSheet.heightPoints,
      );
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(AppPalette.terracottaSand),
          home: Scaffold(body: PuzzleSheet(puzzle: shown)),
        ),
      );
      await tester.pumpAndSettle();
    }

    List<Character> createCharacters(int count, {Clue clue = Clue.none}) => [
      for (var id = 0; id < count; id++)
        Character(
          id: id,
          name: 'Name$id',
          gender: Gender.man,
          skin: Skin.defaultSkin,
          isVictim: false,
          clue: clue,
        ),
    ];

    Future<void> showSheet(WidgetTester tester, {AppPalette? palette}) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(palette ?? AppPalette.terracottaSand),
          home: Scaffold(body: PuzzleSheet(puzzle: puzzle)),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows the puzzle name and an empty map', (tester) async {
      await showSheet(tester);

      final map = tester.widget<MapView>(find.byType(MapView));
      expect(find.text('Villa'), findsOneWidget);
      expect(map.puzzle, puzzle);
      expect(map.placements, isEmpty);
      expect(map.candidateMarks, isEmpty);
      expect(map.exclusionMarks, isEmpty);
      expect(map.blockedCells, isEmpty);
    });

    testWidgets('given two palettes, then the title follows the text color', (
      tester,
    ) async {
      for (final palette in [AppPalette.terracottaSand, AppPalette.sageOat]) {
        await showSheet(tester, palette: palette);

        final title = tester.widget<Text>(find.text('Villa'));
        expect(title.style?.color, palette.text);
      }
    });

    testWidgets('shows every character with name and clue', (tester) async {
      await showCharacters(tester, puzzleWithCharacters);

      expect(find.text('Anna'), findsOneWidget);
      expect(find.text('Bert (Er)'), findsOneWidget);
      expect(find.text('Cora'), findsOneWidget);
      expect(
        find.text('Sie war in Zeile 2.', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Kein Hinweis'), findsOneWidget);
      expect(
        find.text(
          'Sie war allein mit der Person, die den Mord begangen hat.',
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(find.byType(SkinPicture), findsNWidgets(3));
    });

    testWidgets('given five characters, then four share the first row', (
      tester,
    ) async {
      await showCharacters(
        tester,
        puzzle.copyWith(characters: createCharacters(5)),
      );

      double top(int id) => tester.getTopLeft(find.text('Name$id (Er)')).dy;
      expect(top(1), top(0));
      expect(top(3), top(0));
      expect(top(4), greaterThan(top(0)));
    });

    testWidgets('shows no solution', (tester) async {
      await showCharacters(tester, puzzleWithCharacters);

      expect(find.textContaining('Lösung'), findsNothing);
      expect(find.textContaining('Täter'), findsNothing);
    });

    testWidgets('given 12 characters with long clues, then nothing overflows', (
      tester,
    ) async {
      await showCharacters(
        tester,
        puzzle.copyWith(
          characters: createCharacters(
            12,
            clue: const Clue([
              DirectionCondition(
                directions: {CardinalDirection.south},
                person: NamedPerson(0),
                isUnique: true,
              ),
            ]),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('given extremely long names, then the characters stay in the '
        'top half and centered', (tester) async {
      await showCharacters(
        tester,
        puzzle.copyWith(
          characters: [
            for (var id = 0; id < 12; id++)
              Character(
                id: id,
                name: 'VeryLongName' * 12,
                gender: Gender.man,
                skin: Skin.defaultSkin,
                isVictim: false,
              ),
          ],
        ),
      );

      final grid = tester.getRect(find.byType(CharacterGrid));
      expect(tester.takeException(), isNull);
      expect(grid.bottom, lessThanOrEqualTo(PuzzleSheet.heightPoints / 2));
      expect(grid.center.dx, closeTo(PuzzleSheet.widthPoints / 2, 0.5));
    });
  });
}
