import '../../solver/solver_step.dart';

/// A hypothesis that led to a contradiction: the steps it relied on and the
/// character left without a cell.
typedef Refutation = ({Set<SolverStep> premises, int stuckCharacterId});
