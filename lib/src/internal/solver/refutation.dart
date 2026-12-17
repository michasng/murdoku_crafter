import '../../solver/condition_reference.dart';
import '../../solver/solver_step.dart';

typedef Refutation = ({
  Set<SolverStep> premises,
  Set<ConditionReference> sourceConditions,
  int stuckCharacterId,
});
