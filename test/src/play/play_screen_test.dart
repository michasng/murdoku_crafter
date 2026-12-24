import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';
import 'package:murdoku_crafter/src/play/index.dart';
import 'package:murdoku_crafter/src/print/index.dart';
import 'package:murdoku_crafter/src/theme/index.dart';
import 'package:murdoku_crafter/src/view/index.dart';

import '../grid_paint_order_of.dart';
import '../grid_rect_of.dart';
import '../pan_and_zoom_grid.dart';
import '../print/puzzle_printer_spy.dart';
import '../solver/build_test_puzzle.dart';
import 'solved_test_puzzle.dart';

final _puzzle = buildTestPuzzle(
  areaRows: ['aaaa', 'aaaa', 'aaaa', 'aaaa'],
  persons: [anton(inRowClue(1)), bianka(), otto],
);

void main() {
  group('PlayScreen', () {
    const topLeft = CellPosition(column: 0, row: 0);
    late PlaySessionController controller;
    late PuzzlePrinterSpy printer;

    setUp(() {
      controller = PlaySessionController(puzzle: _puzzle);
      printer = PuzzlePrinterSpy();
    });

    void usePuzzleWithDescription(String description) =>
        controller = PlaySessionController(
          puzzle: _puzzle.copyWith(description: description),
        );

    Future<void> showPlayScreen(
      WidgetTester tester, {
      required Size size,
      ThemeData? globalTheme,
    }) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: globalTheme,
          home: PlayScreen(controller: controller, printer: printer),
        ),
      );
      await tester.pumpAndSettle();
    }

    Offset centerOf(WidgetTester tester, CellPosition position) {
      final gridRect = gridRectOf(tester);
      final cellSizePixels = gridRect.width / _puzzle.columnCount;
      return gridRect.topLeft +
          Offset(
            (position.column + 0.5) * cellSizePixels,
            (position.row + 0.5) * cellSizePixels,
          );
    }

    group('given a wide window', () {
      const wideSize = Size(1200, 800);

      testWidgets('given a description, then it is the first entry of the '
          'tool panel', (tester) async {
        usePuzzleWithDescription('Ein Mord im Herrenhaus.\nWer war es?');

        await showPlayScreen(tester, size: wideSize);

        final description = find.text('Ein Mord im Herrenhaus.\nWer war es?');
        expect(
          find.descendant(
            of: find.byType(PlayToolPanel),
            matching: description,
          ),
          findsOneWidget,
        );
        expect(
          tester.getTopLeft(description).dy,
          lessThan(
            tester
                .getTopLeft(
                  find.descendant(
                    of: find.byType(PlayToolPanel),
                    matching: find.text('Anton'),
                  ),
                )
                .dy,
          ),
        );
      });

      testWidgets('given a blank description, then none is shown', (
        tester,
      ) async {
        usePuzzleWithDescription('  ');

        await showPlayScreen(tester, size: wideSize);

        expect(
          find.descendant(
            of: find.byType(PlayToolPanel),
            matching: find.byType(Divider),
          ),
          findsNWidgets(1),
        );
      });

      testWidgets('then each person is listed with name and clue beside '
          'the grid', (tester) async {
        await showPlayScreen(tester, size: wideSize);

        final toolPanel = find.byType(PlayToolPanel);
        expect(
          find.descendant(of: toolPanel, matching: find.text('Anton')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: toolPanel, matching: find.text('Bianka (Sie)')),
          findsOneWidget,
        );
        expect(
          find.text('Er war in Zeile 2.', findRichText: true),
          findsOneWidget,
        );
        expect(
          find.text(
            'Er war allein mit der Person, die den Mord begangen hat.',
            findRichText: true,
          ),
          findsOneWidget,
        );
        expect(find.byType(DraggableScrollableSheet), findsNothing);
        expect(
          tester
              .getCenter(
                find.descendant(of: toolPanel, matching: find.text('Anton')),
              )
              .dx,
          lessThan(tester.getTopLeft(find.byType(PuzzleGridView)).dx),
        );
      });

      testWidgets('when a cell is long pressed, then the selected person '
          'is placed', (tester) async {
        await showPlayScreen(tester, size: wideSize);

        await tester.longPressAt(centerOf(tester, topLeft));
        await tester.pump();

        expect(controller.placements, {topLeft: anton(inRowClue(1))});
      });

      testWidgets('when a cell is clicked secondarily, then nothing is '
          'placed', (tester) async {
        await showPlayScreen(tester, size: wideSize);

        await tester.tapAt(
          centerOf(tester, topLeft),
          buttons: kSecondaryButton,
        );
        await tester.pump();

        expect(controller.placements, isEmpty);
      });

      testWidgets(
        'when the exclusion tool is selected and a cell tapped, then it is '
        'marked',
        (tester) async {
          await showPlayScreen(tester, size: wideSize);

          await tester.tap(find.text('Ausschließen'));
          await tester.tapAt(centerOf(tester, topLeft));
          await tester.pump();

          expect(controller.exclusionMarks, {topLeft});
        },
      );
    });

    group('view transform', () {
      const wideSize = Size(1200, 800);
      const shiftedRight = CellPosition(column: 1, row: 0);

      Future<void> panWithRightButton(
        WidgetTester tester,
        Offset movement,
      ) async {
        final gesture = await tester.startGesture(
          gridRectOf(tester).topLeft,
          kind: PointerDeviceKind.mouse,
          buttons: kSecondaryButton,
        );
        await gesture.moveBy(movement);
        await gesture.up();
        await tester.pump();
      }

      testWidgets('when the wheel zooms toward a cell, then long pressing '
          'places under the cursor', (tester) async {
        await showPlayScreen(tester, size: wideSize);
        final center = centerOf(tester, topLeft);

        await tester.sendEventToBinding(
          PointerScrollEvent(
            position: center,
            scrollDelta: const Offset(0, -100),
          ),
        );
        await tester.pump();
        await tester.longPressAt(center);
        await tester.pump();

        expect(controller.placements, {topLeft: anton(inRowClue(1))});
      });

      testWidgets('when the grid is panned, then taps hit the shifted cell', (
        tester,
      ) async {
        await showPlayScreen(tester, size: wideSize);
        final topLeftCenter = centerOf(tester, topLeft);
        final cellWidth = gridRectOf(tester).width / _puzzle.columnCount;

        await panWithRightButton(tester, Offset(-cellWidth, 0));

        await tester.tapAt(topLeftCenter);
        await tester.pump();

        expect(controller.candidateMarks.keys, {shiftedRight});
      });

      testWidgets('given a running view transform, when a cell is tapped, '
          'then it is not reported', (tester) async {
        await showPlayScreen(tester, size: wideSize);
        final tappedCenter = centerOf(
          tester,
          const CellPosition(column: 2, row: 2),
        );

        final pan = await tester.startGesture(
          centerOf(tester, topLeft),
          kind: PointerDeviceKind.mouse,
          buttons: kSecondaryButton,
        );
        await pan.moveBy(const Offset(20, 0));
        final tap = await tester.startGesture(
          tappedCenter,
          kind: PointerDeviceKind.mouse,
        );
        await tap.up();
        await tester.pump();
        expect(controller.candidateMarks, isEmpty);

        await pan.up();
        await tester.pump();

        await tester.tapAt(tappedCenter);
        await tester.pump();
        expect(controller.candidateMarks.keys, {
          const CellPosition(column: 2, row: 2),
        });
      });

      testWidgets('given a second finger, when the first is held long, '
          'then nothing is placed', (tester) async {
        await showPlayScreen(tester, size: wideSize);

        final first = await tester.startGesture(
          centerOf(tester, topLeft),
          kind: PointerDeviceKind.touch,
        );
        final second = await tester.startGesture(
          centerOf(tester, const CellPosition(column: 3, row: 3)),
          kind: PointerDeviceKind.touch,
        );
        await tester.pump(kLongPressTimeout);
        await first.up();
        await second.up();
        await tester.pump();

        expect(controller.placements, isEmpty);
      });

      testWidgets('given a quick two-finger tap, then no cell is marked', (
        tester,
      ) async {
        await showPlayScreen(tester, size: wideSize);

        final first = await tester.startGesture(
          centerOf(tester, topLeft),
          kind: PointerDeviceKind.touch,
        );
        final second = await tester.startGesture(
          centerOf(tester, const CellPosition(column: 3, row: 3)),
          kind: PointerDeviceKind.touch,
        );
        await first.up();
        await second.up();
        await tester.pump();

        expect(controller.candidateMarks, isEmpty);
      });
    });

    group('selection preview', () {
      const wideSize = Size(1200, 800);

      testWidgets('then the preview sits at the top-right of the grid '
          'viewport', (tester) async {
        await showPlayScreen(tester, size: wideSize);

        expect(
          tester.getTopRight(find.byType(PlayPreviewBadge)),
          tester.getTopRight(find.byType(TransformableView)),
        );
      });

      testWidgets('given a narrow window with the tools in a sheet, then the '
          'preview sits at the top-right of the grid viewport', (tester) async {
        await showPlayScreen(tester, size: const Size(400, 800));

        expect(
          find.descendant(
            of: find.byType(DraggableScrollableSheet),
            matching: find.text('Anton'),
          ),
          findsOneWidget,
        );
        expect(
          tester.getTopRight(find.byType(PlayPreviewBadge)),
          tester.getTopRight(find.byType(TransformableView)),
        );
      });

      testWidgets('when the grid is panned and zoomed, then the preview stays '
          'fixed', (tester) async {
        await showPlayScreen(tester, size: wideSize);

        await panAndZoomGrid(tester, find.byType(PlayPreviewBadge));
      });
    });

    testWidgets('given a narrow window, then the persons are in a '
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
        CellPosition ottoCell = ottoSolvedCell,
      }) {
        for (final (personId, position) in [
          (antonId, antonCell),
          (biankaId, biankaCell),
          (ottoId, ottoCell),
        ]) {
          controller
            ..selectTool(PlayPersonTool(personId))
            ..holdCell(position);
        }
      }

      Future<void> submit(WidgetTester tester) async {
        await tester.tap(submitButton);
        await tester.pump();
      }

      Future<void> revealAllVerdicts(WidgetTester tester) async {
        for (final _ in solvedTestPuzzle.persons) {
          await tester.pump(verdictDuration);
        }
      }

      Future<void> swingIronSword(WidgetTester tester) async {
        await tester.pump(ironSwordWindupDuration);
        await tester.pump(ironSwordSweepDuration);
      }

      // Wait for whichever of the fall and the splash fade ends later.
      final murderSceneDuration = victimFallDuration > screenSplashFadeDuration
          ? victimFallDuration
          : screenSplashFadeDuration;

      Future<void> revealMurderScene(WidgetTester tester) async {
        await revealAllVerdicts(tester);
        await swingIronSword(tester);
        await tester.pump(murderSceneDuration);
      }

      double victimTurns(WidgetTester tester) => tester
          .widget<RotationTransition>(
            find.ancestor(
              of: find.byType(StandingSkinPicture),
              matching: find.byType(RotationTransition),
            ),
          )
          .turns
          .value;

      double ironSwordTurns(WidgetTester tester) => tester
          .widget<RotationTransition>(
            find.ancestor(
              of: find.byType(IronSwordPicture),
              matching: find.byType(RotationTransition),
            ),
          )
          .turns
          .value;

      testWidgets('given not every person is placed, then it cannot be '
          'submitted', (tester) async {
        await showPlayScreen(tester, size: wideSize);

        expect(tester.widget<FilledButton>(submitButton).enabled, isFalse);
      });

      group('given every person is placed correctly', () {
        setUp(
          () => placeAll(
            antonCell: antonSolvedCell,
            biankaCell: biankaSolvedCell,
          ),
        );

        testWidgets('when it is submitted, then the persons are marked '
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

        testWidgets(
          'when every verdict is shown, then the victim topples '
          'away from the murderer, the murderer gets a ironSword and is named',
          (tester) async {
            await showPlayScreen(tester, size: wideSize);
            await submit(tester);
            await revealAllVerdicts(tester);
            expect(find.textContaining('Der Mörder ist'), findsNothing);
            expect(find.byType(IronSwordPicture), findsNothing);

            await swingIronSword(tester);
            expect(find.byType(IronSwordPicture), findsOneWidget);

            await tester.pump(victimFallDuration ~/ 2);
            expect(victimTurns(tester), closeTo(-0.0625, 0.01));

            // Anton stands down-right of Otto, so Otto topples up-left: an
            // eighth of a turn counter-clockwise, not the fixed quarter turn.
            await tester.pump(victimFallDuration ~/ 2);
            expect(victimTurns(tester), closeTo(-0.125, 0.01));
            expect(find.byType(IronSwordPicture), findsOneWidget);
            await tester.pump(murderSceneDuration - victimFallDuration);
            expect(find.text('Der Mörder ist Anton'), findsOneWidget);
          },
        );

        testWidgets('when the ironSword winds up, then it appears rotated back '
            'from the victim axis and the victim still stands', (tester) async {
          await showPlayScreen(tester, size: wideSize);
          await submit(tester);
          await revealAllVerdicts(tester);

          await tester.pump(ironSwordWindupDuration ~/ 2);

          expect(find.byType(IronSwordPicture), findsOneWidget);
          expect(ironSwordTurns(tester), greaterThan(-0.1528));
          expect(victimTurns(tester), 0);
        });

        testWidgets(
          'when the ironSword sweeps, then it strikes onto the victim '
          'axis and holds it',
          (tester) async {
            await showPlayScreen(tester, size: wideSize);
            await submit(tester);
            await revealAllVerdicts(tester);

            await tester.pump(ironSwordWindupDuration);
            expect(ironSwordTurns(tester), closeTo(0.0972, 0.001));

            await tester.pump(ironSwordSweepDuration);
            expect(ironSwordTurns(tester), closeTo(-0.1528, 0.001));

            await tester.pump(victimFallDuration);
            expect(ironSwordTurns(tester), closeTo(-0.1528, 0.001));
            expect(find.byType(IronSwordPicture), findsOneWidget);
          },
        );

        testWidgets('when the ironSword swings, then only the victim\'s token '
            'rotates', (tester) async {
          await showPlayScreen(tester, size: wideSize);
          await submit(tester);
          await revealMurderScene(tester);

          expect(
            find.ancestor(
              of: find.byType(StandingSkinPicture),
              matching: find.byType(RotationTransition),
            ),
            findsOneWidget,
          );
        });

        testWidgets(
          'when the ironSword hits, then the screen splashes over the '
          'grid and hide the banner until they have faded',
          (tester) async {
            await showPlayScreen(tester, size: wideSize);
            await submit(tester);
            await revealAllVerdicts(tester);
            await swingIronSword(tester);

            expect(find.byType(ScreenSplash), findsOneWidget);
            expect(find.byType(SubmissionResultBanner), findsNothing);

            await tester.pump(screenSplashFadeDuration ~/ 2);
            expect(
              tester.widget<ScreenSplash>(find.byType(ScreenSplash)).opacity,
              closeTo(0.5, 0.01),
            );

            await tester.pump(screenSplashFadeDuration ~/ 2);
            expect(find.byType(ScreenSplash), findsNothing);

            // The banner waits until the later of the fade and the fall
            // is done.
            final sceneRemainder =
                murderSceneDuration - screenSplashFadeDuration;
            if (sceneRemainder > Duration.zero) {
              await tester.pump(
                sceneRemainder - const Duration(milliseconds: 1),
              );
              expect(find.byType(SubmissionResultBanner), findsNothing);
              await tester.pump(const Duration(milliseconds: 1));
            }
            expect(find.byType(ScreenSplash), findsNothing);
            expect(find.byType(SubmissionResultBanner), findsOneWidget);
          },
        );

        testWidgets('when the player starts over mid-reveal, then the screen '
            'splashes are gone', (tester) async {
          await showPlayScreen(tester, size: wideSize);
          await submit(tester);
          await revealAllVerdicts(tester);
          await swingIronSword(tester);
          expect(find.byType(ScreenSplash), findsOneWidget);

          controller.startOver();
          await tester.pump();

          expect(find.byType(ScreenSplash), findsNothing);
        });

        testWidgets('when the murder scene is done, then the result banner '
            'appears', (tester) async {
          await showPlayScreen(tester, size: wideSize);
          await submit(tester);
          await revealAllVerdicts(tester);
          await swingIronSword(tester);
          expect(find.byType(SubmissionResultBanner), findsNothing);

          await tester.pump(victimFallDuration ~/ 2);
          expect(find.byType(SubmissionResultBanner), findsNothing);

          await tester.pump(victimFallDuration ~/ 2);
          await tester.pump(murderSceneDuration - victimFallDuration);
          expect(find.byType(SubmissionResultBanner), findsOneWidget);
        });

        testWidgets(
          'when the murderer holds the ironSword, then it is cell-sized '
          'and pivots on the murderer\'s hand facing the victim',
          (tester) async {
            await showPlayScreen(tester, size: wideSize);
            await submit(tester);
            await revealAllVerdicts(tester);
            await swingIronSword(tester);
            await tester.pump(victimFallDuration ~/ 2);

            final cellSizePixels =
                gridRectOf(tester).width / solvedTestPuzzle.columnCount;
            // Otto is west of Anton at (1, 1), so Anton uses the left hand:
            // 1/8 cell from the left edge and 1/16 cell above the top edge.
            final murdererLeftHand =
                gridRectOf(tester).topLeft +
                const Offset(1.125, 0.9375) * cellSizePixels;
            final ironSword = find.byType(IronSwordPicture);
            expect(
              tester.widget<IronSwordPicture>(ironSword).sizePixels,
              closeTo(cellSizePixels, 0.01),
            );
            final swordImage = tester.widget<Image>(
              find.descendant(of: ironSword, matching: find.byType(Image)),
            );
            expect(swordImage.filterQuality, FilterQuality.none);
            final swingPicture = tester.widget<IronSwordSwingPicture>(
              find.byType(IronSwordSwingPicture),
            );
            expect(swingPicture.hand, IronSwordHand.left);
            final ironSwordObject = tester.renderObject<RenderBox>(ironSword);
            final pommel = ironSwordObject.localToGlobal(
              Offset(0, cellSizePixels),
            );
            expect(
              pommel,
              offsetMoreOrLessEquals(murdererLeftHand, epsilon: 0.01),
            );
            // The blade extends from the left hand toward Otto, up-left.
            final ironSwordCenter = ironSwordObject.localToGlobal(
              ironSwordObject.size.center(Offset.zero),
            );
            expect(ironSwordCenter.dx, lessThan(murdererLeftHand.dx));
            expect(ironSwordCenter.dy, lessThan(murdererLeftHand.dy));
            expect(ironSwordTurns(tester), closeTo(-0.1528, 0.001));
          },
        );

        testWidgets(
          'given the victim is east of the murderer, when the ironSword '
          'swings, then it pivots on the right hand and swings clockwise from '
          'above',
          (tester) async {
            const eastOttoCell = CellPosition(column: 1, row: 0);
            const westAntonCell = CellPosition(column: 0, row: 1);
            final eastVictimPuzzle =
                buildTestPuzzle(
                  areaRows: ['aab', 'aab', 'ccc'],
                  persons: [anton(inRowClue(1)), bianka(inRowClue(2)), otto],
                ).copyWith(
                  status: PuzzleStatus.valid,
                  solution: () => const Solution({
                    antonId: westAntonCell,
                    biankaId: biankaSolvedCell,
                    ottoId: eastOttoCell,
                  }),
                );
            controller = PlaySessionController(puzzle: eastVictimPuzzle);
            placeAll(
              antonCell: westAntonCell,
              biankaCell: biankaSolvedCell,
              ottoCell: eastOttoCell,
            );

            await showPlayScreen(tester, size: wideSize);
            await submit(tester);
            await revealAllVerdicts(tester);

            await tester.pump(ironSwordWindupDuration);
            expect(ironSwordTurns(tester), closeTo(-0.0972, 0.001));

            await tester.pump(ironSwordSweepDuration);
            expect(ironSwordTurns(tester), closeTo(0.1528, 0.001));

            final cellSizePixels =
                gridRectOf(tester).width / eastVictimPuzzle.columnCount;
            final murdererRightHand =
                gridRectOf(tester).topLeft +
                const Offset(0.875, 0.9375) * cellSizePixels;
            final swingPicture = tester.widget<IronSwordSwingPicture>(
              find.byType(IronSwordSwingPicture),
            );
            expect(swingPicture.hand, IronSwordHand.right);
            final ironSwordObject = tester.renderObject<RenderBox>(
              find.byType(IronSwordPicture),
            );
            final pommel = ironSwordObject.localToGlobal(
              Offset(0, cellSizePixels),
            );
            expect(
              pommel,
              offsetMoreOrLessEquals(murdererRightHand, epsilon: 0.01),
            );
            final ironSwordCenter = ironSwordObject.localToGlobal(
              ironSwordObject.size.center(Offset.zero),
            );
            expect(ironSwordCenter.dx, greaterThan(murdererRightHand.dx));
            expect(ironSwordCenter.dy, lessThan(murdererRightHand.dy));
          },
        );

        testWidgets('when the ironSword hits, then blood splashes across the '
            "victim's cell and cells beside it, and it stays", (tester) async {
          await showPlayScreen(tester, size: wideSize);
          await submit(tester);
          await revealAllVerdicts(tester);

          await tester.pump(ironSwordWindupDuration ~/ 2);
          expect(find.byType(BloodSplashPicture), findsNothing);

          await tester.pump(ironSwordWindupDuration ~/ 2);
          await tester.pump(ironSwordSweepDuration);
          expect(find.byType(BloodSplashPicture), findsWidgets);

          final gridRect = gridRectOf(tester);
          final cellSizePixels = gridRect.width / solvedTestPuzzle.columnCount;
          // Otto stands mid-grid, so the victim's cell plus the picked
          // adjacent cells are always splashed, whatever the seed.
          expect(
            find.byType(BloodSplashPicture),
            findsNWidgets(1 + bloodSplashAdjacentCellCount),
          );
          final splashAt = find.byWidgetPredicate(
            (widget) =>
                widget is Positioned &&
                widget.left == cellSizePixels * (ottoSolvedCell.column + 1) &&
                widget.top == cellSizePixels * (ottoSolvedCell.row + 1),
          );
          expect(
            find.descendant(
              of: splashAt,
              matching: find.byType(BloodSplashPicture),
            ),
            findsOneWidget,
          );
          // The blood is grid furniture: it is painted beneath the
          // person tokens, never over them.
          final gridWidgetOrder = tester
              .widgetList(
                find.descendant(
                  of: find.byType(PuzzleGridView),
                  matching: find.byWidgetPredicate(
                    (widget) =>
                        widget is BloodSplashPicture ||
                        widget is StandingSkinPicture,
                  ),
                ),
              )
              .toList();
          expect(
            gridWidgetOrder.indexWhere(
              (widget) => widget is BloodSplashPicture,
            ),
            lessThan(
              gridWidgetOrder.indexWhere(
                (widget) => widget is StandingSkinPicture,
              ),
            ),
          );

          await tester.pump(victimFallDuration);
          expect(find.byType(BloodSplashPicture), findsWidgets);
        });

        testWidgets('when the player starts over, then the grid is clean of '
            'blood', (tester) async {
          await showPlayScreen(tester, size: wideSize);
          await submit(tester);
          await revealMurderScene(tester);
          expect(find.byType(BloodSplashPicture), findsWidgets);

          controller.startOver();
          await tester.pump();

          expect(find.byType(BloodSplashPicture), findsNothing);
        });

        testWidgets('when the grid is panned, then the result banner stays '
            'fixed', (tester) async {
          await showPlayScreen(tester, size: wideSize);
          await submit(tester);
          await revealMurderScene(tester);
          final bannerBefore = tester.getRect(
            find.byType(SubmissionResultBanner),
          );

          final gesture = await tester.startGesture(
            tester.getCenter(find.byType(PuzzleGridView)),
            kind: PointerDeviceKind.mouse,
            buttons: kSecondaryButton,
          );
          await gesture.moveBy(const Offset(50, 20));
          await gesture.up();
          await tester.pump();

          expect(
            tester.getRect(find.byType(SubmissionResultBanner)),
            bannerBefore,
          );
        });

        testWidgets('given the result banner, then the preview stays over '
            'the grid', (tester) async {
          await showPlayScreen(tester, size: wideSize);
          await tester.tap(find.text('Radierer'));
          await tester.pump();

          await submit(tester);
          await revealMurderScene(tester);

          expect(find.byType(SubmissionResultBanner), findsOneWidget);
          expect(find.bySemanticsLabel('Ausgewählt: Radierer'), findsOneWidget);
          expect(
            tester.getTopRight(find.byType(PlayPreviewBadge)),
            tester.getTopRight(find.byType(TransformableView)),
          );
        });

        testWidgets(
          'when verdicts and the ironSword are shown, then correct verdict '
          'circles sit behind persons, area names over persons, and the '
          'ironSword over area names',
          (tester) async {
            await showPlayScreen(tester, size: wideSize);
            await submit(tester);
            await revealAllVerdicts(tester);
            await swingIronSword(tester);

            final correctVerdictOrders = [
              for (final element in find.bySemanticsLabel('Richtig').evaluate())
                gridPaintOrderOf(tester, find.byWidget(element.widget)),
            ];
            final personOrders = [
              for (final element in find.byType(StandingSkinPicture).evaluate())
                gridPaintOrderOf(tester, find.byWidget(element.widget)),
            ];
            final areaNameOrder = gridPaintOrderOf(
              tester,
              find.descendant(
                of: find.byType(PuzzleGridView),
                matching: find.text('a'),
              ),
            );
            final ironSwordOrder = gridPaintOrderOf(
              tester,
              find.byType(IronSwordPicture),
            );

            expect(correctVerdictOrders, hasLength(3));
            expect(personOrders, hasLength(3));
            expect(
              correctVerdictOrders.reduce((a, b) => a > b ? a : b),
              lessThan(personOrders.reduce((a, b) => a < b ? a : b)),
            );
            expect(
              personOrders.reduce((a, b) => a > b ? a : b),
              lessThan(areaNameOrder),
            );
            expect(areaNameOrder, lessThan(ironSwordOrder));
          },
        );

        testWidgets('when the player returns to the menu, then the game is '
            'closed', (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: Builder(
                builder: (context) => TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) =>
                          PlayScreen(controller: controller, printer: printer),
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
          await revealMurderScene(tester);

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

        testWidgets('then misplaced persons are marked incorrect and the '
            'murderer stays hidden', (tester) async {
          await submitAndRevealVerdicts(tester);
          await tester.pump(ironSwordWindupDuration);
          await tester.pump(ironSwordSweepDuration);
          await tester.pump(victimFallDuration);

          expect(find.bySemanticsLabel('Falsch'), findsNWidgets(2));
          expect(find.bySemanticsLabel('Richtig'), findsOneWidget);
          expect(find.byType(IronSwordPicture), findsNothing);
          expect(find.textContaining('Der Mörder ist'), findsNothing);
          expect(find.text('Zum Menü'), findsOneWidget);
        });

        testWidgets('then the victim stays upright and no ironSword appears', (
          tester,
        ) async {
          await submitAndRevealVerdicts(tester);
          await tester.pump(ironSwordWindupDuration);
          await tester.pump(ironSwordSweepDuration);
          await tester.pump(victimFallDuration);

          expect(victimTurns(tester), 0);
          expect(find.byType(IronSwordPicture), findsNothing);
          expect(find.byType(BloodSplashPicture), findsNothing);
        });

        testWidgets('then the screen never splashes', (tester) async {
          await submitAndRevealVerdicts(tester);
          await tester.pump(ironSwordWindupDuration);
          await tester.pump(ironSwordSweepDuration);
          await tester.pump(victimFallDuration);

          expect(find.byType(ScreenSplash), findsNothing);
        });

        testWidgets(
          'then correct verdict circles sit behind persons and incorrect '
          'verdict crosses sit over persons and area names',
          (tester) async {
            await submitAndRevealVerdicts(tester);

            final correctVerdictOrder = gridPaintOrderOf(
              tester,
              find.bySemanticsLabel('Richtig'),
            );
            final incorrectVerdictOrders = [
              for (final element in find.bySemanticsLabel('Falsch').evaluate())
                gridPaintOrderOf(tester, find.byWidget(element.widget)),
            ];
            final personOrders = [
              for (final element in find.byType(StandingSkinPicture).evaluate())
                gridPaintOrderOf(tester, find.byWidget(element.widget)),
            ];
            final areaNameOrder = gridPaintOrderOf(
              tester,
              find.descendant(
                of: find.byType(PuzzleGridView),
                matching: find.text('a'),
              ),
            );

            expect(incorrectVerdictOrders, hasLength(2));
            expect(personOrders, hasLength(3));
            expect(
              correctVerdictOrder,
              lessThan(personOrders.reduce((a, b) => a < b ? a : b)),
            );
            expect(
              personOrders.reduce((a, b) => a > b ? a : b),
              lessThan(areaNameOrder),
            );
            expect(
              areaNameOrder,
              lessThan(incorrectVerdictOrders.reduce((a, b) => a < b ? a : b)),
            );
          },
        );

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

    group('given help', () {
      const wideSize = Size(1200, 800);

      testWidgets(
        'given a puzzle with a color scheme, when help is opened and printed, '
        'then it uses the puzzle color scheme and prints as Hilfe',
        (tester) async {
          controller = PlaySessionController(
            puzzle: _puzzle.copyWith(
              colorScheme: () => AppColorScheme.terracottaSand,
            ),
          );
          await showPlayScreen(
            tester,
            size: wideSize,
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
            AppColorScheme.terracottaSand.background,
          );

          tester
              .widget<Slider>(
                find.descendant(
                  of: find.ancestor(
                    of: find.textContaining('Rechts:'),
                    matching: find.byType(Row),
                  ),
                  matching: find.byType(Slider),
                ),
              )
              .onChanged
              ?.call(2.0);
          await tester.pump();
          await tester.tap(find.text('Drucken'));
          await tester.pumpAndSettle();

          expect(find.byType(PrintPreviewDialog), findsNothing);
          expect(printer.printedDocumentNames, ['Hilfe']);
          final [page] = printer.printedPages.single;
          expect(page.colorScheme, AppColorScheme.terracottaSand);
          expect(
            page.sheet,
            isA<HelpTermsSheet>().having(
              (sheet) => sheet.horizontalMargins,
              'horizontalMargins',
              const PrintHorizontalMargins(rightCentimeters: 2.0),
            ),
          );
        },
      );

      testWidgets(
        'given a puzzle without a color scheme, when help is opened and '
        'printed, then it falls back to the global color scheme',
        (tester) async {
          await showPlayScreen(
            tester,
            size: wideSize,
            globalTheme: buildTheme(AppColorScheme.coralSky),
          );

          await tester.tap(
            find.descendant(
              of: find.byType(AppBar),
              matching: find.byTooltip('Hilfe'),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            Theme.of(
              tester.element(find.byType(HelpTermsSheet)),
            ).scaffoldBackgroundColor,
            AppColorScheme.coralSky.background,
          );

          await tester.tap(find.text('Drucken'));
          await tester.pumpAndSettle();

          expect(printer.printedDocumentNames, ['Hilfe']);
          final [page] = printer.printedPages.single;
          expect(page.colorScheme, isNull);
        },
      );

      testWidgets(
        'given a failing printer, when help is printed, then a failure '
        'message shows',
        (tester) async {
          printer.failure = StateError('no printer');
          await showPlayScreen(tester, size: wideSize);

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
