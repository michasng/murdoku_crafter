import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/map/index.dart';
import 'package:murdoku_maker/src/solver/index.dart';
import 'package:murdoku_maker/src/visualization/index.dart';

import '../create_test_puzzle.dart';
import 'wait_fake.dart';

void main() {
  group('SolverReplayScreen', () {
    final puzzle = createTestPuzzle(id: '1', name: 'Villa');
    final firstCharacter = puzzle.characters.first;
    const topLeft = CellPosition(column: 0, row: 0);

    SolverStep step(SolverStepKind kind, String description) => SolverStep(
      kind: kind,
      ruleName: 'Annahme',
      characterId: firstCharacter.id,
      cells: {topLeft},
      description: description,
      optionsByCharacterId: {
        firstCharacter.id: {topLeft},
      },
    );

    final result = SolverResult(
      status: SolverStatus.none,
      solutions: const [],
      steps: [
        step(SolverStepKind.guess, 'Annahme: Anton auf Feld (1,1)'),
        step(SolverStepKind.contradiction, 'Kein Feld mehr möglich'),
        step(SolverStepKind.undo, 'Annahme zurückgenommen'),
      ],
    );

    late WaitFake waitFake;

    setUp(() => waitFake = WaitFake());

    Future<void> showReplay(WidgetTester tester) async {
      final controller = SolverReplayController(
        puzzle: puzzle,
        result: result,
        wait: waitFake.wait,
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(home: SolverReplayScreen(controller: controller)),
      );
    }

    MapView mapView(WidgetTester tester) =>
        tester.widget<MapView>(find.byType(MapView));

    testWidgets('when opened, then the first step is shown on the map', (
      tester,
    ) async {
      await showReplay(tester);

      expect(find.text('Schritt 1 von 3 · Annahme'), findsOneWidget);
      expect(find.text('Annahme: Anton auf Feld (1,1)'), findsOneWidget);
      expect(mapView(tester).placements, {topLeft: firstCharacter});
      expect(find.textContaining('Ergebnis'), findsNothing);
    });

    testWidgets('when the replay reaches the last step, then the overall '
        'result is shown', (tester) async {
      await showReplay(tester);

      waitFake.elapse();
      await tester.pumpAndSettle();
      waitFake.elapse();
      await tester.pumpAndSettle();

      expect(find.text('Annahme zurückgenommen'), findsOneWidget);
      expect(find.text('Ergebnis: Keine Lösung'), findsOneWidget);
    });

    testWidgets('when a speed is chosen, then the next step follows at it', (
      tester,
    ) async {
      await showReplay(tester);

      await tester.tap(find.text('Schnell'));
      waitFake.elapse();
      await tester.pumpAndSettle();

      expect(waitFake.requestedDurations, [
        ReplaySpeed.normal.stepDuration,
        ReplaySpeed.fast.stepDuration,
      ]);
    });
  });
}
