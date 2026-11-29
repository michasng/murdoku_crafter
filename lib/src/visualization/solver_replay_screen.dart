import 'package:material_ui/material_ui.dart';

import '../connected_textures/index.dart';
import '../internal/segments_text.dart';
import '../layout/index.dart';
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

  Widget _buildMenu(
    BuildContext context,
    ScrollController? scrollController,
    Widget? header,
  ) {
    final steps = controller.result.steps;
    final difficulty = controller.result.difficulty;
    return ListView.builder(
      controller: scrollController,
      itemCount: steps.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Column(
            crossAxisAlignment: .start,
            children: [
              ?header,
              Padding(
                padding: const EdgeInsets.all(_paddingPixels),
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      'Ergebnis: '
                      '${formatSolverStatus(controller.result.status)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (difficulty != null)
                      Text(
                        'Schwierigkeit: $difficulty',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                  ],
                ),
              ),
            ],
          );
        }
        final stepIndex = index - 1;
        final step = steps[stepIndex];
        return ListTile(
          selected: stepIndex == controller.selectedIndex,
          title: SegmentsText(step.title),
          subtitle: SegmentsText(step.subtitle),
          trailing: Text('+${step.difficultyWeight}'),
          onTap: () => controller.selectStep(stepIndex),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Lösungsweg')),
    body: ListenableBuilder(
      listenable: controller,
      builder: (context, _) => ResponsiveMapLayout(
        map: Padding(
          padding: const EdgeInsets.all(_paddingPixels),
          child: MapView(
            puzzle: controller.puzzle,
            placements: controller.placements,
            candidateMarks: controller.candidateMarks,
            blockedCells: controller.blockedCells,
            exclusionMarks: controller.exclusionMarks,
            highlightedCells: controller.highlightedCells,
            objectTexture: const ConnectedObjectTexture(),
          ),
        ),
        menuBuilder: _buildMenu,
      ),
    ),
  );
}
