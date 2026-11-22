part of 'play_tool.dart';

/// Toggles manual exclusion marks.
final class ExclusionTool extends PlayTool {
  /// Creates the exclusion tool.
  const ExclusionTool();

  @override
  bool operator ==(Object other) => other is ExclusionTool;

  @override
  int get hashCode => (ExclusionTool).hashCode;
}
