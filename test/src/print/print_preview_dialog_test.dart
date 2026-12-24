import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';
import 'package:murdoku_crafter/src/print/index.dart';
import 'package:murdoku_crafter/src/theme/index.dart';

import '../create_test_puzzle.dart';

Future<ui.Image> _createTestImage() async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(const ui.Rect.fromLTWH(0, 0, 1, 1), ui.Paint());
  final picture = recorder.endRecording();
  final image = await picture.toImage(1, 1);
  picture.dispose();
  addTearDown(image.dispose);
  return image;
}

void main() {
  group('PrintPreviewDialog', () {
    Future<void> openDialog(
      WidgetTester tester, {
      required List<Puzzle> puzzles,
      ThemeData? theme,
      Map<AreaTexture, List<ui.Image>>? textureFrames,
      Map<Skin, ui.Image> skinImages = const {},
      Size surfaceSize = const Size(1280, 900),
      void Function(PrintHorizontalMargins? result)? onResult,
    }) async {
      tester.view.physicalSize = surfaceSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      Widget app = MaterialApp(
        theme: theme ?? buildTheme(AppColorScheme.dustyRoseCream),
        home: Builder(
          builder: (context) => FilledButton(
            onPressed: () async {
              final result = await showDialog<PrintHorizontalMargins>(
                context: context,
                builder: (_) => PrintPreviewDialog.puzzles(puzzles: puzzles),
              );
              onResult?.call(result);
            },
            child: const Text('Open'),
          ),
        ),
      );
      if (textureFrames != null) {
        app = AnimatedAreaTextureScope(frames: textureFrames, child: app);
      }
      if (skinImages.isNotEmpty) {
        app = SkinScope(images: skinImages, child: app);
      }

      await tester.pumpWidget(app);
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    IconButton iconButtonByTooltip(WidgetTester tester, String tooltip) =>
        tester.widget<IconButton>(
          find.ancestor(
            of: find.byTooltip(tooltip),
            matching: find.byType(IconButton),
          ),
        );

    group('given one puzzle', () {
      testWidgets('shows the first page and disables previous', (tester) async {
        await openDialog(
          tester,
          puzzles: [createTestPuzzle(id: '1', name: 'Villa')],
        );

        expect(find.byType(PuzzleSheet), findsOneWidget);
        expect(find.text('1 / 3'), findsOneWidget);
        expect(
          iconButtonByTooltip(tester, 'Vorherige Seite').onPressed,
          isNull,
        );
        expect(
          iconButtonByTooltip(tester, 'Nächste Seite').onPressed,
          isNotNull,
        );
      });
    });

    group('when navigating next and previous', () {
      testWidgets('steps through all assembled sheets', (tester) async {
        await openDialog(
          tester,
          puzzles: [
            createTestPuzzle(id: '1', name: 'Villa'),
            createTestPuzzle(id: '2', name: 'Schloss'),
          ],
        );

        expect(find.text('1 / 4'), findsOneWidget);
        expect(find.byType(PuzzleSheet), findsOneWidget);

        await tester.tap(find.byTooltip('Nächste Seite'));
        await tester.pump();
        expect(find.text('2 / 4'), findsOneWidget);
        expect(find.byType(PuzzleSheet), findsOneWidget);
        expect(
          iconButtonByTooltip(tester, 'Vorherige Seite').onPressed,
          isNotNull,
        );

        await tester.tap(find.byTooltip('Nächste Seite'));
        await tester.pump();
        expect(find.text('3 / 4'), findsOneWidget);
        expect(find.byType(SolutionSheet), findsOneWidget);

        await tester.tap(find.byTooltip('Nächste Seite'));
        await tester.pump();
        expect(find.text('4 / 4'), findsOneWidget);
        expect(find.byType(SketchGridSheet), findsOneWidget);
        expect(iconButtonByTooltip(tester, 'Nächste Seite').onPressed, isNull);

        await tester.tap(find.byTooltip('Vorherige Seite'));
        await tester.pump();
        expect(find.text('3 / 4'), findsOneWidget);
        expect(find.byType(SolutionSheet), findsOneWidget);
      });
    });

    group('given a puzzle with its own color scheme', () {
      testWidgets(
        'uses that color scheme on its puzzle page and the global one on '
        'solutions',
        (tester) async {
          final globalTheme = buildTheme(AppColorScheme.dustyRoseCream);
          final puzzleTheme = buildTheme(AppColorScheme.sageOat);
          final puzzle = createTestPuzzle(
            id: '1',
            name: 'Villa',
          ).copyWith(colorScheme: () => AppColorScheme.sageOat);

          await openDialog(tester, puzzles: [puzzle], theme: globalTheme);

          final puzzleSheetContext = tester.element(find.byType(PuzzleSheet));
          expect(
            Theme.of(puzzleSheetContext).scaffoldBackgroundColor,
            puzzleTheme.scaffoldBackgroundColor,
          );

          await tester.tap(find.byTooltip('Nächste Seite'));
          await tester.pump();

          final solutionSheetContext = tester.element(
            find.byType(SolutionSheet),
          );
          expect(
            Theme.of(solutionSheetContext).scaffoldBackgroundColor,
            globalTheme.scaffoldBackgroundColor,
          );
        },
      );
    });

    group('given animated area textures and skins', () {
      testWidgets('uses static first-frame textures and skins', (tester) async {
        const waterTexture = AreaTexture('wasser');
        final waterFrames = [
          await _createTestImage(),
          await _createTestImage(),
        ];
        final skinImage = await _createTestImage();
        final puzzle = createTestPuzzle(id: '1', name: 'Villa');

        await openDialog(
          tester,
          puzzles: [puzzle],
          textureFrames: {waterTexture: waterFrames},
          skinImages: {Skin.defaultSkin: skinImage},
        );

        await tester.pump(waterTexture.frameDuration);

        final sheetContext = tester.element(find.byType(PuzzleSheet));
        expect(
          AreaTextureScope.imagesOf(sheetContext)[waterTexture],
          same(waterFrames[0]),
        );
        expect(
          SkinScope.imageOf(sheetContext, Skin.defaultSkin),
          same(skinImage),
        );
      });
    });

    group('when panned or zoomed and switching pages', () {
      testWidgets('resets pan and zoom', (tester) async {
        await openDialog(
          tester,
          puzzles: [createTestPuzzle(id: '1', name: 'Villa')],
        );

        final initialRect = tester.getRect(find.byType(PuzzleSheet));
        final center = initialRect.center;

        final drag = await tester.startGesture(
          center,
          kind: PointerDeviceKind.mouse,
          buttons: kPrimaryButton,
        );
        await drag.moveBy(const Offset(40, 20));
        await drag.up();
        await tester.sendEventToBinding(
          PointerScrollEvent(
            position: center,
            scrollDelta: const Offset(0, -100),
            kind: PointerDeviceKind.mouse,
          ),
        );
        await tester.pump();

        final transformedRect = tester.getRect(find.byType(PuzzleSheet));
        expect(transformedRect.width, greaterThan(initialRect.width));
        expect(
          transformedRect.center.dx,
          isNot(closeTo(initialRect.center.dx, 1)),
        );

        await tester.tap(find.byTooltip('Nächste Seite'));
        await tester.pump();
        await tester.tap(find.byTooltip('Vorherige Seite'));
        await tester.pump();

        final resetRect = tester.getRect(find.byType(PuzzleSheet));
        expect(resetRect.width, closeTo(initialRect.width, 0.5));
        expect(resetRect.center.dx, closeTo(initialRect.center.dx, 0.5));
        expect(resetRect.center.dy, closeTo(initialRect.center.dy, 0.5));
      });
    });

    group('given responsive viewports', () {
      for (final (label, size) in [
        ('mobile', const Size(360, 640)),
        ('desktop', const Size(1280, 900)),
      ]) {
        testWidgets('fits without overflow on $label', (tester) async {
          await openDialog(
            tester,
            puzzles: [createTestPuzzle(id: '1', name: 'Villa')],
            surfaceSize: size,
          );

          expect(find.byType(PuzzleSheet), findsOneWidget);
        });
      }
    });

    group('when Abbrechen is pressed', () {
      testWidgets('closes with null', (tester) async {
        PrintHorizontalMargins? dialogResult =
            PrintHorizontalMargins.defaultMargins;
        await openDialog(
          tester,
          puzzles: [createTestPuzzle(id: '1', name: 'Villa')],
          onResult: (result) => dialogResult = result,
        );

        await tester.tap(find.text('Abbrechen'));
        await tester.pumpAndSettle();

        expect(dialogResult, isNull);
        expect(find.byType(PrintPreviewDialog), findsNothing);
      });
    });

    group('when Drucken is pressed', () {
      testWidgets('closes with the selected horizontal margins', (
        tester,
      ) async {
        PrintHorizontalMargins? dialogResult;
        await openDialog(
          tester,
          puzzles: [createTestPuzzle(id: '1', name: 'Villa')],
          onResult: (result) => dialogResult = result,
        );

        await tester.tap(find.text('Drucken'));
        await tester.pumpAndSettle();

        expect(dialogResult, PrintHorizontalMargins.defaultMargins);
        expect(find.byType(PrintPreviewDialog), findsNothing);
      });
    });

    group('when adjusting horizontal margin sliders', () {
      Slider sliderByLabel(WidgetTester tester, String label) =>
          tester.widget<Slider>(
            find.descendant(
              of: find.ancestor(
                of: find.textContaining('$label:'),
                matching: find.byType(Row),
              ),
              matching: find.byType(Slider),
            ),
          );

      testWidgets(
        'updates puzzle and solution sheets live and returns chosen margins',
        (tester) async {
          PrintHorizontalMargins? dialogResult;
          await openDialog(
            tester,
            puzzles: [createTestPuzzle(id: '1', name: 'Villa')],
            onResult: (result) => dialogResult = result,
          );

          sliderByLabel(tester, 'Links').onChanged?.call(2.5);
          sliderByLabel(tester, 'Rechts').onChanged?.call(0.5);
          await tester.pump();

          const expectedMargins = PrintHorizontalMargins(
            leftCentimeters: 2.5,
            rightCentimeters: 0.5,
          );
          expect(find.text('Links: 2,5 cm'), findsOneWidget);
          expect(find.text('Rechts: 0,5 cm'), findsOneWidget);
          expect(
            tester
                .widget<PuzzleSheet>(find.byType(PuzzleSheet))
                .horizontalMargins,
            expectedMargins,
          );

          await tester.tap(find.byTooltip('Nächste Seite'));
          await tester.pump();
          expect(
            tester
                .widget<SolutionSheet>(find.byType(SolutionSheet))
                .horizontalMargins,
            expectedMargins,
          );

          await tester.tap(find.text('Drucken'));
          await tester.pumpAndSettle();
          expect(dialogResult, expectedMargins);
        },
      );

      testWidgets('disables sliders with a tooltip on sketch grid pages', (
        tester,
      ) async {
        await openDialog(
          tester,
          puzzles: [createTestPuzzle(id: '1', name: 'Villa')],
        );

        expect(sliderByLabel(tester, 'Links').onChanged, isNotNull);
        expect(sliderByLabel(tester, 'Rechts').onChanged, isNotNull);
        expect(
          find.byTooltip('Skizzenraster nutzen immer den Standardrand'),
          findsNothing,
        );

        await tester.tap(find.byTooltip('Nächste Seite'));
        await tester.pump();
        await tester.tap(find.byTooltip('Nächste Seite'));
        await tester.pump();

        expect(find.byType(SketchGridSheet), findsOneWidget);
        expect(sliderByLabel(tester, 'Links').onChanged, isNull);
        expect(sliderByLabel(tester, 'Rechts').onChanged, isNull);
        expect(
          find.byTooltip('Skizzenraster nutzen immer den Standardrand'),
          findsOneWidget,
        );
      });
    });

    group('given custom pages and title', () {
      testWidgets(
        'renders the title, previews the pages, and passes margin changes',
        (tester) async {
          PrintHorizontalMargins? dialogResult;
          final receivedMargins = <PrintHorizontalMargins>[];

          tester.view.physicalSize = const Size(1280, 900);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            MaterialApp(
              theme: buildTheme(AppColorScheme.dustyRoseCream),
              home: Builder(
                builder: (context) => FilledButton(
                  onPressed: () async {
                    dialogResult = await showDialog<PrintHorizontalMargins>(
                      context: context,
                      builder: (_) => PrintPreviewDialog(
                        title: 'Hilfe',
                        buildPages: (margins) {
                          receivedMargins.add(margins);
                          return [
                            (
                              sheet: const SizedBox(
                                width: PuzzleSheet.widthPoints,
                                height: PuzzleSheet.heightPoints,
                                child: Text('Hilfeseite 1'),
                              ),
                              colorScheme: null,
                              adjustableMargins: true,
                            ),
                            (
                              sheet: const SizedBox(
                                width: PuzzleSheet.widthPoints,
                                height: PuzzleSheet.heightPoints,
                                child: Text('Hilfeseite 2'),
                              ),
                              colorScheme: null,
                              adjustableMargins: true,
                            ),
                          ];
                        },
                      ),
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          );

          await tester.tap(find.text('Open'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text('Hilfe'), findsOneWidget);
          expect(find.text('Hilfeseite 1'), findsOneWidget);
          expect(find.text('1 / 2'), findsOneWidget);

          final leftSlider = tester.widget<Slider>(
            find.descendant(
              of: find.ancestor(
                of: find.textContaining('Links:'),
                matching: find.byType(Row),
              ),
              matching: find.byType(Slider),
            ),
          );
          leftSlider.onChanged?.call(2.0);
          await tester.pump();

          const expectedMargins = PrintHorizontalMargins(leftCentimeters: 2.0);
          expect(receivedMargins.last, expectedMargins);

          await tester.tap(find.text('Drucken'));
          await tester.pumpAndSettle();
          expect(dialogResult, expectedMargins);
        },
      );
    });

    group('given a single custom page', () {
      testWidgets(
        'uses the default title and hides page navigation controls',
        (tester) async {
          tester.view.physicalSize = const Size(1280, 900);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            MaterialApp(
              theme: buildTheme(AppColorScheme.dustyRoseCream),
              home: Builder(
                builder: (context) => FilledButton(
                  onPressed: () => showDialog<PrintHorizontalMargins>(
                    context: context,
                    builder: (_) => PrintPreviewDialog(
                      buildPages: (_) => [
                        (
                          sheet: const SizedBox(
                            width: PuzzleSheet.widthPoints,
                            height: PuzzleSheet.heightPoints,
                            child: Text('Einzelne Seite'),
                          ),
                          colorScheme: null,
                          adjustableMargins: true,
                        ),
                      ],
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          );

          await tester.tap(find.text('Open'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text('Druckvorschau'), findsOneWidget);
          expect(find.text('Einzelne Seite'), findsOneWidget);
          expect(find.byTooltip('Vorherige Seite'), findsNothing);
          expect(find.byTooltip('Nächste Seite'), findsNothing);
          expect(find.text('1 / 1'), findsNothing);
        },
      );
    });
  });
}
