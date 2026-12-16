import 'package:collection/collection.dart';

import '../domain/index.dart';
import 'solver_phase.dart';

final class SolverProgress {
  const SolverProgress({
    required this.phase,
    required this.positionsByCharacterId,
    this.placedPersonCount,
    this.totalPersonCount,
  });

  final SolverPhase phase;

  final Map<int, CellPosition> positionsByCharacterId;

  final int? placedPersonCount;

  final int? totalPersonCount;

  @override
  bool operator ==(Object other) =>
      other is SolverProgress &&
      other.phase == phase &&
      const MapEquality<int, CellPosition>().equals(
        other.positionsByCharacterId,
        positionsByCharacterId,
      ) &&
      other.placedPersonCount == placedPersonCount &&
      other.totalPersonCount == totalPersonCount;

  @override
  int get hashCode => Object.hash(
    phase,
    const MapEquality<int, CellPosition>().hash(positionsByCharacterId),
    placedPersonCount,
    totalPersonCount,
  );
}
