import 'package:collection/collection.dart';

import '../domain/index.dart';
import 'solver_phase.dart';

final class SolverProgress {
  const SolverProgress({
    required this.phase,
    required this.positionsByCharacterId,
    this.placedPersonCount,
    this.totalPersonCount,
    this.deducedOptionsByCharacterId,
  });

  static const _optionsEquality = MapEquality<int, Set<CellPosition>>(
    values: SetEquality<CellPosition>(),
  );

  final SolverPhase phase;

  final Map<int, CellPosition> positionsByCharacterId;

  final int? placedPersonCount;

  final int? totalPersonCount;

  final Map<int, Set<CellPosition>>? deducedOptionsByCharacterId;

  @override
  bool operator ==(Object other) =>
      other is SolverProgress &&
      other.phase == phase &&
      const MapEquality<int, CellPosition>().equals(
        other.positionsByCharacterId,
        positionsByCharacterId,
      ) &&
      other.placedPersonCount == placedPersonCount &&
      other.totalPersonCount == totalPersonCount &&
      _optionsEquality.equals(
        other.deducedOptionsByCharacterId,
        deducedOptionsByCharacterId,
      );

  @override
  int get hashCode => Object.hash(
    phase,
    const MapEquality<int, CellPosition>().hash(positionsByCharacterId),
    placedPersonCount,
    totalPersonCount,
    _optionsEquality.hash(deducedOptionsByCharacterId),
  );
}
