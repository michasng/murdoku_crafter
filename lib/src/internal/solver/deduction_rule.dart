import '../../domain/index.dart';
import 'deduction.dart';
import 'solver_context.dart';

abstract interface class DeductionRule {
  int get difficultyWeight;

  // Each deduction must exclude a cell that is still an option, so progress
  // is real.
  List<Deduction> deduce(SolverContext context, CharacterOptions options);
}
