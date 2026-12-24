part of 'play_tool.dart';

final class PlayPersonTool extends PlayTool {
  const PlayPersonTool(this.personId);

  final int personId;

  @override
  bool operator ==(Object other) =>
      other is PlayPersonTool && other.personId == personId;

  @override
  int get hashCode => personId.hashCode;
}
