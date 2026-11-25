import '../../domain/index.dart';

/// Cells a rule rules out for one character.
final class Deduction {
  /// Creates a deduction ruling out [excludedCells] for the character with
  /// [characterId], explained by the German [description].
  const Deduction({
    required this.characterId,
    required this.excludedCells,
    required this.description,
    required this.readCharacterIds,
  });

  /// The ID of the character whose options shrink.
  final int characterId;

  /// The cells the character cannot be on.
  final Set<CellPosition> excludedCells;

  /// The German explanation, e.g. "Anton: nur Feld (3,4) möglich".
  final String description;

  /// The IDs of the characters whose options the rule read, besides the
  /// affected one.
  final Set<int> readCharacterIds;
}
