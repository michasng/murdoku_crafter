part of 'editor_tool.dart';

final class EraserTool extends EditorTool {
  const EraserTool();

  @override
  bool operator ==(Object other) => other is EraserTool;

  @override
  int get hashCode => (EraserTool).hashCode;
}
