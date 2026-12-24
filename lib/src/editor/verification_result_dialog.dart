import 'dart:math';

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../grid/index.dart';
import '../solver/index.dart';
import '../visualization/index.dart';
import 'verification_report.dart';

class VerificationResultDialog extends StatelessWidget {
  const VerificationResultDialog({
    super.key,
    required this.puzzle,
    required this.report,
    required this.createReplayController,
    required this.onSave,
  });

  static const _solutionGridSizePixels = 320.0;
  static const _spacingPixels = 12.0;

  final Puzzle puzzle;

  final VerificationReport report;

  final CreateSolverReplayController createReplayController;

  final Future<void> Function() onSave;

  Future<void> _save(BuildContext context) async {
    final navigator = Navigator.of(context);
    await onSave();
    navigator.pop();
  }

  Future<void> _replaySolverSteps(BuildContext context) async {
    final replayController = createReplayController(puzzle, report.result);
    final replayRoute = MaterialPageRoute<void>(
      builder: (context) => SolverReplayScreen(controller: replayController),
    );
    await Navigator.of(context).push(replayRoute);
    await replayRoute.completed;
    replayController.dispose();
  }

  Widget? _buildMurdererSubtitle(BuildContext context, Solution solution) {
    final murderer = findMurderer(puzzle, solution);
    if (murderer == null) return null;
    return Text(
      'Der Mörder ist ${formatCharacterName(murderer)}.',
      style: Theme.of(context).textTheme.titleMedium,
    );
  }

  Widget _buildUniqueSolutionSummary(BuildContext context) {
    final difficulty = report.result.difficulty;
    return Wrap(
      spacing: _spacingPixels,
      runSpacing: 4,
      children: [
        Text(formatAssumptionsRequired(report.result.assumptionsRequired)),
        if (difficulty != null) Text('Schwierigkeit: $difficulty'),
      ],
    );
  }

  double? _fittedContentWidth(double maxWidth, int solutionCount) {
    if (solutionCount == 0) return null;
    final fullWidth =
        solutionCount * _solutionGridSizePixels +
        (solutionCount - 1) * _spacingPixels;
    if (!maxWidth.isFinite) return fullWidth;
    final columns =
        ((maxWidth + _spacingPixels) ~/
                (_solutionGridSizePixels + _spacingPixels))
            .clamp(1, solutionCount);
    return min(
      maxWidth,
      columns * _solutionGridSizePixels + (columns - 1) * _spacingPixels,
    );
  }

  Widget _buildSolutionGrid(Solution solution) => ConstrainedBox(
    constraints: const BoxConstraints(
      maxWidth: _solutionGridSizePixels,
      maxHeight: _solutionGridSizePixels,
    ),
    child: AspectRatio(
      aspectRatio: 1,
      child: PuzzleGridView(
        puzzle: puzzle,
        placements: {
          for (final MapEntry(key: characterId, value: position)
              in solution.positionsByCharacterId.entries)
            position: ?puzzle.characters.firstWhereOrNull(
              (character) => character.id == characterId,
            ),
        },
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    const dialogInsetPadding = EdgeInsets.symmetric(
      horizontal: 40,
      vertical: 24,
    );
    const dialogContentPadding = EdgeInsets.fromLTRB(24, 16, 24, 24);
    final dialogHorizontalChromePixels =
        dialogInsetPadding.horizontal + dialogContentPadding.horizontal;
    final solutions = report.result.solutions;
    final uniqueSolution = report.result.status == SolverStatus.unique
        ? solutions.singleOrNull
        : null;
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxContentWidth = constraints.maxWidth.isFinite
            ? max(0.0, constraints.maxWidth - dialogHorizontalChromePixels)
            : double.infinity;
        return AlertDialog(
          insetPadding: dialogInsetPadding,
          contentPadding: dialogContentPadding,
          title: Row(
            spacing: _spacingPixels,
            children: [
              Expanded(child: Text(formatSolverStatus(report.result.status))),
              if (uniqueSolution != null)
                TextButton.icon(
                  onPressed: () => _replaySolverSteps(context),
                  icon: const Icon(Icons.route_rounded),
                  label: const Text('Lösungsweg'),
                ),
            ],
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: _fittedContentWidth(maxContentWidth, solutions.length),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: _spacingPixels,
                children: [
                  if (uniqueSolution != null)
                    ?_buildMurdererSubtitle(context, uniqueSolution),
                  Wrap(
                    spacing: _spacingPixels,
                    runSpacing: _spacingPixels,
                    children: [
                      for (final solution in solutions)
                        _buildSolutionGrid(solution),
                    ],
                  ),
                  if (uniqueSolution != null)
                    _buildUniqueSolutionSummary(context),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Schließen'),
            ),
            FilledButton(
              onPressed: () => _save(context),
              child: const Text('Speichern'),
            ),
          ],
        );
      },
    );
  }
}
