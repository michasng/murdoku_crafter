import '../../domain/index.dart';

final class Deduction {
  const Deduction({
    required this.characterId,
    required this.excludedCells,
    required this.title,
    required this.subtitle,
    required this.readCharacterIds,
  });

  final int characterId;

  final Set<CellPosition> excludedCells;

  final List<TextSegment> title;

  final List<TextSegment> subtitle;

  final Set<int> readCharacterIds;
}
