part of 'play_tap_effect.dart';

/// Removes the placement of the character with [characterId].
final class RemovePlacement extends PlayTapEffect {
  /// Creates the effect for the character with [characterId].
  const RemovePlacement(this.characterId);

  /// The ID of the character removed from its cell.
  final int characterId;

  @override
  bool operator ==(Object other) =>
      other is RemovePlacement && other.characterId == characterId;

  @override
  int get hashCode => characterId.hashCode;
}
