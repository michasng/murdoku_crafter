import '../../domain/index.dart';
import '../../solver/condition_reference.dart';

final class Deduction {
  const Deduction({
    required this.excludedCellsByCharacterId,
    required this.title,
    required this.subtitle,
    required this.readCharacterIds,
    this.sourceConditions = const {},
  });

  final Map<int, Set<CellPosition>> excludedCellsByCharacterId;

  final List<TextSegment> title;

  final List<TextSegment> subtitle;

  final Set<int> readCharacterIds;

  final Set<ConditionReference> sourceConditions;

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
