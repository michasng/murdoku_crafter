import '../solver/index.dart';

final class VerificationReport {
  const VerificationReport({
    required this.result,
    required this.differsFromDraft,
  });

  final SolverResult result;

  final bool differsFromDraft;
}
