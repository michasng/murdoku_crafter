import '../../domain/index.dart';
import 'deduction.dart';

/// The title and subtitle explaining a deduction.
typedef DeductionText = ({List<TextSegment> title, List<TextSegment> subtitle});

/// One deduction per character in [excludedCellsByCharacterId] that rules
/// out at least one of the character's [options], explained by the
/// character's entry in [textsByCharacterId].
List<Deduction> buildDeductions(
  CharacterOptions options,
  Map<int, Set<CellPosition>> excludedCellsByCharacterId,
  Map<int, Set<int>> readCharacterIdsByCharacterId,
  Map<int, DeductionText> textsByCharacterId,
) => [
  for (final MapEntry(key: characterId, value: excludedCells)
      in excludedCellsByCharacterId.entries)
    if (options[characterId] case final cells?)
      if (textsByCharacterId[characterId] case final text?)
        if (cells.intersection(excludedCells) case final ruledOutCells
            when ruledOutCells.isNotEmpty)
          Deduction(
            characterId: characterId,
            excludedCells: ruledOutCells,
            title: text.title,
            subtitle: text.subtitle,
            readCharacterIds: readCharacterIdsByCharacterId[characterId] ?? {},
          ),
];
