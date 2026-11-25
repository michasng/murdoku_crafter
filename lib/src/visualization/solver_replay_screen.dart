import 'package:material_ui/material_ui.dart';

import '../internal/segments_text.dart';
import '../map/index.dart';
import '../solver/index.dart';
import 'solver_replay_controller.dart';

const _paddingPixels = 16.0;

/// Shows a puzzle's map after the solver step picked from the list of all
/// of the solver's steps.
class SolverReplayScreen extends StatelessWidget {
  /// Creates the replay driven by [controller].
  const SolverReplayScreen({super.key, required this.controller});

  /// Holds the solver's steps and the one selected.
  final SolverReplayController controller;

  Widget _buildStepList() => ListView.builder(
    itemCount: controller.result.steps.length,
    itemBuilder: (context, index) {
      final step = controller.result.steps[index];
      return ListTile(
        selected: index == controller.selectedIndex,
        title: SegmentsText(step.title),
        subtitle: SegmentsText(step.subtitle),
        trailing: Text('+${step.difficultyWeight}'),
        onTap: () => controller.selectStep(index),
      );
    },
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Lösungsweg')),
    body: Padding(
      padding: const EdgeInsets.all(_paddingPixels),
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => Column(
          crossAxisAlignment: .stretch,
          spacing: _paddingPixels,
          children: [
            Text(
              'Ergebnis: ${formatSolverStatus(controller.result.status)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (controller.result.difficulty case final difficulty?)
              Text(
                'Schwierigkeit: $difficulty',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            Expanded(
              child: MapView(
                puzzle: controller.puzzle,
                placements: controller.placements,
                candidateMarks: controller.candidateMarks,
                blockedCells: controller.blockedCells,
                exclusionMarks: controller.exclusionMarks,
                highlightedCells: controller.highlightedCells,
              ),
            ),
            Expanded(child: _buildStepList()),
          ],
        ),
      ),
    ),
  );
}
