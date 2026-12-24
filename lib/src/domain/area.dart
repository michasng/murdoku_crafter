import 'package:collection/collection.dart';

import 'area_definition.dart';
import 'cell_position.dart';

final class Area {
  const Area({
    required this.id,
    required this.definition,
    required this.cells,
    required this.label,
    required this.labelCells,
  });

  final int id;

  final AreaDefinition definition;

  final Set<CellPosition> cells;

  final String label;

  final List<CellPosition> labelCells;

  @override
  bool operator ==(Object other) =>
      other is Area &&
      other.id == id &&
      other.definition == definition &&
      const SetEquality<CellPosition>().equals(other.cells, cells) &&
      other.label == label &&
      const ListEquality<CellPosition>().equals(other.labelCells, labelCells);

  @override
  int get hashCode => Object.hash(
    id,
    definition,
    Object.hashAllUnordered(cells),
    label,
    Object.hashAll(labelCells),
  );
}
