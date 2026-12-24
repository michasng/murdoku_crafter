import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/play/index.dart';

import '../solver/build_test_puzzle.dart';

void main() {
  group('SubmissionResultBanner', () {
    Widget bannerOf(Person murderer) => MaterialApp(
      home: SubmissionResultBanner(
        result: SubmissionResult(
          verdicts: [
            for (final person in [murderer, otto])
              PersonVerdict(person: person, isCorrect: true),
          ],
          murderer: murderer,
        ),
        onLeave: () {},
        onStartOver: () {},
        onKeepTrying: () {},
      ),
    );

    testWidgets('given a correct submission, when the murderer has no clue '
        'conditions, then they are named with their pronoun', (tester) async {
      await tester.pumpWidget(bannerOf(anton()));

      expect(find.text('Der Mörder ist Anton (Er)'), findsOneWidget);
    });

    testWidgets(
      'given a correct submission, when the murderer has clue conditions, '
      'then they are named by name alone',
      (tester) async {
        await tester.pumpWidget(bannerOf(anton(inRowClue(1))));

        expect(find.text('Der Mörder ist Anton'), findsOneWidget);
      },
    );
  });
}
