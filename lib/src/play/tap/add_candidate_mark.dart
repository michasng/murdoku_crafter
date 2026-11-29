part of 'play_tap_effect.dart';

/// Adds the candidate mark of the character with [characterId].
final class AddCandidateMark extends PlayTapEffect {
  /// Creates the effect for the character with [characterId].
  const AddCandidateMark(this.characterId);

  /// The ID of the character whose candidate mark is added.
  final int characterId;

  @override
  bool operator ==(Object other) =>
      other is AddCandidateMark && other.characterId == characterId;

  @override
  int get hashCode => characterId.hashCode;
}
