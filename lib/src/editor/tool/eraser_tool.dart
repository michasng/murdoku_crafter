part of 'editor_tool.dart';

/// Removes the top layer of a cell: draft character, then object, then room.
final class EraserTool extends EditorTool {
  /// Creates the eraser.
  const EraserTool();

  @override
  bool operator ==(Object other) => other is EraserTool;

  @override
  int get hashCode => (EraserTool).hashCode;
}
