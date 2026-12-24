import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/print/index.dart';
import 'package:murdoku_crafter/src/theme/index.dart';

void main() {
  group('HelpTermsSheet', () {
    setUpAll(() async {
      final nunitoLoader = FontLoader('Nunito');
      for (final weight in ['Regular', 'Bold']) {
        nunitoLoader.addFont(
          rootBundle.load('assets/fonts/Nunito-$weight.ttf'),
        );
      }
      await nunitoLoader.load();
      final pixelFontLoader = FontLoader(pixelFontFamily);
      pixelFontLoader.addFont(
        rootBundle.load('assets/fonts/Jersey10-Regular.ttf'),
      );
      await pixelFontLoader.load();
    });

    Future<void> showSheet(
      WidgetTester tester, {
      PrintHorizontalMargins horizontalMargins =
          PrintHorizontalMargins.defaultMargins,
    }) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(
        PuzzleSheet.widthPoints,
        PuzzleSheet.heightPoints,
      );
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(AppColorScheme.terracottaSand),
          home: Scaffold(
            body: HelpTermsSheet(horizontalMargins: horizontalMargins),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('respects custom horizontal margins without overflow', (
      tester,
    ) async {
      const margins = PrintHorizontalMargins(
        leftCentimeters: 3.0,
        rightCentimeters: 0.5,
      );
      await showSheet(tester, horizontalMargins: margins);

      final firstCard = tester.getRect(
        find
            .ancestor(
              of: find.text('allein'),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final secondCard = tester.getRect(
        find
            .ancestor(
              of: find.text('allein mit'),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );

      expect(firstCard.left, closeTo(margins.leftPoints, 0.5));
      expect(
        secondCard.right,
        closeTo(PuzzleSheet.widthPoints - margins.rightPoints, 0.5),
      );
    });
  });
}
