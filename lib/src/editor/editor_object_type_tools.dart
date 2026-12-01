import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'puzzle_editor_controller.dart';
import 'resolve_editor_tool_visual.dart';
import 'tool/index.dart';

/// The tools of every object type, from the chair to the bed.
class EditorObjectTypeTools extends StatelessWidget {
  /// Creates the section for [controller], selecting multi-cell objects with
  /// [objectOrientation].
  const EditorObjectTypeTools({
    super.key,
    required this.controller,
    this.objectOrientation = ObjectType.defaultOrientation,
  });

  /// Holds the puzzle being edited and the selected tool.
  final PuzzleEditorController controller;

  /// The active orientation applied when selecting a multi-cell object tool.
  final CardinalDirection objectOrientation;

  bool _isSelected(ObjectType objectType) => switch (controller.selectedTool) {
    ObjectTool(objectType: final selected) => selected == objectType,
    _ => false,
  };

  Widget _buildTile(ObjectType objectType) {
    final paletteTool = ObjectTool(objectType);
    final selectedTool = ObjectTool(
      objectType,
      orientation: objectType.isMultiCell
          ? objectOrientation
          : ObjectType.defaultOrientation,
    );
    final visual = resolveEditorToolVisual(paletteTool, controller.puzzle);
    return ListTile(
      leading: visual.tileLeading,
      title: Text(visual.label),
      selected: _isSelected(objectType),
      onTap: () => controller.selectTool(selectedTool),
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
