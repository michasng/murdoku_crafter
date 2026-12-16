import '../../domain/index.dart';

Map<int, Set<CellPosition>> freezeCellSetsByCharacterId(
  Map<int, Set<CellPosition>> cellsByCharacterId,
) => Map.unmodifiable({
  for (final MapEntry(key: characterId, value: cells)
      in cellsByCharacterId.entries)
    characterId: Set<CellPosition>.unmodifiable(cells),
});
