import 'package:collection/collection.dart';

import 'cell_position.dart';

final class Solution {
  const Solution(this.positionsByCharacterId);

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
