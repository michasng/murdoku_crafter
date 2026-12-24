import '../../domain/index.dart';
import '../../solver/condition_reference.dart';
import 'deduction.dart';

typedef DeductionText = ({List<TextSegment> title, List<TextSegment> subtitle});

List<Deduction> buildDeductions(
  PersonOptions options,
  Map<int, Set<CellPosition>> excludedCellsByPersonId,
  Map<int, Set<int>> readPersonIdsByPersonId,
  Map<int, DeductionText> textsByPersonId, {
  Map<int, Set<ConditionReference>> sourceConditionsByPersonId = const {},
}) => [
  for (final MapEntry(key: personId, value: excludedCells)
      in excludedCellsByPersonId.entries)
    if (options[personId] case final cells?)
      if (textsByPersonId[personId] case final text?)
        if (cells.intersection(excludedCells) case final ruledOutCells
            when ruledOutCells.isNotEmpty)
          Deduction(
            excludedCellsByPersonId: {personId: ruledOutCells},
            title: text.title,
            subtitle: text.subtitle,
            readPersonIds: readPersonIdsByPersonId[personId] ?? {},
            sourceConditions: sourceConditionsByPersonId[personId] ?? const {},
          ),
];
