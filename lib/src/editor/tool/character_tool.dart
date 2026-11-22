part of 'editor_tool.dart';

/// Places the character with [characterId] as a draft placement, moving it
/// from any other cell.
final class CharacterTool extends EditorTool {
  /// Creates the tool placing the character with [characterId].
  const CharacterTool(this.characterId);

  /// The ID of the character placed.
  final int characterId;

  @override
  bool operator ==(Object other) =>
      other is CharacterTool && other.characterId == characterId;

  @override
  int get hashCode => characterId.hashCode;
}
