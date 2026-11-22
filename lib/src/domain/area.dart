import 'package:collection/collection.dart';

import 'area_definition.dart';
import 'cell_position.dart';

/// One connected patch of cells (orthogonal adjacency) sharing an area
/// definition.
final class Area {
  /// Creates an area.
  const Area({
    required this.definition,
    required this.cells,
    required this.label,
    required this.labelCells,
  });

  /// The area definition painted on every cell of this area.
  final AreaDefinition definition;

  /// The cells of this area.
  final Set<CellPosition> cells;

  /// The name shown on the map, with an ordinal when the area definition forms
  /// several areas, e.g. "Schlafzimmer 2".
  final String label;

  /// The cells, from left to right, that [label] is centered under: the widest
  /// connected run of the lowest row (the leftmost one on a tie).
  final List<CellPosition> labelCells;

  @override
  bool operator ==(Object other) =>
      other is Area &&
      other.definition == definition &&
      const SetEquality<CellPosition>().equals(other.cells, cells) &&
      other.label == label &&
      const ListEquality<CellPosition>().equals(other.labelCells, labelCells);

  @override
  int get hashCode => Object.hash(
    definition,
    Object.hashAllUnordered(cells),
    label,
    Object.hashAll(labelCells),
  );
}
