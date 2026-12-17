import '../../domain/index.dart';
import '../../solver/condition_reference.dart';
import 'deduction.dart';

typedef DeductionText = ({List<TextSegment> title, List<TextSegment> subtitle});

List<Deduction> buildDeductions(
  CharacterOptions options,
  Map<int, Set<CellPosition>> excludedCellsByCharacterId,
  Map<int, Set<int>> readCharacterIdsByCharacterId,
  Map<int, DeductionText> textsByCharacterId, {
  Map<int, Set<ConditionReference>> sourceConditionsByCharacterId = const {},
}) => [
  for (final MapEntry(key: characterId, value: excludedCells)
      in excludedCellsByCharacterId.entries)
    if (options[characterId] case final cells?)
      if (textsByCharacterId[characterId] case final text?)
        if (cells.intersection(excludedCells) case final ruledOutCells
            when ruledOutCells.isNotEmpty)
          Deduction(
            excludedCellsByCharacterId: {characterId: ruledOutCells},
            title: text.title,
            subtitle: text.subtitle,
            readCharacterIds: readCharacterIdsByCharacterId[characterId] ?? {},
            sourceConditions:
                sourceConditionsByCharacterId[characterId] ?? const {},
          ),
];
