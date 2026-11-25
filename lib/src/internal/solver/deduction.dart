import '../../domain/index.dart';

/// Cells a rule rules out for one character.
final class Deduction {
  /// Creates a deduction ruling out [excludedCells] for the character with
  /// [characterId], titled and explained by [title] and [subtitle].
  const Deduction({
    required this.characterId,
    required this.excludedCells,
    required this.title,
    required this.subtitle,
    required this.readCharacterIds,
  });

  /// The ID of the character whose options shrink.
  final int characterId;

  /// The cells the character cannot be on.
  final Set<CellPosition> excludedCells;

  /// What the deduction found out, with bold person names.
  final List<TextSegment> title;

  /// A brief explanation of the deduction, with bold person names.
  final List<TextSegment> subtitle;

  /// The IDs of the characters whose options the rule read, besides the
  /// affected one.
  final Set<int> readCharacterIds;
}
