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

    Finder gridFinder() => find.byWidgetPredicate(
      (widget) => widget is CustomPaint && widget.painter != null,
    );

    List<TextSpan> collectLeafSpans(InlineSpan span) {
      if (span is! TextSpan) return const [];
      final children = span.children;
      if (children == null || children.isEmpty) return [span];
      return [for (final child in children) ...collectLeafSpans(child)];
    }

    TextSpan findRichTextSpan(WidgetTester tester, String substring) {
      for (final widget in tester.widgetList<RichText>(find.byType(RichText))) {
        final root = widget.text;
        if (root is TextSpan && root.toPlainText().contains(substring)) {
          return root;
        }
      }
      fail('No RichText containing "$substring"');
    }

    testWidgets('shows the title and all twelve terms in order', (
      tester,
    ) async {
      await showSheet(tester);

      expect(find.text('Begriffe'), findsOneWidget);

      const titles = [
        'allein',
        'allein mit',
        'neben',
        'vor einem Fenster',
        'westlich von (a)',
        'südöstlich von (a)',
        'zwei Zeilen nördlich von (a)',
        'zweite Zeile',
        'erste Spalte',
        'Ecke',
        'die einzige Person auf einer Schiene',
        'Bereich',
      ];
      for (final title in titles) {
        expect(find.text(title), findsOneWidget);
      }
      final positioned = [
        for (final title in titles)
          (title: title, offset: tester.getTopLeft(find.text(title))),
      ]..sort((a, b) {
        if ((a.offset.dy - b.offset.dy).abs() > 1) {
          return a.offset.dy.compareTo(b.offset.dy);
        }
        return a.offset.dx.compareTo(b.offset.dx);
      });
      expect(
        tester.getTopLeft(find.text('Begriffe')).dy,
        lessThan(positioned.first.offset.dy),
      );
      expect([for (final entry in positioned) entry.title], titles);
      expect(gridFinder(), findsNWidgets(10));
    });

    testWidgets('styles bold and italic emphasis in term definitions', (
      tester,
    ) async {
      await showSheet(tester);

      final besideSpan = findRichTextSpan(tester, 'Direkt darüber');
      expect(
        besideSpan.toPlainText(),
        'Direkt darüber, darunter, links oder rechts davon und im selben '
        'Bereich.',
      );
      expect(
        collectLeafSpans(besideSpan),
        contains(
          isA<TextSpan>()
              .having((span) => span.text, 'text', 'und')
              .having(
                (span) => span.style?.fontWeight,
                'fontWeight',
                FontWeight.bold,
              ),
        ),
      );

      final uniqueSpan = findRichTextSpan(tester, 'Niemand sonst stand');
      expect(
        uniqueSpan.toPlainText(),
        'Niemand sonst stand auf einer Schiene, auch nicht das Opfer. '
        'Dasselbe gilt für alle anderen Bedingungen.',
      );
      expect(
        collectLeafSpans(uniqueSpan),
        contains(
          isA<TextSpan>()
              .having(
                (span) => span.text,
                'text',
                'Dasselbe gilt für alle anderen Bedingungen.',
              )
              .having(
                (span) => span.style?.fontStyle,
                'fontStyle',
                FontStyle.italic,
              ),
        ),
      );
    });

    testWidgets('gives cards in a row equal height and fills available width', (
      tester,
    ) async {
      await showSheet(tester);

      final firstCard = tester.getRect(
        find.ancestor(
          of: find.text('allein'),
          matching: find.byType(DecoratedBox),
        ).first,
      );
      final secondCard = tester.getRect(
        find.ancestor(
          of: find.text('allein mit'),
          matching: find.byType(DecoratedBox),
        ).first,
      );

      expect(firstCard.height, closeTo(secondCard.height, 0.5));
      expect(
        firstCard.left,
        closeTo(PrintHorizontalMargins.defaultPoints, 0.5),
      );
      expect(
        secondCard.right,
        closeTo(
          PuzzleSheet.widthPoints - PrintHorizontalMargins.defaultPoints,
          0.5,
        ),
      );
    });

    testWidgets('respects custom horizontal margins without overflow', (
      tester,
    ) async {
      const margins = PrintHorizontalMargins(
        leftCentimeters: 3.0,
        rightCentimeters: 0.5,
      );
      await showSheet(tester, horizontalMargins: margins);

      final firstCard = tester.getRect(
        find.ancestor(
          of: find.text('allein'),
          matching: find.byType(DecoratedBox),
        ).first,
      );
      final secondCard = tester.getRect(
        find.ancestor(
          of: find.text('allein mit'),
          matching: find.byType(DecoratedBox),
        ).first,
      );

      expect(firstCard.left, closeTo(margins.leftPoints, 0.5));
      expect(
        secondCard.right,
        closeTo(PuzzleSheet.widthPoints - margins.rightPoints, 0.5),
      );
    });
  });
}
