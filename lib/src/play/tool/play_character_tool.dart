part of 'play_tool.dart';

/// Toggles candidate marks of the character with [characterId] on tap and
/// places it on hold.
final class PlayCharacterTool extends PlayTool {
  /// Creates the tool for the character with [characterId].
  const PlayCharacterTool(this.characterId);

  /// The ID of the character marked or placed.
  final int characterId;

  @override
  bool operator ==(Object other) =>
      other is PlayCharacterTool && other.characterId == characterId;

  @override
  int get hashCode => characterId.hashCode;
}
