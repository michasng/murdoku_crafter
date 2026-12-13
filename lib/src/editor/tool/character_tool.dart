part of 'editor_tool.dart';

final class CharacterTool extends EditorTool {
  const CharacterTool(this.characterId);

  final int characterId;

  @override
  bool operator ==(Object other) =>
      other is CharacterTool && other.characterId == characterId;

  @override
  int get hashCode => characterId.hashCode;
}
