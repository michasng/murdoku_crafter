part of 'play_tool.dart';

/// Removes placements and manual exclusion marks.
final class PlayEraserTool extends PlayTool {
  /// Creates the eraser.
  const PlayEraserTool();

  @override
  bool operator ==(Object other) => other is PlayEraserTool;

  @override
  int get hashCode => (PlayEraserTool).hashCode;
}
