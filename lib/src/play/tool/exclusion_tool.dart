part of 'play_tool.dart';

final class ExclusionTool extends PlayTool {
  const ExclusionTool();

  @override
  bool operator ==(Object other) => other is ExclusionTool;

  @override
  int get hashCode => (ExclusionTool).hashCode;
}
