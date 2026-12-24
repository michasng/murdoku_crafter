import '../../domain/index.dart';
import '../../solver/condition_reference.dart';

final class Deduction {
  const Deduction({
    required this.excludedCellsByPersonId,
    required this.title,
    required this.subtitle,
    required this.readPersonIds,
    this.sourceConditions = const {},
  });

  final Map<int, Set<CellPosition>> excludedCellsByPersonId;

  final List<TextSegment> title;

  final List<TextSegment> subtitle;

  final Set<int> readPersonIds;

  final Set<ConditionReference> sourceConditions;

  Map<int, Set<CellPosition>> effectiveExclusions(PersonOptions options) => {
    for (final MapEntry(key: personId, value: excludedCells)
        in excludedCellsByPersonId.entries)
      if ((options[personId] ?? const <CellPosition>{}).intersection(
            excludedCells,
          )
          case final effective when effective.isNotEmpty)
        personId: effective,
  };
}
