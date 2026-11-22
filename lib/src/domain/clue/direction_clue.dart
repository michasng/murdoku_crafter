part of 'clue.dart';

/// Strictly in [direction] of another character ("Richtung").
final class DirectionClue extends Clue {
  /// Creates a direction clue.
  const DirectionClue({
    required this.direction,
    required this.characterId,
    required this.isOnlyPerson,
  });

  /// The direction from the referenced character.
  final CardinalDirection direction;

  /// The ID of the referenced character.
  final int characterId;

  @override
  final bool isOnlyPerson;

  @override
  bool operator ==(Object other) =>
      other is DirectionClue &&
      other.direction == direction &&
      other.characterId == characterId &&
      other.isOnlyPerson == isOnlyPerson;

  @override
  int get hashCode =>
      Object.hash(DirectionClue, direction, characterId, isOnlyPerson);
}
