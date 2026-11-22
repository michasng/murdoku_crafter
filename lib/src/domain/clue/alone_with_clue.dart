part of 'clue.dart';

/// Alone in their area together with another character ("Allein mit").
final class AloneWithClue extends Clue {
  /// Creates an alone-with clue.
  const AloneWithClue({required this.characterId});

  /// The ID of the only other character in the area.
  final int characterId;

  @override
  bool get isOnlyPerson => true;

  @override
  bool operator ==(Object other) =>
      other is AloneWithClue && other.characterId == characterId;

  @override
  int get hashCode => Object.hash(AloneWithClue, characterId);
}
