import 'solver_phase.dart';

String formatSolverPhase(SolverPhase phase) => switch (phase) {
  SolverPhase.searching => 'Suche nach Lösungen…',
  SolverPhase.buildingSolutionPath => 'Erstelle Lösungsweg…',
};
