import '../domain/index.dart';
import '../solver/index.dart';
import 'solver_replay_controller.dart';

/// Creates the controller replaying [result]'s steps on [puzzle].
typedef CreateSolverReplayController = SolverReplayController Function(
  Puzzle puzzle,
  SolverResult result,
);
