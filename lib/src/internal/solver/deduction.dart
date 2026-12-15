import '../../domain/index.dart';

final class Deduction {
  const Deduction({
    required this.excludedCellsByCharacterId,
    required this.title,
    required this.subtitle,
    required this.readCharacterIds,
  });

  final Map<int, Set<CellPosition>> excludedCellsByCharacterId;

  final List<TextSegment> title;

  final List<TextSegment> subtitle;

  final Set<int> readCharacterIds;

  Map<int, Set<CellPosition>> effectiveExclusions(CharacterOptions options) => {
    for (final MapEntry(key: characterId, value: excludedCells)
        in excludedCellsByCharacterId.entries)
      if ((options[characterId] ?? const <CellPosition>{}).intersection(
            excludedCells,
          )
          case final effective when effective.isNotEmpty)
        characterId: effective,
  };
}
