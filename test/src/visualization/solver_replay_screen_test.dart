import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';
import 'package:murdoku_crafter/src/solver/index.dart';
import 'package:murdoku_crafter/src/visualization/index.dart';

import '../create_test_puzzle.dart';

void main() {
  group('SolverReplayScreen', () {
    final puzzle = createTestPuzzle(id: '1', name: 'Villa');
    final firstCharacter = puzzle.characters.first;
    const topLeft = CellPosition(column: 0, row: 0);

    SolverStep step(
      SolverStepKind kind,
      String title, {
      Set<CellPosition>? options,
    }) => SolverStep(
      kind: kind,
      characterId: firstCharacter.id,
      cells: {topLeft},
      title: [TextSegment.plain(title)],
      subtitle: [
        const TextSegment.plain('Weil '),
        TextSegment.bold(firstCharacter.name),
        const TextSegment.plain(' es so sagt.'),
      ],
      optionsByCharacterId: {
        firstCharacter.id: options ?? {topLeft},
      },
    );

    final result = SolverResult(
      status: SolverStatus.none,
      solutions: const [],
      steps: [
        step(SolverStepKind.guess, 'Annahme für Anton'),
        step(
          SolverStepKind.contradiction,
          'Kein Feld mehr möglich',
          options: const {},
        ),
        step(SolverStepKind.undo, 'Annahme zurückgenommen'),
      ],
    );

    Future<void> showReplay(
      WidgetTester tester, {
      SolverResult? replayedResult,
    }) async {
      final controller = SolverReplayController(
        puzzle: puzzle,
        result: replayedResult ?? result,
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(home: SolverReplayScreen(controller: controller)),
      );
    }

    PuzzleGridView mapView(WidgetTester tester) =>
        tester.widget<PuzzleGridView>(find.byType(PuzzleGridView));

    testWidgets('when opened, then every step is listed and the first one '
        'is shown on the grid', (tester) async {
      await showReplay(tester);

      expect(
        find.text('Annahme für Anton', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.text('Kein Feld mehr möglich', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.text('Annahme zurückgenommen', findRichText: true),
        findsOneWidget,
      );
      expect(mapView(tester).placements, {topLeft: firstCharacter});
      expect(find.text('Ergebnis: Keine Lösung'), findsOneWidget);
    });

    testWidgets('when a step is selected, then the grid shows the board after '
        'that step', (tester) async {
      await showReplay(tester);

      await tester.tap(find.text('Kein Feld mehr möglich', findRichText: true));
      await tester.pump();

      expect(mapView(tester).placements, isEmpty);
    });

    testWidgets('when opened, then person names in step texts are bold', (
      tester,
    ) async {
      await showReplay(tester);

      final subtitle = tester.widget<RichText>(
        find
            .descendant(
              of: find.byType(ListTile).first,
              matching: find.byType(RichText),
            )
            .at(1),
      );
      final names = <String>[];
      subtitle.text.visitChildren((span) {
        if (span is TextSpan && span.style?.fontWeight == FontWeight.bold) {
          names.add(span.text ?? '');
        }
        return true;
      });
      expect(names, [firstCharacter.name]);
    });

    testWidgets('when a step is selected, then the grid highlights the cells '
        'it ruled out', (tester) async {
      await showReplay(tester);

      expect(mapView(tester).highlightedCells, {topLeft});
    });

    testWidgets('given a narrow window, then the steps are in a sheet', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(500, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await showReplay(tester);

      expect(
        find.descendant(
          of: find.byType(DraggableScrollableSheet),
          matching: find.text('Annahme zurückgenommen'),
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'when opened, then each step shows its difficulty contribution',
      (tester) async {
        await showReplay(
          tester,
          replayedResult: SolverResult(
            status: SolverStatus.unique,
            solutions: const [],
            steps: [
              SolverStep(
                kind: SolverStepKind.placement,
                characterId: firstCharacter.id,
                cells: const {},
                title: const [TextSegment.plain('Anton ist platziert')],
                subtitle: const [TextSegment.plain('Ein Feld bleibt.')],
                optionsByCharacterId: {
                  firstCharacter.id: {topLeft},
                },
                difficultyWeight: 1,
              ),
            ],
          ),
        );

        expect(find.text('+1'), findsOneWidget);
      },
    );

    testWidgets('when the puzzle has a difficulty, then it is shown', (
      tester,
    ) async {
      await showReplay(
        tester,
        replayedResult: SolverResult(
          status: SolverStatus.unique,
          solutions: const [],
          steps: result.steps,
          difficulty: 42,
        ),
      );

      expect(find.text('Schwierigkeit: 42'), findsOneWidget);
    });

    testWidgets('when the puzzle has no difficulty, then none is shown', (
      tester,
    ) async {
      await showReplay(tester);

      expect(find.textContaining('Schwierigkeit'), findsNothing);
    });

    testWidgets(
      'when opened without assumption steps, then the header shows solvable '
      'without assumptions and the step count',
      (tester) async {
        await showReplay(
          tester,
          replayedResult: SolverResult(
            status: SolverStatus.unique,
            solutions: const [],
            steps: [step(SolverStepKind.placement, 'Anton ist platziert')],
          ),
        );

        expect(find.text('Ohne Annahmen lösbar'), findsOneWidget);
        expect(find.text('Schritte: 1'), findsOneWidget);
      },
    );

    testWidgets(
      'when opened with assumption steps, then the header shows assumptions '
      'required and the step count',
      (tester) async {
        await showReplay(tester);

        expect(find.text('Erfordert Annahmen'), findsOneWidget);
        expect(find.text('Schritte: 3'), findsOneWidget);
      },
    );
  });
}
