import '../../domain/index.dart';
import 'deduction.dart';
import 'solver_context.dart';

/// A rule that rules out cells for characters given everyone's options.
abstract interface class DeductionRule {
  /// The German name shown in solver steps.
  String get name;

  /// How much one step of this rule adds to a puzzle's difficulty.
  int get difficultyWeight;

  /// The cells this rule rules out given [options]; each deduction must
  /// exclude at least one cell that is still an option.
  List<Deduction> deduce(SolverContext context, CharacterOptions options);
}
