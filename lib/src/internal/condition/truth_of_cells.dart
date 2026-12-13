import '../../domain/cell_position.dart';
import '../../domain/condition/truth.dart';

Truth truthOfCells(
  Set<CellPosition> candidates,
  bool Function(CellPosition candidate) holds,
) {
  if (candidates.isEmpty) return Truth.no;
  if (candidates.every(holds)) return Truth.yes;
  return candidates.any(holds) ? Truth.unknown : Truth.no;
}
