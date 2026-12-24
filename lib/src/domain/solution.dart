import 'package:collection/collection.dart';

import 'cell_position.dart';

final class Solution {
  const Solution(this.positionsByPersonId);

  final Map<int, CellPosition> positionsByPersonId;

  @override
  bool operator ==(Object other) =>
      other is Solution &&
      const MapEquality<int, CellPosition>().equals(
        other.positionsByPersonId,
        positionsByPersonId,
      );

  @override
  int get hashCode =>
      const MapEquality<int, CellPosition>().hash(positionsByPersonId);
}
