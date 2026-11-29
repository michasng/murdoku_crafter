part of 'play_tap_effect.dart';

/// Removes the candidate mark of the character with [characterId].
final class RemoveCandidateMark extends PlayTapEffect {
  /// Creates the effect for the character with [characterId].
  const RemoveCandidateMark(this.characterId);

  /// The ID of the character whose candidate mark is removed.
  final int characterId;

  @override
  bool operator ==(Object other) =>
      other is RemoveCandidateMark && other.characterId == characterId;

  @override
  int get hashCode => characterId.hashCode;
}
