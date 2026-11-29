import 'package:material_ui/material_ui.dart';

import 'puzzle_editor_controller.dart';
import 'resolve_editor_tool_visual.dart';
import 'tool/index.dart';

/// The editor's icon tools: the eraser clearing a cell's top layer.
class EditorIconTools extends StatelessWidget {
  /// Creates the section for [controller].
  const EditorIconTools({super.key, required this.controller});

  /// Holds the puzzle being edited and the selected tool.
  final PuzzleEditorController controller;

  @override
  Widget build(BuildContext context) {
    const tool = EraserTool();
    final visual = resolveEditorToolVisual(tool, controller.puzzle);
    return ListTile(
      leading: visual.tileLeading,
      title: Text(visual.label),
      selected: controller.selectedTool == tool,
      onTap: () => controller.selectTool(tool),
    );
  }
}
