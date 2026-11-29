import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'puzzle_editor_controller.dart';
import 'resolve_editor_tool_visual.dart';
import 'tool/index.dart';

/// The tools of every object type, from the chair to the shelf.
class EditorObjectTypeTools extends StatelessWidget {
  /// Creates the section for [controller].
  const EditorObjectTypeTools({super.key, required this.controller});

  /// Holds the puzzle being edited and the selected tool.
  final PuzzleEditorController controller;

  Widget _buildTile(ObjectType objectType) {
    final tool = ObjectTool(objectType);
    final visual = resolveEditorToolVisual(tool, controller.puzzle);
    return ListTile(
      leading: visual.tileLeading,
      title: Text(visual.label),
      selected: controller.selectedTool == tool,
      onTap: () => controller.selectTool(tool),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final objectType in ObjectType.values) _buildTile(objectType),
    ],
  );
}
