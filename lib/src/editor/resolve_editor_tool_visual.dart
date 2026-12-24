import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../grid/index.dart';
import 'editor_tool_visual.dart';
import 'tool/index.dart';

// The tool must reference a room definition of the puzzle; its image and label
// serve both the tool panel and the selection preview.
EditorToolVisual resolveEditorToolVisual(EditorTool tool, Puzzle puzzle) =>
    switch (tool) {
      RoomTool(:final roomDefinitionId) => _roomToolVisual(
        puzzle,
        roomDefinitionId,
      ),
      ObjectTool(:final objectType, :final variant, :final orientation) =>
        EditorToolPictureVisual(
          picture: (sizePixels) => ObjectPicture(
            objectType: objectType,
            variant: variant,
            sizePixels: sizePixels,
            orientation: orientation,
          ),
          label: objectType.germanNoun,
        ),
      EraserTool() => const EditorToolIconVisual(
        icon: Icons.auto_fix_normal,
        label: 'Radierer',
      ),
    };

EditorToolVisual _roomToolVisual(Puzzle puzzle, int roomDefinitionId) {
  final definition = puzzle.roomDefinitions.firstWhere(
    (definition) => definition.id == roomDefinitionId,
  );
  return EditorToolPictureVisual(
    picture: (sizePixels) =>
        RoomTextureSwatch(texture: definition.texture, sizePixels: sizePixels),
    label: definition.name,
  );
}
