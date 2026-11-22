import 'solver_status.dart';

/// The German summary of [status], e.g. "Eindeutig lösbar".
String formatSolverStatus(SolverStatus status) => switch (status) {
  SolverStatus.unique => 'Eindeutig lösbar',
  SolverStatus.multiple => 'Mehrere Lösungen',
  SolverStatus.none => 'Keine Lösung',
};
