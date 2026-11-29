import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

import '../connected_textures/index.dart';
import '../domain/index.dart';
import '../map/index.dart';
import '../solver/index.dart';
import '../visualization/index.dart';
import 'verification_report.dart';

const _solutionMapSizePixels = 320.0;
const _spacingPixels = 12.0;

/// Shows whether a puzzle has exactly one, several or no solution, with the
/// solutions found; opens the replay of the solver's steps.
class VerificationResultDialog extends StatelessWidget {
  /// Creates the dialog showing [report] about [puzzle] that replays the
  /// solver's steps with controllers from [createReplayController].
  const VerificationResultDialog({
    super.key,
    required this.puzzle,
    required this.report,
    required this.createReplayController,
    required this.onSave,
  });

  /// The verified puzzle.
  final Puzzle puzzle;

  /// The outcome of the verification.
  final VerificationReport report;

  /// Creates the controller for replaying the solver's steps.
  final CreateSolverReplayController createReplayController;

  /// Saves the puzzle with its verification status.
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

  List<Widget> _buildUniqueSolutionNotes(Solution solution) {
    final murderer = findMurderer(puzzle, solution);
    return [
      if (murderer != null)
        Text('Der Mörder ist ${formatCharacterName(murderer)}.'),
      if (report.differsFromDraft)
        const Text('Die Lösung weicht von deinen Platzierungen ab.'),
    ];
  }

  Widget _buildSolutionMap(Solution solution) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox.square(
        dimension: _solutionMapSizePixels,
        child: MapView(
          puzzle: puzzle,
          objectTexture: const ConnectedObjectTexture(),
          placements: {
            for (final MapEntry(key: characterId, value: position)
                in solution.positionsByCharacterId.entries)
              position: ?puzzle.characters.firstWhereOrNull(
                (character) => character.id == characterId,
              ),
          },
        ),
      ),
    ],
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
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: _spacingPixels,
            children: [
              if (uniqueSolution != null)
                ..._buildUniqueSolutionNotes(uniqueSolution),
              Wrap(
                spacing: _spacingPixels,
                runSpacing: _spacingPixels,
                children: [
                  for (final solution in solutions) _buildSolutionMap(solution),
                ],
              ),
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
