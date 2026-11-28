import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/map/index.dart';
import 'package:murdoku_maker/src/play/index.dart';

import '../solver/build_test_puzzle.dart';
import 'solved_test_puzzle.dart';

const _topLeft = CellPosition(column: 0, row: 0);

final _puzzle = buildTestPuzzle(
  areaRows: ['aaaa', 'aaaa', 'aaaa', 'aaaa'],
  characters: [anton(inRowClue(1)), bianka(), otto],
);

void main() {
  group('PlayScreen', () {
    late PlaySessionController controller;

    setUp(() => controller = PlaySessionController(puzzle: _puzzle));

    Future<void> showPlayScreen(
      WidgetTester tester, {
      required Size size,
    }) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(home: PlayScreen(controller: controller)),
      );
      await tester.pumpAndSettle();
    }

    Offset centerOf(WidgetTester tester, CellPosition position) {
      final mapRect = tester.getRect(
        find.descendant(
          of: find.byType(MapView),
          matching: find.byType(CustomPaint),
        ),
      );
      final cellSizePixels = mapRect.width / _puzzle.columnCount;
      return mapRect.topLeft +
          Offset(
            (position.column + 0.5) * cellSizePixels,
            (position.row + 0.5) * cellSizePixels,
          );
    }

    group('given a wide window', () {
      const wideSize = Size(1200, 800);

      testWidgets('then each character is listed with name and clue beside '
          'the map', (tester) async {
        await showPlayScreen(tester, size: wideSize);

        expect(find.text('Anton'), findsOneWidget);
        expect(find.text('Bianka (Sie)'), findsOneWidget);
        expect(
          find.text('Er war in Zeile 2.', findRichText: true),
          findsOneWidget,
        );
        expect(
          find.text('Er war allein mit dem Mörder.', findRichText: true),
          findsOneWidget,
        );
        expect(find.byType(DraggableScrollableSheet), findsNothing);
        expect(
          tester.getCenter(find.text('Anton')).dx,
          lessThan(tester.getTopLeft(find.byType(MapView)).dx),
        );
      });

      testWidgets('when a cell is long pressed, then the selected character '
          'is placed', (tester) async {
        await showPlayScreen(tester, size: wideSize);

        await tester.longPressAt(centerOf(tester, _topLeft));
        await tester.pump();

        expect(controller.placements, {_topLeft: anton(inRowClue(1))});
      });

      testWidgets('when a cell is clicked secondarily, then the selected '
          'character is placed', (tester) async {
        await showPlayScreen(tester, size: wideSize);
        await tester.tap(find.text('Bianka (Sie)'));

        await tester.tapAt(
          centerOf(tester, _topLeft),
          buttons: kSecondaryButton,
        );
        await tester.pump();

        expect(controller.placements, {_topLeft: bianka()});
        expect(find.byType(AvatarPicture), findsNWidgets(4));
      });

      testWidgets(
        'when the exclusion tool is selected and a cell tapped, then it is '
        'marked',
        (tester) async {
          await showPlayScreen(tester, size: wideSize);

          await tester.tap(find.text('Blockieren'));
          await tester.tapAt(centerOf(tester, _topLeft));
          await tester.pump();

          expect(controller.exclusionMarks, {_topLeft});
        },
      );
    });

    testWidgets('given a narrow window, then the characters are in a '
        'draggable bottom sheet', (tester) async {
      await showPlayScreen(tester, size: const Size(400, 800));

      expect(
        find.descendant(
          of: find.byType(DraggableScrollableSheet),
          matching: find.text('Anton'),
        ),
        findsOneWidget,
      );
    });

    group('given a valid puzzle', () {
      const wideSize = Size(1200, 800);
      final submitButton = find.widgetWithText(FilledButton, 'Einreichen');

      setUp(() => controller = PlaySessionController(puzzle: solvedTestPuzzle));

      void placeAll({
        required CellPosition antonCell,
        required CellPosition biankaCell,
      }) {
        for (final (characterId, position) in [
          (antonId, antonCell),
          (biankaId, biankaCell),
          (ottoId, ottoSolvedCell),
        ]) {
          controller
            ..selectTool(PlayCharacterTool(characterId))
            ..holdCell(position);
        }
      }

      Future<void> submit(WidgetTester tester) async {
        await tester.tap(submitButton);
        await tester.pump();
      }

      Future<void> revealAllVerdicts(WidgetTester tester) async {
        for (final _ in solvedTestPuzzle.characters) {
          await tester.pump(verdictDuration);
        }
      }

      double victimTurns(WidgetTester tester) => tester
          .widget<RotationTransition>(
            find.descendant(
              of: find.byType(MapView),
              matching: find.byType(RotationTransition),
            ),
          )
          .turns
          .value;

      testWidgets('given not every character is placed, then it cannot be '
          'submitted', (tester) async {
        await showPlayScreen(tester, size: wideSize);

        expect(tester.widget<FilledButton>(submitButton).enabled, isFalse);
      });

      group('given every character is placed correctly', () {
        setUp(
          () => placeAll(
            antonCell: antonSolvedCell,
            biankaCell: biankaSolvedCell,
          ),
        );

        testWidgets('when it is submitted, then the characters are marked '
            'correct one after another', (tester) async {
          await showPlayScreen(tester, size: wideSize);

          await submit(tester);
          expect(find.bySemanticsLabel('Richtig'), findsNothing);

          await tester.pump(verdictDuration);
          expect(find.bySemanticsLabel('Richtig'), findsOneWidget);

          await tester.pump(verdictDuration);
          expect(find.bySemanticsLabel('Richtig'), findsNWidgets(2));

          await tester.pump(verdictDuration);
          expect(find.bySemanticsLabel('Richtig'), findsNWidgets(3));
          expect(find.bySemanticsLabel('Falsch'), findsNothing);
        });

        testWidgets('when every verdict is shown, then the victim falls over, '
            'the murderer gets a knife and is named', (tester) async {
          await showPlayScreen(tester, size: wideSize);
          await submit(tester);
          await revealAllVerdicts(tester);
          expect(find.textContaining('Der Mörder ist'), findsNothing);

          await tester.pump(victimFallDuration ~/ 2);
          expect(victimTurns(tester), closeTo(0.125, 0.01));

          await tester.pump(victimFallDuration ~/ 2);
          expect(victimTurns(tester), 0.25);
          expect(find.byType(KnifePicture), findsOneWidget);
          expect(find.text('Der Mörder ist Anton'), findsOneWidget);
        });

        testWidgets('when the player returns to the menu, then the game is '
            'closed', (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: Builder(
                builder: (context) => TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => PlayScreen(controller: controller),
                    ),
                  ),
                  child: const Text('Spielen'),
                ),
              ),
            ),
          );
          await tester.tap(find.text('Spielen'));
          await tester.pumpAndSettle();
          await submit(tester);
          await revealAllVerdicts(tester);
          await tester.pump(victimFallDuration);

          await tester.tap(find.text('Zum Menü'));
          await tester.pumpAndSettle();

          expect(find.byType(PlayScreen), findsNothing);
        });
      });

      group('given a wrong submission', () {
        setUp(
          () => placeAll(
            antonCell: biankaSolvedCell,
            biankaCell: antonSolvedCell,
          ),
        );

        Future<void> submitAndRevealVerdicts(WidgetTester tester) async {
          await showPlayScreen(tester, size: wideSize);
          await submit(tester);
          await revealAllVerdicts(tester);
        }

        testWidgets('then misplaced characters are marked incorrect and the '
            'murderer stays hidden', (tester) async {
          await submitAndRevealVerdicts(tester);
          await tester.pump(victimFallDuration);

          expect(find.bySemanticsLabel('Falsch'), findsNWidgets(2));
          expect(find.bySemanticsLabel('Richtig'), findsOneWidget);
          expect(find.byType(KnifePicture), findsNothing);
          expect(find.textContaining('Der Mörder ist'), findsNothing);
          expect(find.text('Zum Menü'), findsOneWidget);
        });

        testWidgets('then the victim stays upright', (tester) async {
          await submitAndRevealVerdicts(tester);
          await tester.pump(victimFallDuration);

          expect(victimTurns(tester), 0);
        });

        testWidgets('when the player keeps trying, then the markers are gone '
            'and the placements stay', (tester) async {
          await submitAndRevealVerdicts(tester);

          await tester.tap(find.text('Weiter versuchen'));
          await tester.pump();

          expect(find.bySemanticsLabel('Falsch'), findsNothing);
          expect(find.bySemanticsLabel('Richtig'), findsNothing);
          expect(controller.placements, hasLength(3));
        });

        testWidgets('when the player starts over, then the placements are '
            'gone', (tester) async {
          await submitAndRevealVerdicts(tester);

          await tester.tap(find.text('Neu starten'));
          await tester.pump();

          expect(controller.placements, isEmpty);
          expect(find.bySemanticsLabel('Falsch'), findsNothing);
        });
      });
    });
  });
}
