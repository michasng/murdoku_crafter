import 'package:collection/collection.dart';

import '../domain/index.dart';
import 'solver_phase.dart';

final class SolverProgress {
  const SolverProgress({
    required this.phase,
    required this.positionsByPersonId,
    this.placedPersonCount,
    this.totalPersonCount,
    this.deducedOptionsByPersonId,
  });

  static const _optionsEquality = MapEquality<int, Set<CellPosition>>(
    values: SetEquality<CellPosition>(),
  );

  final SolverPhase phase;

  final Map<int, CellPosition> positionsByPersonId;

  final int? placedPersonCount;

  final int? totalPersonCount;

  final Map<int, Set<CellPosition>>? deducedOptionsByPersonId;

  @override
  bool operator ==(Object other) =>
      other is SolverProgress &&
      other.phase == phase &&
      const MapEquality<int, CellPosition>().equals(
        other.positionsByPersonId,
        positionsByPersonId,
      ) &&
      other.placedPersonCount == placedPersonCount &&
      other.totalPersonCount == totalPersonCount &&
      _optionsEquality.equals(
        other.deducedOptionsByPersonId,
        deducedOptionsByPersonId,
      );

  @override
  int get hashCode => Object.hash(
    phase,
    const MapEquality<int, CellPosition>().hash(positionsByPersonId),
    placedPersonCount,
    totalPersonCount,
    _optionsEquality.hash(deducedOptionsByPersonId),
  );
}
