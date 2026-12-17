import 'package:collection/collection.dart';

import 'cell_position.dart';
import 'room_definition.dart';

final class Room {
  const Room({
    required this.id,
    required this.definition,
    required this.cells,
    required this.label,
    required this.labelCells,
  });

  final int id;

  final RoomDefinition definition;

  final Set<CellPosition> cells;

  final String label;

  final List<CellPosition> labelCells;

  @override
  bool operator ==(Object other) =>
      other is Room &&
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
