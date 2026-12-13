import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/solver/deduction.dart';
import 'package:murdoku_crafter/src/internal/solver/deduction_rule.dart';
import 'package:murdoku_crafter/src/internal/solver/solver_context.dart';

/// A hand-written [DeductionRule] that produces deductions from a callback.
final class DeductionRuleFake implements DeductionRule {
  /// Creates a fake rule with [onDeduce] and optional [difficultyWeight].
  const DeductionRuleFake(this.onDeduce, {this.difficultyWeight = 1});

  /// Produces the deductions for the current options.
  final List<Deduction> Function(
    SolverContext context,
    CharacterOptions options,
  )
  onDeduce;

  @override
  final int difficultyWeight;

  @override
  List<Deduction> deduce(SolverContext context, CharacterOptions options) =>
      onDeduce(context, options);
}
