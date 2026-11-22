import 'package:collection/collection.dart';

import 'cell_position.dart';

/// The cell of every character such that all rules and clues hold.
final class Solution {
  /// Creates a solution from each character's cell.
  const Solution(this.positionsByCharacterId);

  /// The cell of each character, keyed by character ID.
  final Map<int, CellPosition> positionsByCharacterId;

  @override
  bool operator ==(Object other) =>
      other is Solution &&
      const MapEquality<int, CellPosition>().equals(
        other.positionsByCharacterId,
        positionsByCharacterId,
      );

  @override
  int get hashCode =>
      const MapEquality<int, CellPosition>().hash(positionsByCharacterId);
}
