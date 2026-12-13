import 'solver_status.dart';

String formatSolverStatus(SolverStatus status) => switch (status) {
  SolverStatus.unique => 'Eindeutig lösbar',
  SolverStatus.multiple => 'Mehrere Lösungen',
  SolverStatus.none => 'Keine Lösung',
};
