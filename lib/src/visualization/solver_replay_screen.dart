import 'package:material_ui/material_ui.dart';

import '../map/index.dart';
import '../solver/index.dart';
import 'replay_speed.dart';
import 'solver_replay_controller.dart';

const _paddingPixels = 16.0;

/// Replays a solver result's steps on a puzzle's map automatically, with the
/// replay speed as the only control.
class SolverReplayScreen extends StatefulWidget {
  /// Creates the replay driven by [controller], which it starts.
  const SolverReplayScreen({super.key, required this.controller});

  /// Replays the solver's steps.
  final SolverReplayController controller;

  @override
  State<SolverReplayScreen> createState() => _SolverReplayScreenState();
}

class _SolverReplayScreenState extends State<SolverReplayScreen> {
  SolverReplayController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _controller.play();
  }

  Widget _buildSpeedSelector() => SegmentedButton<ReplaySpeed>(
    segments: const [
      ButtonSegment(value: ReplaySpeed.slow, label: Text('Langsam')),
      ButtonSegment(value: ReplaySpeed.normal, label: Text('Normal')),
      ButtonSegment(value: ReplaySpeed.fast, label: Text('Schnell')),
    ],
    selected: {_controller.speed},
    onSelectionChanged: (speeds) => _controller.changeSpeed(speeds.single),
  );

  Widget _buildStepText(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final step = _controller.currentStep;
    return Column(
      crossAxisAlignment: .start,
      children: [
        if (step != null) ...[
          Text(
            'Schritt ${_controller.stepNumber} von ${_controller.stepCount} '
            '· ${step.ruleName}',
            style: textTheme.labelLarge,
          ),
          Text(step.description, style: textTheme.bodyLarge),
        ],
        if (_controller.isFinished)
          Text(
            'Ergebnis: ${formatSolverStatus(_controller.result.status)}',
            style: textTheme.titleMedium,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Lösungsweg')),
    body: Padding(
      padding: const EdgeInsets.all(_paddingPixels),
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => Column(
          crossAxisAlignment: .stretch,
          spacing: _paddingPixels,
          children: [
            _buildSpeedSelector(),
            _buildStepText(context),
            Expanded(
              child: MapView(
                puzzle: _controller.puzzle,
                placements: _controller.placements,
                exclusionMarks: _controller.exclusionMarks,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
