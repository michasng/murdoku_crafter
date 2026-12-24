import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/clue_text.dart';

void main() {
  group('ClueText', () {
    const manVictim = Person(
      id: 0,
      name: 'Chris',
      gender: Gender.man,
      skin: Skin.defaultSkin,
      isVictim: true,
    );

    testWidgets('given the victim clue of a man, then key terms are bold', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ClueText(clue: Clue.victim, owner: manVictim, persons: []),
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

      expect(boldTexts, ['allein', 'Person']);
      expect(
        find.text(
          'Er war allein mit der Person, die den Mord begangen hat.',
          findRichText: true,
        ),
        findsOneWidget,
      );
    });

    testWidgets('given the victim clue of a woman, then she is the subject', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ClueText(
            clue: Clue.victim,
            owner: Person(
              id: 1,
              name: 'Eva',
              gender: Gender.woman,
              skin: Skin.defaultSkin,
              isVictim: true,
            ),
            persons: [],
          ),
        ),
      );

      expect(
        find.text(
          'Sie war allein mit der Person, die den Mord begangen hat.',
          findRichText: true,
        ),
        findsOneWidget,
      );
    });

    testWidgets('given a clue without conditions, then there is no hint', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ClueText(clue: Clue.none, owner: manVictim, persons: []),
        ),
      );

      expect(find.text('Kein Hinweis', findRichText: true), findsOneWidget);
    });
  });
}
