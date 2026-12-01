import 'cardinal_direction.dart';
import 'cell_offset.dart';
import 'cell_position.dart';
import 'object_type.dart';

/// The cell positions occupied by each part of [objectType] when its anchor
/// sits at [anchor] facing [orientation], ordered by zero-based part index.
List<CellPosition> objectFootprintPositions(
  ObjectType objectType,
  CellPosition anchor,
  CardinalDirection orientation,
) => [
  for (final offset in objectType.footprint)
    _offsetPosition(anchor, offset.rotated(orientation)),
];

CellPosition _offsetPosition(CellPosition anchor, CellOffset offset) =>
    CellPosition(
      column: anchor.column + offset.columnDelta,
      row: anchor.row + offset.rowDelta,
    );
