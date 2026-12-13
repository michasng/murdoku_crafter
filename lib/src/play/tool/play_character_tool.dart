part of 'play_tool.dart';

final class PlayCharacterTool extends PlayTool {
  const PlayCharacterTool(this.characterId);

  final int characterId;

  @override
  bool operator ==(Object other) =>
      other is PlayCharacterTool && other.characterId == characterId;

  @override
  int get hashCode => characterId.hashCode;
}
