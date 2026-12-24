import '../../domain/index.dart';

Map<int, Set<CellPosition>> freezeCellSetsByPersonId(
  Map<int, Set<CellPosition>> cellsByPersonId,
) => Map.unmodifiable({
  for (final MapEntry(key: personId, value: cells) in cellsByPersonId.entries)
    personId: Set<CellPosition>.unmodifiable(cells),
});
