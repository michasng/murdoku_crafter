import '../solver/index.dart';

/// The outcome of verifying a puzzle in the editor.
final class VerificationReport {
  /// Creates a report of [result].
  const VerificationReport({
    required this.result,
    required this.differsFromDraft,
  });

  /// What the solver found.
  final SolverResult result;

  /// Whether the unique solution differs from the draft placements.
  final bool differsFromDraft;
}
