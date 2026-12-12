import '../../domain/index.dart';

part 'room_tool.dart';
part 'character_tool.dart';
part 'eraser_tool.dart';
part 'object_tool.dart';

/// What tapping or dragging over a cell does in the puzzle editor.
sealed class EditorTool {
  const EditorTool();
}
