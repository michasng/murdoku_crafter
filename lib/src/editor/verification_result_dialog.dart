import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../map/index.dart';
import '../solver/index.dart';
import '../visualization/index.dart';
import 'verification_report.dart';

const _solutionMapSizePixels = 320.0;
const _spacingPixels = 12.0;
const _summaryRunSpacingPixels = 4.0;

class VerificationResultDialog extends StatelessWidget {
  const VerificationResultDialog({
    super.key,
    required this.puzzle,
    required this.report,
    required this.createReplayController,
    required this.onSave,
  });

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
      runSpacing: _summaryRunSpacingPixels,
      children: [
        Text(formatAssumptionsRequired(report.result.assumptionsRequired)),
        if (difficulty != null) Text('Schwierigkeit: $difficulty'),
      ],
    );
  }

  double? _contentWidth(int solutionCount) {
    if (solutionCount == 0) return null;
    return solutionCount * _solutionMapSizePixels +
        (solutionCount - 1) * _spacingPixels;
  }

  Widget _buildSolutionMap(Solution solution) => ConstrainedBox(
    constraints: const BoxConstraints(
      maxWidth: _solutionMapSizePixels,
      maxHeight: _solutionMapSizePixels,
    ),
    child: AspectRatio(
      aspectRatio: 1,
      child: MapView(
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
    final solutions = report.result.solutions;
    final uniqueSolution = report.result.status == SolverStatus.unique
        ? solutions.singleOrNull
        : null;
    return AlertDialog(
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
          width: _contentWidth(solutions.length),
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
                  for (final solution in solutions) _buildSolutionMap(solution),
                ],
              ),
              if (uniqueSolution != null) _buildUniqueSolutionSummary(context),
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
  }
}
