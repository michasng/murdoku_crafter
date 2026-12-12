import 'cardinal_direction.dart';
import 'cell_offset.dart';
import 'cell_position.dart';
import 'object_variant.dart';

/// The cell positions occupied by each part of [variant] when its anchor
/// sits at [anchor] facing [orientation], ordered by zero-based part index.
List<CellPosition> objectFootprintPositions(
  ObjectVariant variant,
  CellPosition anchor,
  CardinalDirection orientation,
) => [
  for (final offset in variant.footprint)
    _offsetPosition(anchor, offset.rotated(orientation)),
];

CellPosition _offsetPosition(CellPosition anchor, CellOffset offset) =>
    CellPosition(
      column: anchor.column + offset.columnDelta,
      row: anchor.row + offset.rowDelta,
    );
