import '../domain/index.dart';
import '../solver/index.dart';
import 'solver_replay_controller.dart';

typedef CreateSolverReplayController = SolverReplayController Function(
  Puzzle puzzle,
  SolverResult result,
);
