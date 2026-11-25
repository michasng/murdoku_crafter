import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/internal/clue_text.dart';

void main() {
  group('ClueText', () {
    testWidgets('given the victim clue, then key terms are bold', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ClueText(clue: Clue.victim, characters: []),
        ),
      );

      final boldTexts = <String?>[];
      tester.widget<RichText>(find.byType(RichText).last).text.visitChildren((
        span,
      ) {
        if (span is TextSpan && span.style?.fontWeight == FontWeight.bold) {
          boldTexts.add(span.text);
        }
        return true;
      });

      expect(boldTexts, ['allein', 'Mörder']);
    });

    testWidgets('given a clue without conditions, then there is no hint', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ClueText(clue: Clue.none, characters: []),
        ),
      );

      expect(find.text('Kein Hinweis', findRichText: true), findsOneWidget);
    });
  });
}
