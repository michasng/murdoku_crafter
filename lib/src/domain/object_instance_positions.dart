import 'cardinal_direction.dart';
import 'cell_position.dart';
import 'object_footprint_positions.dart';
import 'object_type.dart';
import 'object_variant.dart';
import 'puzzle.dart';

/// All cell positions on [puzzle] belonging to the same object instance as
/// the object at [position]; empty when [position] holds no object.
///
/// Tolerates missing or mismatched partner cells so incomplete multi-cell
/// objects in hand-edited puzzles resolve to their intact parts only.
Set<CellPosition> objectInstancePositions(
  Puzzle puzzle,
  CellPosition position,
) {
  final cell = puzzle.cellAt(position);
  final objectType = cell.objectType;
  if (objectType == null) return const {};
  final variant = cell.resolvedObjectVariant;
  if (variant == null || !variant.isMultiCell) return {position};
  final orientation = cell.objectOrientation;
  final partIndex = cell.objectPartIndex;
  if (orientation == null ||
      partIndex == null ||
      partIndex < 0 ||
      partIndex >= variant.footprint.length) {
    return {position};
  }
  final partOffset = variant.footprint[partIndex].rotated(orientation);
  final anchor = CellPosition(
    column: position.column - partOffset.columnDelta,
    row: position.row - partOffset.rowDelta,
  );
  final footprint = objectFootprintPositions(variant, anchor, orientation);
  return {
    for (final (index, candidatePosition) in footprint.indexed)
      if (_matchesInstancePart(
        puzzle,
        candidatePosition,
        areaDefinitionId: cell.areaDefinitionId,
        objectType: objectType,
        variant: variant,
        orientation: orientation,
        partIndex: index,
      ))
        candidatePosition,
  };
}

bool _matchesInstancePart(
  Puzzle puzzle,
  CellPosition position, {
  required int? areaDefinitionId,
  required ObjectType objectType,
  required ObjectVariant variant,
  required CardinalDirection orientation,
  required int partIndex,
}) {
  if (position.column < 0 ||
      position.column >= puzzle.columnCount ||
      position.row < 0 ||
      position.row >= puzzle.rowCount) {
    return false;
  }
  final candidate = puzzle.cellAt(position);
  return candidate.areaDefinitionId == areaDefinitionId &&
      candidate.objectType == objectType &&
      candidate.resolvedObjectVariant == variant &&
      candidate.objectOrientation == orientation &&
      candidate.objectPartIndex == partIndex;
}
