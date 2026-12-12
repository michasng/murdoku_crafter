import 'package:collection/collection.dart';

import 'cell_position.dart';
import 'room_definition.dart';

/// One connected patch of cells (orthogonal adjacency) sharing a room
/// definition.
final class Room {
  /// Creates a room.
  const Room({
    required this.definition,
    required this.cells,
    required this.label,
    required this.labelCells,
  });

  /// The room definition painted on every cell of this room.
  final RoomDefinition definition;

  /// The cells of this room.
  final Set<CellPosition> cells;

  /// The name shown on the map, with an ordinal when the room definition forms
  /// several rooms, e.g. "Schlafzimmer 2".
  final String label;

  /// The cells, from left to right, that [label] is centered under: the widest
  /// connected run of the lowest row (the leftmost one on a tie).
  final List<CellPosition> labelCells;

  @override
  bool operator ==(Object other) =>
      other is Room &&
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
